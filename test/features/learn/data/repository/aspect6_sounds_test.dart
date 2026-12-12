@TestOn('vm')
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect6_sounds.dart';

import 'audio_credits_test_helper.dart';
import 'audio_envelope_test_helper.dart';

/// The four features and the two clips keyed under each.
const Map<String, List<String>> _features = {
  'loud': <String>['cheer', 'shout'],
  'quiet': <String>['shush', 'hiss'],
  'high': <String>['squeal', 'squeak'],
  'low': <String>['hum', 'murmur'],
};

/// Level figures stated in `AUDIO_CREDITS.md` → "How these clips were
/// modified", on the sound-segment RMS measure. They are asserted here so the
/// record and the files cannot drift: change the two together or this test
/// fails.
///
/// Three targets, not one, because for half of Aspect 6 the loudness is the
/// answer: matching all eight to a single level — as Aspects 3 and 4 do —
/// would delete the difference between `loud` and `quiet`.
const double _loudTargetDbfs = -14;
const double _midTargetDbfs = -22;
const double _quietTargetDbfs = -30;
const double _levelToleranceDb = 1;
const double _levelSpreadDb = 0.5;

/// Smallest gap between the `loud` and `quiet` pairs that still makes the
/// question answerable. As encoded the gap is 16 dB.
const double _loudQuietGapDb = 12;

/// Sample-peak ceiling, 0.5 dB under the -1.5 dBFS true-peak ceiling in
/// `AUDIO_CREDITS.md` so inter-sample peaks above the sample peak still clear
/// it. This helper decodes to sample data and so measures sample peak; the
/// true peak in the record was measured out of band with
/// `ffmpeg -af aresample=176400,astats`, which is why the margin is here
/// rather than a second assertion.
const double _samplePeakCeilingDbfs = -2;

/// Pitch bands the `high` and `low` clips must sit in, and how far apart.
///
/// As encoded the two `high` clips read 1103 Hz and the two `low` clips 165
/// and 149 Hz — a ratio of 6.7, so the two octaves asserted here leave over a
/// full octave of margin at each end.
const double _highPitchMinHz = 900;
const double _lowPitchMaxHz = 250;
const double _pitchSeparationRatio = 4;

/// Pitch figures stated in `AUDIO_CREDITS.md` → "How these clips were
/// modified", to the nearest hertz, for every clip that carries a pitch.
///
/// The bands above are what the activity needs; these are what the record
/// claims. Both are asserted, because a band leaves the quoted figures free
/// to drift from the files — which is how the stale 167/153 Hz pair above
/// survived a review.
const Map<String, double> _recordedPitchHz = {
  'loud_cheer': 441,
  'loud_shout': 848,
  'high_squeal': 1103,
  'high_squeak': 1103,
  'low_hum': 165,
  'low_murmur': 149,
};

/// Tolerance on [_recordedPitchHz], as a fraction of each figure.
///
/// Proportional rather than absolute: the estimator resolves a pitch to one
/// autocorrelation lag, which is 0.09 Hz at 165 Hz but 4 Hz at 1103 Hz, so a
/// fixed hertz tolerance would be slack at the bottom and tight at the top.
const double _pitchTolerance = 0.01;

/// Ratio of the lowest `high` pitch to the highest `low` pitch, as recorded.
const double _recordedPitchRatio = 6.7;

/// Fraction of frames reading as voiced in each `quiet` clip, as recorded.
const Map<String, double> _recordedQuietVoicedFraction = {
  'quiet_shush': 0.10,
  'quiet_hiss': 0.00,
};

/// Crest factor — sample peak above the sound's own RMS — of each clip, as
/// recorded in `AUDIO_CREDITS.md` → "How these clips were modified".
///
/// Pinned because `quiet_hiss` is an outlier at 22.3 dB against 4.6–15.2 dB
/// for the other seven: it carries three transients the rest of the set does
/// not, which the ear-check has to listen past (they are in the source, not
/// the edit). If that clip is re-sourced this is the figure that should move.
const Map<String, double> _recordedCrestDb = {
  'loud_cheer': 11.1,
  'loud_shout': 11.7,
  'quiet_shush': 15.2,
  'quiet_hiss': 22.3,
  'high_squeal': 10.3,
  'high_squeak': 4.6,
  'low_hum': 10.0,
  'low_murmur': 10.3,
};
const double _crestToleranceDb = 0.5;

/// Bounds on how long one voice sound may last.
///
/// The eight run 0.21–1.50 s. Under 0.15 s there is not enough sound for a
/// child to judge anything about; much over 1.5 s is a phrase rather than one
/// vocalisation.
const double _minClipSeconds = 0.15;
const double _maxClipSeconds = 2;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('aspect6SoundPaths', () {
    test('contains exactly two clips for each of the 4 features', () {
      expect(aspect6SoundPaths, hasLength(8));
      for (final feature in _features.entries) {
        for (final sound in feature.value) {
          expect(
            aspect6SoundPaths,
            contains('${feature.key}_$sound'),
            reason: '"$sound" is missing from the ${feature.key} feature',
          );
        }
      }
    });

    test('every key is <feature>_<sound> and the map stays flat', () {
      final key = RegExp(r'^([a-z]+)_([a-z]+)$');
      for (final entry in aspect6SoundPaths.keys) {
        expect(
          key.hasMatch(entry),
          isTrue,
          reason: '"$entry" must group its feature into the key, so the map '
              'can stay flat for rowsForPaths() and bundledSoundPathsByAspect',
        );
      }
    });

    test('every feature holds exactly two clips, and only the four exist', () {
      final grouped = <String, List<String>>{};
      for (final key in aspect6SoundPaths.keys) {
        final parts = key.split('_');
        grouped.putIfAbsent(parts.first, () => <String>[]).add(parts.last);
      }
      expect(
        grouped.keys,
        unorderedEquals(_features.keys),
        reason: 'Aspect 6 asks for loud, quiet, high and low and nothing else',
      );
      grouped.forEach((feature, sounds) {
        expect(
          sounds,
          hasLength(2),
          reason: '$feature must hold exactly two clips, found $sounds',
        );
      });
    });

    test('no sound name is reused across two features', () {
      // Two features sharing a sound name would make the key the only thing
      // telling them apart, and a mis-keyed clip silently correct.
      final names = aspect6SoundPaths.keys.map((k) => k.split('_').last);
      expect(
        names.toSet(),
        hasLength(names.length),
        reason: 'the same sound name appears under two features: $names',
      );
    });

    test('every path points into assets/sounds/aspect6/ and is an mp3', () {
      for (final entry in aspect6SoundPaths.entries) {
        expect(
          entry.value,
          'assets/sounds/aspect6/${entry.key}.mp3',
          reason: 'path for "${entry.key}" must be derived from its key',
        );
      }
    });

    test('every asset loads from the bundle with non-empty audio data',
        () async {
      for (final entry in aspect6SoundPaths.entries) {
        final data = await rootBundle.load(entry.value);
        expect(
          data.lengthInBytes,
          greaterThan(1024),
          reason: '${entry.value} loaded but is implausibly small',
        );
      }
    });

    test('every asset is short enough to be one vocalisation', () async {
      // At the bundled 128 kbps, 2 seconds is about 32 kB; 48 kB would be
      // three seconds, which is a phrase rather than one voice sound.
      for (final entry in aspect6SoundPaths.entries) {
        final data = await rootBundle.load(entry.value);
        expect(
          data.lengthInBytes,
          lessThan(48 * 1024),
          reason: '${entry.value} is too long to be one voice sound',
        );
      }
    });

    test('every asset loads with networking unavailable', () async {
      // The clips are bundled, so loading them must not touch the network.
      // Any HttpClient created inside this zone fails the test.
      await HttpOverrides.runZoned(
        () async {
          for (final path in aspect6SoundPaths.values) {
            final data = await rootBundle.load(path);
            expect(data.lengthInBytes, greaterThan(1024));
          }
        },
        createHttpClient: (_) => throw StateError(
          'Aspect 6 audio must come from the bundle, never the network',
        ),
      );
    });
  });

  group('every clip holds one voice sound', () {
    // The activity plays one clip and asks the child which feature it has, so
    // a clip holding two sounds, or silence where the sound should be, breaks
    // the question. Whether the sound is *recognisably* a hiss or a hum stays
    // a human gate (`CLAUDE.md` → Audio licensing).
    test('each clip holds exactly one sound of a plausible length', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final entry in aspect6SoundPaths.entries) {
        final samples = decodeMonoSamples(entry.value);
        expect(
          detectSpeechSegments(samples),
          hasLength(1),
          reason: '${entry.key} must hold one voice sound, found '
              '${detectSpeechSegments(samples)}',
        );
        expect(
          samples.length / envelopeSampleRate,
          inInclusiveRange(_minClipSeconds, _maxClipSeconds),
          reason: '${entry.key} is '
              '${(samples.length / envelopeSampleRate).toStringAsFixed(2)}s, '
              'which is not one voice sound',
        );
      }
    });

    test('no clip peaks closer to full scale than the ceiling', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final entry in aspect6SoundPaths.entries) {
        expect(
          peakDbfs(decodeMonoSamples(entry.value)),
          lessThanOrEqualTo(_samplePeakCeilingDbfs),
          reason: '${entry.key} peaks too close to full scale',
        );
      }
    });

    test('each clip has the crest factor AUDIO_CREDITS.md records for it', () {
      // Envelope shape, not level: how far the loudest sample sits above the
      // sound's own RMS. `quiet_hiss`'s 22.3 dB is the set's one outlier and
      // the reason the ear-check notes name it, so the figure is pinned here
      // rather than left as prose.
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      expect(
        _recordedCrestDb.keys,
        unorderedEquals(aspect6SoundPaths.keys),
        reason: 'every clip needs a recorded crest figure',
      );
      for (final entry in aspect6SoundPaths.entries) {
        final samples = decodeMonoSamples(entry.value);
        final crest = peakDbfs(samples) - soundSegmentRmsDbfs(samples);
        expect(
          crest,
          closeTo(_recordedCrestDb[entry.key]!, _crestToleranceDb),
          reason: '${entry.key} has a crest of '
              '${crest.toStringAsFixed(1)} dB, not the '
              '${_recordedCrestDb[entry.key]} dB AUDIO_CREDITS.md records',
        );
      }
    });
  });

  group('loudness is the answer for loud and quiet', () {
    // Aspects 3 and 4 match every clip in the set to one level. Doing that
    // here would make the loud/quiet question unanswerable, so instead each
    // pair is matched to its own level and the gap between them is asserted.
    late Map<String, double> levels;

    setUpAll(() {
      if (!ffmpegAvailable) return;
      levels = <String, double>{
        for (final entry in aspect6SoundPaths.entries)
          entry.key: soundSegmentRmsDbfs(decodeMonoSamples(entry.value)),
      };
    });

    Iterable<double> levelsOf(String feature) => levels.entries
        .where((e) => e.key.startsWith(feature))
        .map((e) => e.value);

    test('each pair sits at the level AUDIO_CREDITS.md records for it', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      const targets = <String, double>{
        'loud': _loudTargetDbfs,
        'quiet': _quietTargetDbfs,
        'high': _midTargetDbfs,
        'low': _midTargetDbfs,
      };
      targets.forEach((feature, target) {
        for (final level
            in levels.entries.where((e) => e.key.startsWith('${feature}_'))) {
          expect(
            (level.value - target).abs(),
            lessThanOrEqualTo(_levelToleranceDb),
            reason: '${level.key} is at '
                '${level.value.toStringAsFixed(2)} dBFS on its sound segment, '
                'not the $target dBFS AUDIO_CREDITS.md records for $feature',
          );
        }
      });
    });

    test('the two clips of a feature are matched to each other', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final feature in _features.keys) {
        final pair = levels.entries
            .where((e) => e.key.startsWith('${feature}_'))
            .map((e) => e.value)
            .toList();
        final spread =
            pair.reduce(math.max) - pair.reduce(math.min);
        expect(
          spread,
          lessThanOrEqualTo(_levelSpreadDb),
          reason: 'the two $feature clips must sound alike in level, or the '
              'child hears two different answers; they span '
              '${spread.toStringAsFixed(2)} dB',
        );
      }
    });

    test('loud sits clearly above quiet, with high and low between them', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      // Worst case on both sides: the quietest loud clip against the loudest
      // quiet one, so the gap holds for every pairing the activity can play.
      final loud = levelsOf('loud_').reduce(math.min);
      final quiet = levelsOf('quiet_').reduce(math.max);
      expect(
        loud - quiet,
        greaterThanOrEqualTo(_loudQuietGapDb),
        reason: 'the loud clips are only '
            '${(loud - quiet).toStringAsFixed(1)} dB above the quiet ones, '
            'which is not enough for the question to have an answer',
      );
      for (final feature in <String>['high_', 'low_']) {
        expect(
          levelsOf(feature).reduce(math.max),
          lessThan(loud),
          reason: '$feature clips are as loud as the loud ones, so "loud" '
              'would be a defensible answer to a pitch question',
        );
        expect(
          levelsOf(feature).reduce(math.min),
          greaterThan(quiet),
          reason: '$feature clips are as quiet as the quiet ones, so "quiet" '
              'would be a defensible answer to a pitch question',
        );
      }
    });
  });

  group('pitch is the answer for high and low', () {
    late Map<String, PitchEstimate> pitches;

    setUpAll(() {
      if (!ffmpegAvailable) return;
      pitches = <String, PitchEstimate>{
        for (final entry in aspect6SoundPaths.entries)
          entry.key: estimatePitch(decodeMonoSamples(entry.value)),
      };
    });

    test('the high clips are high and the low clips are low', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final key in aspect6SoundPaths.keys) {
        if (!key.startsWith('high_') && !key.startsWith('low_')) continue;
        final pitch = pitches[key]!;
        expect(
          pitch.isPitched,
          isTrue,
          reason: '$key is a pitch answer, so it must be a voiced sound with '
              'a pitch to hear; it measured $pitch',
        );
        if (key.startsWith('high_')) {
          expect(
            pitch.medianHz,
            greaterThanOrEqualTo(_highPitchMinHz),
            reason: '$key measured $pitch, which is not a high voice sound',
          );
        } else {
          expect(
            pitch.medianHz,
            lessThanOrEqualTo(_lowPitchMaxHz),
            reason: '$key measured $pitch, which is not a low voice sound',
          );
        }
      }
    });

    test('every high clip is octaves above every low clip', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      final highs = pitches.entries
          .where((e) => e.key.startsWith('high_'))
          .map((e) => e.value.medianHz!);
      final lows = pitches.entries
          .where((e) => e.key.startsWith('low_'))
          .map((e) => e.value.medianHz!);
      final ratio = highs.reduce(math.min) / lows.reduce(math.max);
      expect(
        ratio,
        greaterThanOrEqualTo(_pitchSeparationRatio),
        reason: 'the closest high and low clips are only '
            '${ratio.toStringAsFixed(1)}x apart in pitch, which is too near '
            'for a child to sort them into two piles',
      );
    });

    test('every clip sits at the pitch AUDIO_CREDITS.md records for it', () {
      // The band assertions above are what the activity needs. This one is
      // what the record says, so the two cannot drift: change a clip and this
      // fails until AUDIO_CREDITS.md is changed with it.
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      expect(
        _recordedPitchHz.keys,
        unorderedEquals(
          aspect6SoundPaths.keys.where((k) => !k.startsWith('quiet_')),
        ),
        reason: 'every clip that carries a pitch must have a recorded figure',
      );
      _recordedPitchHz.forEach((key, recorded) {
        expect(
          pitches[key]!.medianHz,
          closeTo(recorded, recorded * _pitchTolerance),
          reason: '$key measured ${pitches[key]}, not the $recorded Hz '
              'AUDIO_CREDITS.md records for it',
        );
      });
    });

    test('the high-to-low ratio is the one AUDIO_CREDITS.md records', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      final highs = pitches.entries
          .where((e) => e.key.startsWith('high_'))
          .map((e) => e.value.medianHz!);
      final lows = pitches.entries
          .where((e) => e.key.startsWith('low_'))
          .map((e) => e.value.medianHz!);
      expect(
        highs.reduce(math.min) / lows.reduce(math.max),
        closeTo(_recordedPitchRatio, 0.05),
        reason: 'AUDIO_CREDITS.md records a ratio of $_recordedPitchRatio',
      );
    });

    test('the quiet clips are unvoiced breath, so carry no pitch to mishear',
        () {
      // `quiet_shush` and `quiet_hiss` are the framework's "shshshsh" and
      // "ssssss": fricatives with no vocal fold behind them. That is what
      // keeps them out of the high/low question — a voiced quiet clip would
      // also have a pitch, and two right answers.
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final key
          in aspect6SoundPaths.keys.where((k) => k.startsWith('quiet_'))) {
        expect(
          pitches[key]!.isPitched,
          isFalse,
          reason: '$key measured ${pitches[key]}, so it is a voiced sound and '
              'carries a pitch as well as a level',
        );
        // The voiced fraction is quoted in AUDIO_CREDITS.md, so pin it here
        // as well as the gate it has to clear.
        expect(
          pitches[key]!.voicedFraction,
          closeTo(_recordedQuietVoicedFraction[key]!, 0.01),
          reason: '$key measured ${pitches[key]}, not the '
              '${_recordedQuietVoicedFraction[key]} fraction '
              'AUDIO_CREDITS.md records for it',
        );
      }
    });
  });

  group('AUDIO_CREDITS.md — Aspect 6 rows', () {
    late List<CreditsRow> rows;

    setUpAll(() {
      rows = rowsForPaths(readCreditsRows(), aspect6SoundPaths);
    });

    test('has exactly one row per Aspect 6 clip', () {
      final credited = rows.map((r) => r.key).toList();
      for (final key in aspect6SoundPaths.keys) {
        expect(
          credited,
          contains(key),
          reason: '"$key" is bundled but has no AUDIO_CREDITS.md row',
        );
      }
      expect(
        credited,
        hasLength(credited.toSet().length),
        reason: 'duplicate AUDIO_CREDITS.md rows for an Aspect 6 clip',
      );
      expect(rows, hasLength(aspect6SoundPaths.length));
    });

    test('every row is credited to a bundled Aspect 6 clip', () {
      for (final row in rows) {
        expect(
          aspect6SoundPaths,
          contains(row.key),
          reason: '"${row.key}" is credited but is not in aspect6SoundPaths',
        );
      }
    });

    test('every row declares an accepted licence', () {
      for (final row in rows) {
        expect(
          acceptedLicences,
          contains(row.licence),
          reason: '"${row.key}" declares rejected licence "${row.licence}"',
        );
      }
    });

    test('every row records ear-check status as pending or a valid date', () {
      final date = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      for (final row in rows) {
        if (row.earChecked == 'pending') continue;
        expect(
          date.hasMatch(row.earChecked) &&
              DateTime.tryParse(row.earChecked) != null,
          isTrue,
          reason: '${row.key}: ear-check must be "pending" or YYYY-MM-DD, '
              'got "${row.earChecked}"',
        );
      }
    });

    test('the whole set is Creative Commons 0, so needs no in-app credit', () {
      // The claim the pull request makes — that unlike Aspect 4 this set does
      // not wait on the credits screen — holds only while every row is CC0.
      // The day one is not, it has to be listed for in-app attribution, and
      // this is the test that says so.
      final attribution =
          rows.where((r) => r.licence == 'Attribution').map((r) => r.key);
      if (attribution.isEmpty) return;
      final section = File('AUDIO_CREDITS.md').readAsStringSync().split(
            '## Clips requiring in-app attribution (CC-BY)',
          );
      expect(
        section,
        hasLength(2),
        reason: 'AUDIO_CREDITS.md must keep its CC-BY section',
      );
      for (final key in attribution) {
        expect(
          section.last,
          contains(key),
          reason: '"$key" is CC-BY but is not listed under "Clips requiring '
              'in-app attribution", so the credits screen would ship '
              'without it',
        );
      }
    });
  });

  group('layering', () {
    test('no View or ViewModel imports aspect6_sounds.dart', () {
      expect(
        viewLayerImportersOf('aspect6_sounds.dart'),
        isEmpty,
        reason: 'aspect6_sounds.dart may only be used from data/repository/',
      );
    });
  });

  group('the level and pitch guards themselves', () {
    // The quality argument for these clips rests on the two guards above, so
    // both are tested on signals whose shape is known rather than only on the
    // clips they are meant to vet.
    List<double> tone(double amplitude, double hz, double seconds) => <double>[
          for (var i = 0; i < (envelopeSampleRate * seconds).round(); i++)
            amplitude * math.sin(2 * math.pi * hz * i / envelopeSampleRate),
        ];
    List<double> silence(double seconds) => List<double>.filled(
          (envelopeSampleRate * seconds).round(),
          0,
        );
    List<double> noise(double amplitude, double seconds) {
      final random = math.Random(7);
      return <double>[
        for (var i = 0; i < (envelopeSampleRate * seconds).round(); i++)
          amplitude * (random.nextDouble() * 2 - 1),
      ];
    }

    test('the sound-segment RMS ignores the silence around the sound', () {
      // Why Aspect 6 is matched on the sound's own extent and not on a fixed
      // window: the same 0.1 s burst reads 12 dB quieter on Aspect 4's 300 ms
      // measure once it is padded with silence, and identically on this one.
      final bare = tone(0.5, 440, 0.1);
      final padded = <double>[...silence(0.05), ...bare, ...silence(0.4)];
      // Not exactly equal: the segment is found on a 20 ms window, so it
      // starts up to a window early and ends up to a window late, and on a
      // sound only 0.1 s long that costs about a decibel. It is a fixed cost
      // of how the clip is trimmed rather than of how long the sound is, so
      // eight clips trimmed the same way still match each other far more
      // tightly than this — to 0.09 dB as encoded.
      expect(
        soundSegmentRmsDbfs(padded),
        closeTo(soundSegmentRmsDbfs(bare), 1.5),
      );
      expect(
        loudest300msDbfs(padded),
        lessThan(loudest300msDbfs(bare) - 5),
      );
      // A sine's RMS is 3.01 dB below its peak.
      expect(soundSegmentRmsDbfs(bare), closeTo(peakDbfs(bare) - 3.01, 0.3));
    });

    test('silence and clips shorter than a window hold no sound to measure',
        () {
      expect(soundSegmentRmsDbfs(silence(0.1)), toDbfs(0));
      expect(soundSegmentRmsDbfs(<double>[0.5, -0.5]), toDbfs(0));
    });

    test('a steady tone measures as its own frequency, voiced throughout', () {
      for (final hz in <double>[110, 220, 440]) {
        final pitch = estimatePitch(tone(0.5, hz, 0.5));
        expect(pitch.isPitched, isTrue, reason: '$hz Hz read as $pitch');
        expect(
          pitch.medianHz,
          closeTo(hz, hz * 0.05),
          reason: '$hz Hz read as $pitch',
        );
        expect(pitch.voicedFraction, 1.0);
      }
    });

    test('a pitch below the search range comes back unpitched', () {
      // The estimator looks between 70 Hz and 1.4 kHz. Below that there is no
      // period inside the range to find, so the frame must read as unvoiced
      // rather than as the shortest lag searched — which is what it did
      // before the correlation was normalised.
      final pitch = estimatePitch(tone(0.5, 50, 0.5));
      expect(pitch.medianHz, isNull, reason: 'read as $pitch');
      expect(pitch.isPitched, isFalse);
      expect(pitch.toString(), contains('unpitched'));
    });

    test('a pitch above the range reads as a period of it inside the range',
        () {
      // Documented behaviour rather than a defect: three cycles of a 3 kHz
      // tone are one cycle of a 1 kHz one, and autocorrelation cannot tell
      // the two readings apart once 3 kHz is outside the search range. It is
      // why the high band sits at 900 Hz, well inside the range, rather than
      // at its 1.4 kHz edge.
      final pitch = estimatePitch(tone(0.5, 3000, 0.5));
      expect(pitch.medianHz, lessThanOrEqualTo(pitchFmax));
      expect(pitch.medianHz, closeTo(1002, 10));
    });

    test('a strong long period wins over a weak short one', () {
      // Every multiple of a period correlates about as well as the period, so
      // picking the shortest peak outright would report a harmonic. The
      // margin is what makes a weak 1 kHz component lose to the 200 Hz
      // fundamental it sits on.
      final samples = <double>[
        for (var i = 0; i < (envelopeSampleRate * 0.5).round(); i++)
          0.15 * math.sin(2 * math.pi * 1000 * i / envelopeSampleRate) +
              0.85 * math.sin(2 * math.pi * 200 * i / envelopeSampleRate),
      ];
      expect(estimatePitch(samples).medianHz, closeTo(200, 10));
    });

    test('broadband noise is not voiced, and says how many frames it had', () {
      final pitch = estimatePitch(noise(0.5, 0.5));
      expect(pitch.isPitched, isFalse, reason: 'read as $pitch');
      expect(pitch.measuredFrames, greaterThan(10));
      expect(pitch.toString(), endsWith('frames voiced)'));
    });

    test('a tone under half the clip reads pitched but not voiced throughout',
        () {
      // The gate [pitchedVoicedFractionMin] exists because an autocorrelation
      // peak turns up in noise too. A clip that is mostly breath with a little
      // voice in it must not pass as a pitch answer.
      final samples = <double>[
        ...noise(0.5, 0.4),
        ...tone(0.5, 300, 0.1),
      ];
      final pitch = estimatePitch(samples);
      expect(pitch.medianHz, isNotNull);
      expect(pitch.voicedFraction, lessThan(pitchedVoicedFractionMin));
      expect(pitch.isPitched, isFalse, reason: 'read as $pitch');
      expect(pitch.toString(), contains('Hz'));
    });

    test('an even run of voiced frames takes the middle two', () {
      // 4100 samples is the length that leaves six frames rather than five,
      // so the even branch of the median is the one taken.
      final samples = <double>[
        for (var i = 0; i < 4100; i++)
          0.5 * math.sin(2 * math.pi * 440 * i / envelopeSampleRate),
      ];
      final pitch = estimatePitch(samples);
      expect(pitch.measuredFrames, 6);
      expect(pitch.voicedFraction, 1.0);
      expect(pitch.medianHz, closeTo(440, 22));
    });

    test('silence, a flat level and a clip under one frame are all unvoiced',
        () {
      final quiet = estimatePitch(silence(0.5));
      expect(quiet.medianHz, isNull);
      expect(quiet.measuredFrames, greaterThan(0));
      expect(quiet.voicedFraction, 0.0);
      // A constant level is loud enough to measure but has no variation to
      // correlate, so it must read as unvoiced rather than divide by zero.
      final flat = estimatePitch(
        List<double>.filled((envelopeSampleRate * 0.5).round(), 0.3),
      );
      expect(flat.medianHz, isNull);
      expect(flat.measuredFrames, greaterThan(0));
      final tiny = estimatePitch(<double>[0.5, -0.5]);
      expect(tiny.medianHz, isNull);
      expect(tiny.measuredFrames, 0);
    });

    test('decimation keeps a low tone and averages a near-Nyquist one away',
        () {
      // The averaging before decimation is what stops content above the new
      // 5.5 kHz Nyquist folding down onto the pitch being measured.
      final low = decimateForPitch(tone(0.5, 200, 0.1));
      expect(low.length, (envelopeSampleRate * 0.1).round() ~/ 4);
      expect(
        peakDbfs(low),
        closeTo(peakDbfs(tone(0.5, 200, 0.1)), 1),
      );
      final high = decimateForPitch(tone(0.5, 11025, 0.1));
      expect(
        peakDbfs(high),
        lessThan(peakDbfs(low) - 20),
        reason: 'content at the decimated sample rate must be averaged away, '
            'not aliased down to DC',
      );
    });
  });
}
