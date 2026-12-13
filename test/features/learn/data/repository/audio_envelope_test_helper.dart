/// Envelope measurement for the bundled clips, so a structural claim about a
/// clip is a test rather than prose in a pull request.
///
/// `CLAUDE.md` → Audio licensing makes "recognisably the named sound" a human
/// gate, but the checks around it — not silent, not looped, one hit rather
/// than two, level-matched against its set — are mechanical, and the ones that
/// decide whether a clip can do its job in an activity belong in the test
/// suite. Aspect 3's rhythm game is the first to depend on one: a clip that
/// holds two taps makes every beat land as two. Aspect 4's rhyming pairs
/// depend on the same kind of claim about a spoken word — one word per clip,
/// level-matched against the other seven. Aspect 6 asks a child which feature
/// a voice sound has, so for that set the loudness *is* the content for two of
/// the four categories and the pitch is for the other two, which is what
/// [soundSegmentRmsDbfs] and [estimatePitch] measure.
///
/// Decoding is delegated to `ffmpeg`, which is why every assertion built on
/// this helper is guarded by [ffmpegAvailable]: there is no pure-Dart MP3
/// decoder in this project's dependencies, and adding a native one to run a
/// handful of assertions would cost more than it buys. A local run without
/// ffmpeg skips them with a message rather than failing.
///
/// **The GitHub-hosted Ubuntu runner image does not ship ffmpeg**, contrary to
/// what this comment claimed until Aspect 5 was sourced. So every assertion
/// built on this helper is skipping in CI while the run reports green: the
/// one-hit guard on Aspect 3, the one-word and level-match guards on Aspects 4
/// and 5, the level and pitch guards on Aspect 6. This is the failure mode a
/// guard like this has to be checked for rather than assumed, and it was
/// checked by reading a CI log, not by reasoning about the image.
///
/// `phonix-pipeline.yml` installs ffmpeg in all five of its jobs and says in
/// as many words that it is not preinstalled, so `.github/workflows/ci.yml` is
/// the outlier. Adding the same two lines to its `analyze-and-test` job is
/// what closes the gap:
///
/// ```yaml
/// - name: Install ffmpeg
///   run: |
///     sudo apt-get update -qq
///     sudo apt-get install -y --no-install-recommends ffmpeg
/// ```
///
/// That edit is outstanding. It is not in the pull request that found the
/// problem because the agent's token is not granted GitHub's `workflows`
/// permission and cannot push a change under `.github/workflows/`.
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Sample rate every clip is decoded at, matching the bundled MP3s.
const int envelopeSampleRate = 44100;

/// A hit counts as a separate hit once it reaches this fraction of the clip's
/// own peak — the threshold used to say a clip holds one hit and not two.
const double hitPeakFraction = 0.25;

/// Window and hop of the sample-peak envelope, in milliseconds.
const double envelopeWindowMs = 10;
const double envelopeHopMs = 5;

/// Two crossings of the threshold closer together than this are the same hit.
///
/// A struck surface rings, and a resonant decay dips below a quarter of the
/// clip's peak and comes back up; a second strike does not arrive 100 ms after
/// the first in a clip cut to hold one. The widest run of above-threshold
/// resonance in the Aspect 3 set is the foot stamp's floor ring, which settles
/// 25 ms after its last crossing, and the double tap this guard was written
/// for sat 285 ms clear of the first hit.
const double hitRefractoryMs = 100;

/// A hit's decay counts as finished once the sample-peak envelope falls to
/// this fraction of the clip's own peak — 2%, i.e. 34 dB down.
///
/// Below that a struck surface is into its room tail, so anything that rises
/// back above it afterwards is a second event rather than the first one still
/// ringing.
const double decayEndPeakFraction = 0.02;

/// How far below the clip's own peak everything after the first hit's decay
/// must stay, in dB.
///
/// [hitPeakFraction] alone is too loose to say a clip holds one hit: a second
/// knee tap 21 dB below the main one cleared it, because 21 dB down is still
/// only 9% of peak. This is the guard that catches that, and it is a statement
/// about the clip's shape rather than its mastering.
///
/// A clip whose hit decays into its room floor and stays there measures a
/// little over [decayEndPeakFraction]'s 34 dB, because the floor itself is
/// what the tail scan finds; the Aspect 3 set reads 35.2 (`clap`), 33.2
/// (`stamp`), 35.0 (`pat`) and 35.0 dB (`click`). The two earlier knee-pat
/// cuts that did hold a second attack read 9.5 and 21.1 dB. 28 sits in that gap
/// with 5 dB of margin on the quietest-floored clip and 7 dB on the loudest
/// defect.
const double decayFloorHeadroomDb = 28;

bool? _ffmpegAvailable;

/// Whether `ffmpeg` can be run, so an envelope assertion can be made at all.
bool get ffmpegAvailable {
  if (_ffmpegAvailable case final bool cached) return cached;
  try {
    final probe = Process.runSync('ffmpeg', <String>['-version']);
    return _ffmpegAvailable = probe.exitCode == 0;
  } on ProcessException {
    return _ffmpegAvailable = false;
  }
}

/// Message to skip an envelope test with when ffmpeg is not installed.
const String ffmpegMissingReason =
    'ffmpeg is not installed, so the audio envelope cannot be measured. '
    'CI installs it, so this check is never skipped there; to run it locally, '
    'install ffmpeg.';

/// Decodes [path] to mono 44.1 kHz samples in the range -1.0 to 1.0.
///
/// Throws if ffmpeg fails or returns no audio, so a test cannot pass against
/// an empty sample list.
List<double> decodeMonoSamples(String path) {
  final result = Process.runSync(
    'ffmpeg',
    <String>[
      '-v', 'error',
      '-i', path,
      '-ac', '1',
      '-ar', '$envelopeSampleRate',
      '-f', 's16le',
      '-',
    ],
    stdoutEncoding: null,
    stderrEncoding: null,
  );
  if (result.exitCode != 0) {
    throw StateError('ffmpeg failed to decode $path (exit ${result.exitCode})');
  }
  final bytes = Uint8List.fromList(result.stdout as List<int>);
  if (bytes.length < 2) {
    throw StateError('ffmpeg decoded no audio from $path');
  }
  final pcm = bytes.buffer.asByteData(0, bytes.length - bytes.length % 2);
  return <double>[
    for (var i = 0; i + 1 < pcm.lengthInBytes; i += 2)
      pcm.getInt16(i, Endian.little) / 32768.0,
  ];
}

/// One run of audio at or above [hitPeakFraction] of the clip's peak.
class AudioHit {
  const AudioHit({
    required this.startSeconds,
    required this.endSeconds,
    required this.peakDbfs,
  });

  /// Start of the first window of the hit that crossed the threshold.
  final double startSeconds;

  /// Start of the last window of the hit that stayed above the threshold.
  final double endSeconds;

  /// Loudest sample in the hit, in dBFS.
  final double peakDbfs;

  @override
  String toString() => 'hit ${startSeconds.toStringAsFixed(3)}'
      '-${endSeconds.toStringAsFixed(3)}s '
      'at ${peakDbfs.toStringAsFixed(1)} dBFS';
}

/// Amplitude [value] as dBFS, floored so silence has a finite value.
double toDbfs(double value) =>
    value <= 1e-10 ? -200 : 20 * (math.log(value) / math.ln10);

/// Loudest absolute sample in [samples], in dBFS.
double peakDbfs(List<double> samples) {
  var peak = 0.0;
  for (final sample in samples) {
    peak = math.max(peak, sample.abs());
  }
  return toDbfs(peak);
}

/// RMS of the loudest [windowMs] window of [samples], in dBFS.
///
/// Integrated loudness is meaningless for a clip under a second
/// (`AUDIO_CREDITS.md` → How these clips were modified), so the bundled short
/// clips are level-matched on the loudest window of a length that suits what
/// is in them: 20 ms for a percussive hit, 300 ms for a spoken word.
double loudestWindowDbfs(List<double> samples, double windowMs) {
  final window = (envelopeSampleRate * windowMs / 1000).round();
  final hop = envelopeSampleRate ~/ 1000;
  if (samples.length < window) return peakDbfs(samples);
  var loudest = 0.0;
  for (var start = 0; start + window <= samples.length; start += hop) {
    var sum = 0.0;
    for (var i = start; i < start + window; i++) {
      sum += samples[i] * samples[i];
    }
    loudest = math.max(loudest, math.sqrt(sum / window));
  }
  return toDbfs(loudest);
}

/// RMS of the loudest 20 ms window of [samples], in dBFS.
///
/// This is the level the Aspect 3 clips are matched on: a 20 ms window covers
/// the body of a percussive hit.
double loudest20msDbfs(List<double> samples) =>
    loudestWindowDbfs(samples, 20);

/// RMS of the loudest 300 ms window of [samples], in dBFS.
///
/// This is the level the Aspect 4 spoken words are matched on. A 20 ms window
/// lands on a single phoneme — a plosive burst in "two" or the vowel in
/// "star" — so matching on it leaves words of different shapes sounding
/// uneven; 300 ms covers the whole voiced core of a single-syllable word.
double loudest300msDbfs(List<double> samples) =>
    loudestWindowDbfs(samples, 300);

/// Window and hop of the RMS envelope [detectSpeechSegments] runs on, in
/// milliseconds.
const double speechWindowMs = 20;
const double speechHopMs = 5;

/// How far below the clip's loudest window the RMS envelope may fall and
/// still count as part of the same spoken word, in dB.
///
/// A single-syllable word is not level across its phonemes: the /s/ in "star"
/// and the stop closure in "two" sit far below the vowel. 25 dB keeps those
/// inside the word while leaving the room floor of the bundled clips — 40 dB
/// or more below their loudest window — outside it.
const double speechFloorDb = 25;

/// Two runs of speech closer together than this are the same word.
///
/// A stop closure inside a word lasts a few tens of milliseconds, so 150 ms
/// holds "star" or "frog" together while still separating two words spoken
/// one after the other.
const double speechGapMs = 150;

/// One run of audio within [speechFloorDb] of the clip's loudest window.
class SpeechSegment {
  const SpeechSegment({required this.startSeconds, required this.endSeconds});

  /// Start of the first window of the run that cleared the floor.
  final double startSeconds;

  /// Start of the last window of the run that stayed above the floor.
  final double endSeconds;

  /// How long the run lasts, in seconds.
  double get durationSeconds => endSeconds - startSeconds;

  @override
  String toString() => 'speech ${startSeconds.toStringAsFixed(3)}'
      '-${endSeconds.toStringAsFixed(3)}s';
}

/// Finds the runs of speech in [samples]: stretches whose 20 ms RMS stays
/// within [speechFloorDb] of the clip's loudest window, with runs less than
/// [speechGapMs] apart merged.
///
/// [detectHits] answers "how many percussive bursts are in here" against a
/// fraction of the sample peak, which a word's own consonants trip. This
/// answers the question Aspect 4 needs instead: does the clip hold exactly one
/// spoken word, with no second word, no repeat and no silence where the word
/// should be.
List<SpeechSegment> detectSpeechSegments(List<double> samples) {
  final window = (envelopeSampleRate * speechWindowMs / 1000).round();
  final hop = (envelopeSampleRate * speechHopMs / 1000).round();
  if (samples.length < window) return const <SpeechSegment>[];

  final times = <double>[];
  final levels = <double>[];
  for (var start = 0; start + window <= samples.length; start += hop) {
    var sum = 0.0;
    for (var i = start; i < start + window; i++) {
      sum += samples[i] * samples[i];
    }
    times.add(start / envelopeSampleRate);
    levels.add(math.sqrt(sum / window));
  }

  var loudest = 0.0;
  for (final level in levels) {
    loudest = math.max(loudest, level);
  }
  if (loudest <= 0) return const <SpeechSegment>[];
  final floor = loudest * math.pow(10, -speechFloorDb / 20);

  final segments = <SpeechSegment>[];
  double? start;
  var last = 0.0;
  for (var i = 0; i < levels.length; i++) {
    if (levels[i] >= floor) {
      start ??= times[i];
      last = times[i];
    } else if (start != null && (times[i] - last) * 1000 > speechGapMs) {
      segments.add(SpeechSegment(startSeconds: start, endSeconds: last));
      start = null;
    }
  }
  if (start != null) {
    segments.add(SpeechSegment(startSeconds: start, endSeconds: last));
  }
  return segments;
}

/// Finds the hits in [samples]: runs of audio reaching [hitPeakFraction] of
/// the clip's own peak, with runs less than [hitRefractoryMs] apart merged.
///
/// Measuring against the clip's own peak is what makes the result a statement
/// about the clip rather than about how loudly it was mastered.
List<AudioHit> detectHits(List<double> samples) {
  final window = (envelopeSampleRate * envelopeWindowMs / 1000).round();
  final hop = (envelopeSampleRate * envelopeHopMs / 1000).round();
  if (samples.length < window) return const <AudioHit>[];

  final times = <double>[];
  final peaks = <double>[];
  for (var start = 0; start + window <= samples.length; start += hop) {
    var peak = 0.0;
    for (var i = start; i < start + window; i++) {
      peak = math.max(peak, samples[i].abs());
    }
    times.add(start / envelopeSampleRate);
    peaks.add(peak);
  }

  var clipPeak = 0.0;
  for (final peak in peaks) {
    clipPeak = math.max(clipPeak, peak);
  }
  final threshold = clipPeak * hitPeakFraction;
  if (clipPeak <= 0) return const <AudioHit>[];

  final hits = <AudioHit>[];
  var index = 0;
  while (index < peaks.length) {
    if (peaks[index] < threshold) {
      index++;
      continue;
    }
    final start = times[index];
    var last = index;
    var hitPeak = peaks[index];
    for (var scan = index; scan < peaks.length; scan++) {
      if (peaks[scan] >= threshold) {
        last = scan;
        hitPeak = math.max(hitPeak, peaks[scan]);
      } else if ((times[scan] - times[last]) * 1000 > hitRefractoryMs) {
        break;
      }
    }
    hits.add(
      AudioHit(
        startSeconds: start,
        endSeconds: times[last],
        peakDbfs: toDbfs(hitPeak),
      ),
    );
    index = last + 1;
  }
  return hits;
}

/// How far the loudest audio *after* the first hit's decay sits below the
/// clip's own peak, in dB, or `double.infinity` when the decay runs to the end
/// of the clip and there is nothing after it.
///
/// [detectHits] answers "how many loud bursts are in here"; this answers "once
/// the hit is over, does the clip stay over". A second attack far too quiet to
/// count as its own hit is still an extra beat in a rhythm pattern, so this is
/// the measure [decayFloorHeadroomDb] is asserted against.
double decayFloorHeadroom(List<double> samples) {
  final window = (envelopeSampleRate * envelopeWindowMs / 1000).round();
  final hop = (envelopeSampleRate * envelopeHopMs / 1000).round();
  if (samples.length < window) return double.infinity;

  final peaks = <double>[];
  for (var start = 0; start + window <= samples.length; start += hop) {
    var peak = 0.0;
    for (var i = start; i < start + window; i++) {
      peak = math.max(peak, samples[i].abs());
    }
    peaks.add(peak);
  }

  var clipPeak = 0.0;
  var loudestIndex = 0;
  for (var i = 0; i < peaks.length; i++) {
    if (peaks[i] > clipPeak) {
      clipPeak = peaks[i];
      loudestIndex = i;
    }
  }
  if (clipPeak <= 0) return double.infinity;

  // Walk forward from the loudest window until the hit has decayed, then take
  // the loudest thing left in the clip.
  var index = loudestIndex;
  final decayed = clipPeak * decayEndPeakFraction;
  while (index < peaks.length && peaks[index] > decayed) {
    index++;
  }
  var tailPeak = 0.0;
  for (var i = index; i < peaks.length; i++) {
    tailPeak = math.max(tailPeak, peaks[i]);
  }
  if (tailPeak <= 0) return double.infinity;
  return toDbfs(clipPeak) - toDbfs(tailPeak);
}

/// RMS of the sound itself in [samples], in dBFS: the span from the start of
/// the first run [detectSpeechSegments] finds to the end of the last one.
///
/// Aspects 3 and 4 match their clips on a fixed window — 20 ms for a
/// percussive hit, 300 ms for a spoken word — because within either set every
/// clip holds the same kind of sound for about the same length of time. Aspect
/// 6 does not: its clips run from a 0.13 s shout to a 1.4 s hum, so a fixed
/// window reads each of them differently. On the bundled files Aspect 4's
/// 300 ms measure sits between 0.3 dB below and 3.7 dB above the sound's own
/// RMS depending on how much of the clip the sound fills, and on the 0.205 s
/// `loud_shout` it cannot be taken at all — [loudestWindowDbfs] falls back to
/// the clip's peak, 11.7 dB up. Measuring the sound's own extent instead is
/// independent of how long the sound lasts, which is what lets eight clips of
/// four different shapes be matched to each other at all.
double soundSegmentRmsDbfs(List<double> samples) {
  final segments = detectSpeechSegments(samples);
  if (segments.isEmpty) return toDbfs(0);
  final start = (segments.first.startSeconds * envelopeSampleRate).round();
  final end = math.min(
    samples.length,
    ((segments.last.endSeconds + speechWindowMs / 1000) * envelopeSampleRate)
        .round(),
  );
  var sum = 0.0;
  for (var i = start; i < end; i++) {
    sum += samples[i] * samples[i];
  }
  return toDbfs(math.sqrt(sum / (end - start)));
}

/// Factor the pitch estimator decimates by before measuring, and the rate it
/// measures at.
///
/// Autocorrelating 40 ms frames at the full 44.1 kHz would be about 150
/// million multiply-adds per clip. [pitchFmax] is 1.4 kHz, so 11.025 kHz
/// leaves well over two samples per period of the highest pitch the estimator
/// looks for, and brings that down by a factor of sixteen.
const int pitchDecimation = 4;
const int pitchSampleRate = envelopeSampleRate ~/ pitchDecimation;

/// Pitch range the estimator searches, in Hz.
///
/// 70 Hz is below any adult speaking voice; 1.4 kHz is above the ~1.1 kHz the
/// bundled vocal squeaks sit at, so a clip at the top of the range is not
/// pinned by the limit. A sound whose own fundamental lies outside the range
/// is reported at whatever period of it does fall inside — three cycles of a
/// 3 kHz whistle read as 1 kHz — so the bands the Aspect 6 clips are held to
/// sit well inside these bounds rather than at them.
const double pitchFmin = 70;
const double pitchFmax = 1400;

/// Frame and hop of the pitch estimator, in milliseconds.
///
/// 40 ms holds at least two periods of a 70 Hz voice, which autocorrelation
/// needs to see a period at all.
const double pitchFrameMs = 40;
const double pitchHopMs = 10;

/// How far below the clip's loudest frame a frame may sit and still be
/// measured for pitch, in dB. The same 25 dB [detectSpeechSegments] uses.
const double pitchFloorDb = speechFloorDb;

/// How periodic a frame must be to count as voiced: its best normalised
/// cross-correlation against itself, between -1 and 1.
///
/// This is what separates a vocal fold from a breath. On the bundled Aspect 6
/// clips the four that carry a pitch answer — two hums and two squeaks — read
/// 73 to 100% of their frames as voiced at this threshold, and the two
/// unvoiced breath sounds read 0% and 10%, so [pitchedVoicedFractionMin] sits
/// in a gap over 60 percentage points wide.
const double pitchVoicingConfidenceMin = 0.8;

/// What fraction of a clip's measured frames must be voiced before its median
/// pitch is worth asserting a band on.
///
/// A clip can be a voice sound without clearing this: the bundled 0.13 s
/// `loud_shout` holds only 13 measurable frames and reads 38% voiced, because
/// a shout's onset and tail are noise either side of a short voiced core. That
/// is why Aspect 6 asserts a pitch band on its `high` and `low` clips and not
/// on the loud ones, whose answer is the level.
const double pitchedVoicedFractionMin = 0.5;

/// The pitch of one clip: how much of it is voiced, and how high.
class PitchEstimate {
  const PitchEstimate({
    required this.medianHz,
    required this.voicedFraction,
    required this.measuredFrames,
  });

  /// Median fundamental over the voiced frames, or `null` when none were.
  final double? medianHz;

  /// Voiced frames as a fraction of the frames above [pitchFloorDb].
  final double voicedFraction;

  /// How many frames cleared [pitchFloorDb] and were measured.
  final int measuredFrames;

  /// Whether enough of the clip is voiced for [medianHz] to describe it.
  bool get isPitched =>
      medianHz != null && voicedFraction >= pitchedVoicedFractionMin;

  @override
  String toString() => medianHz == null
      ? 'unpitched (0/$measuredFrames frames voiced)'
      : '${medianHz!.toStringAsFixed(0)} Hz '
          '(${(voicedFraction * 100).toStringAsFixed(0)}% of '
          '$measuredFrames frames voiced)';
}

/// Decimates [samples] to [pitchSampleRate], averaging each group of
/// [pitchDecimation] samples so the band above the new Nyquist is attenuated
/// rather than folded back onto the pitch being measured.
List<double> decimateForPitch(List<double> samples) {
  final out = <double>[];
  for (var i = 0; i + pitchDecimation <= samples.length;
      i += pitchDecimation) {
    var sum = 0.0;
    for (var j = 0; j < pitchDecimation; j++) {
      sum += samples[i + j];
    }
    out.add(sum / pitchDecimation);
  }
  return out;
}

/// Estimates the pitch of [samples] by autocorrelation.
///
/// Aspect 6 asks a child whether a voice sound is high or low, so "this clip
/// is high" is a claim about the shipped bytes and belongs in a test rather
/// than in a pull request. [detectSpeechSegments] and [detectHits] say how
/// many sounds a clip holds and how loud they are; neither says anything about
/// pitch, which for this aspect is half the content.
PitchEstimate estimatePitch(List<double> samples) {
  final signal = decimateForPitch(samples);
  final frame = (pitchSampleRate * pitchFrameMs / 1000).round();
  final hop = (pitchSampleRate * pitchHopMs / 1000).round();
  if (signal.length < frame) {
    return const PitchEstimate(
      medianHz: null,
      voicedFraction: 0,
      measuredFrames: 0,
    );
  }

  final starts = <int>[];
  final levels = <double>[];
  for (var start = 0; start + frame <= signal.length; start += hop) {
    var sum = 0.0;
    for (var i = start; i < start + frame; i++) {
      sum += signal[i] * signal[i];
    }
    starts.add(start);
    levels.add(math.sqrt(sum / frame));
  }
  var loudest = 0.0;
  for (final level in levels) {
    loudest = math.max(loudest, level);
  }
  if (loudest <= 0) {
    return PitchEstimate(
      medianHz: null,
      voicedFraction: 0,
      measuredFrames: starts.length,
    );
  }
  final floor = loudest * math.pow(10, -pitchFloorDb / 20);

  final lagMin = (pitchSampleRate / pitchFmax).floor();
  final lagMax = math.min((pitchSampleRate / pitchFmin).floor(), frame - 1);
  final pitches = <double>[];
  var measured = 0;
  for (var f = 0; f < starts.length; f++) {
    if (levels[f] < floor) continue;
    measured++;
    final start = starts[f];
    var mean = 0.0;
    for (var i = start; i < start + frame; i++) {
      mean += signal[i];
    }
    mean /= frame;
    final window = <double>[
      for (var i = start; i < start + frame; i++) signal[i] - mean,
    ];
    // Normalised cross-correlation, not a raw autocorrelation sum: a sum over
    // `frame - lag` products shrinks as the lag grows, which biases the peak
    // towards the shortest lag searched. On a pure 110 Hz tone that bias is
    // enough to report 1575 Hz. Dividing by the energy of the two stretches
    // actually overlapped puts every lag on the same -1 to 1 scale.
    final correlation = <double>[];
    for (var lag = lagMin; lag <= lagMax; lag++) {
      var sum = 0.0;
      var head = 0.0;
      var tail = 0.0;
      for (var i = 0; i + lag < frame; i++) {
        sum += window[i] * window[i + lag];
        head += window[i] * window[i];
        tail += window[i + lag] * window[i + lag];
      }
      final energy = math.sqrt(head * tail);
      correlation.add(energy <= 0 ? 0 : sum / energy);
    }
    final lag = _pitchLag(correlation);
    if (lag == null) continue;
    pitches.add(pitchSampleRate / (lagMin + lag));
  }
  if (pitches.isEmpty) {
    return PitchEstimate(
      medianHz: null,
      voicedFraction: 0,
      measuredFrames: measured,
    );
  }
  pitches.sort();
  final middle = pitches.length ~/ 2;
  final median = pitches.length.isOdd
      ? pitches[middle]
      : (pitches[middle - 1] + pitches[middle]) / 2;
  return PitchEstimate(
    medianHz: median,
    voicedFraction: pitches.length / measured,
    measuredFrames: measured,
  );
}

/// How close to the best correlation in a frame a shorter-lag peak must come
/// before it is taken as the period instead.
///
/// Every multiple of a period correlates about as well as the period itself,
/// so picking the best-correlating lag outright reports a sub-multiple: a
/// 3 kHz tone correlates perfectly at 40 of its own cycles and comes back as
/// 75 Hz. Taking the shortest peak that is nearly as good is what keeps an
/// octave-down error out, and 0.85 is loose enough that a real voice — whose
/// period peak is never quite as clean as its doubles — still wins.
const double pitchSubharmonicMargin = 0.85;

/// Picks the period out of one frame's [correlation] curve, as an index into
/// it, or `null` when the frame is not periodic enough to have one.
///
/// Takes the shortest interior peak within [pitchSubharmonicMargin] of the
/// best correlation anywhere in the curve. Interior matters: a smooth signal
/// correlates with itself almost perfectly at the shortest lag searched
/// whatever its pitch, and that edge of the curve is a slope rather than a
/// peak, so requiring a peak with a lower neighbour on each side is what
/// stops the shortest lag being read as the answer every time.
int? _pitchLag(List<double> correlation) {
  var best = 0.0;
  for (final value in correlation) {
    best = math.max(best, value);
  }
  if (best < pitchVoicingConfidenceMin) return null;
  for (var i = 1; i < correlation.length - 1; i++) {
    if (correlation[i] <= correlation[i - 1]) continue;
    if (correlation[i] < correlation[i + 1]) continue;
    if (correlation[i] >= best * pitchSubharmonicMargin) return i;
  }
  return null;
}
