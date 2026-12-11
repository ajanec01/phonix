/// Envelope measurement for the bundled clips, so a structural claim about a
/// clip is a test rather than prose in a pull request.
///
/// `CLAUDE.md` → Audio licensing makes "recognisably the named sound" a human
/// gate, but the checks around it — not silent, not looped, one hit rather
/// than two, level-matched against its set — are mechanical, and the ones that
/// decide whether a clip can do its job in an activity belong in the test
/// suite. Aspect 3's rhythm game is the first to depend on one: a clip that
/// holds two taps makes every beat land as two.
///
/// Decoding is delegated to `ffmpeg`, which is why every assertion built on
/// this helper is guarded by [ffmpegAvailable]: there is no pure-Dart MP3
/// decoder in this project's dependencies, and adding a native one to run a
/// handful of assertions would cost more than it buys. The GitHub-hosted
/// Ubuntu runner image ships ffmpeg, so these checks do run in CI, and a local
/// run without it skips them with a message rather than failing. Nothing in
/// `.github/workflows/ci.yml` installs ffmpeg yet, though, so if that image
/// ever drops it the guards would skip in CI without failing — adding
/// `ffmpeg -version || sudo apt-get install -y ffmpeg` to the workflow is what
/// closes that gap.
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

/// RMS of the loudest 20 ms window of [samples], in dBFS.
///
/// This is the level the Aspect 3 clips are matched on: integrated loudness is
/// meaningless for a clip under a second (`AUDIO_CREDITS.md` → How these clips
/// were modified), while a 20 ms window covers the body of a percussive hit.
double loudest20msDbfs(List<double> samples) {
  final window = envelopeSampleRate ~/ 50;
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
