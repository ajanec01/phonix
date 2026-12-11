@TestOn('vm')
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect3_sounds.dart';

import 'audio_credits_test_helper.dart';
import 'audio_envelope_test_helper.dart';

/// Level figures stated in `AUDIO_CREDITS.md` → "How these clips were
/// modified". They are asserted here so the record and the files cannot drift:
/// change the two together or this test fails.
const double _levelTargetDbfs = -16.4;
const double _levelToleranceDb = 1;
const double _levelSpreadDb = 0.5;

/// Sample-peak ceiling, 0.5 dB under the -1.5 dBFS true-peak ceiling in
/// `AUDIO_CREDITS.md` so inter-sample peaks above the sample peak still clear
/// it. Measuring true peak needs oversampling ffmpeg does not expose here.
const double _samplePeakCeilingDbfs = -2;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('aspect3SoundPaths', () {
    test('contains exactly the 4 Aspect 3 body-percussion sounds', () {
      expect(aspect3SoundPaths, hasLength(4));
      expect(
        aspect3SoundPaths.keys,
        containsAll(<String>['clap', 'stamp', 'pat', 'click']),
      );
    });

    test('every path points into assets/sounds/aspect3/ and is an mp3', () {
      for (final entry in aspect3SoundPaths.entries) {
        expect(
          entry.value,
          'assets/sounds/aspect3/${entry.key}.mp3',
          reason: 'path for "${entry.key}" must be derived from its key',
        );
      }
    });

    test('every asset loads from the bundle with non-empty audio data',
        () async {
      for (final entry in aspect3SoundPaths.entries) {
        final data = await rootBundle.load(entry.value);
        expect(
          data.lengthInBytes,
          greaterThan(1024),
          reason: '${entry.value} loaded but is implausibly small',
        );
      }
    });

    test('every asset is short enough to be a single hit', () async {
      // Aspect 3 sequences a pattern of hits at a child's tapping speed, so
      // each clip is one hit under a second. At the bundled 128 kbps that is
      // about 16 kB; 48 kB would be roughly 3 seconds, which is a phrase
      // rather than a hit.
      for (final entry in aspect3SoundPaths.entries) {
        final data = await rootBundle.load(entry.value);
        expect(
          data.lengthInBytes,
          lessThan(48 * 1024),
          reason: '${entry.value} is too long to be one body-percussion hit',
        );
      }
    });

    test('every asset loads with networking unavailable', () async {
      // The clips are bundled, so loading them must not touch the network.
      // Any HttpClient created inside this zone fails the test.
      await HttpOverrides.runZoned(
        () async {
          for (final path in aspect3SoundPaths.values) {
            final data = await rootBundle.load(path);
            expect(data.lengthInBytes, greaterThan(1024));
          }
        },
        createHttpClient: (_) => throw StateError(
          'Aspect 3 audio must come from the bundle, never the network',
        ),
      );
    });
  });

  group('every clip is a single body-percussion hit', () {
    // The rhythm game plays these in a pattern the child copies back, so a
    // clip holding two taps makes every beat land as two: "clap, pat, clap"
    // would be heard as four hits rather than three. That is the property the
    // activity depends on, so it is asserted on the shipped bytes rather than
    // argued for in a pull request.
    test('each clip holds exactly one hit', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final entry in aspect3SoundPaths.entries) {
        final hits = detectHits(decodeMonoSamples(entry.value));
        expect(
          hits,
          hasLength(1),
          reason: '${entry.key} must be one hit, found ${hits.length}: $hits. '
              'A second burst reaching a quarter of the clip\'s own peak is '
              'an audible extra beat in a rhythm pattern.',
        );
      }
    });

    test('each clip is matched to the set and clears the peak ceiling', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      final levels = <String, double>{};
      for (final entry in aspect3SoundPaths.entries) {
        final samples = decodeMonoSamples(entry.value);
        levels[entry.key] = loudest20msDbfs(samples);
        expect(
          peakDbfs(samples),
          lessThanOrEqualTo(_samplePeakCeilingDbfs),
          reason: '${entry.key} peaks too close to full scale',
        );
      }
      for (final level in levels.entries) {
        expect(
          (level.value - _levelTargetDbfs).abs(),
          lessThanOrEqualTo(_levelToleranceDb),
          reason: '${level.key} is at ${level.value.toStringAsFixed(2)} dBFS '
              'on its loudest 20 ms, not the $_levelTargetDbfs dBFS '
              'AUDIO_CREDITS.md records for the set',
        );
      }
      final spread = levels.values.reduce(math.max) -
          levels.values.reduce(math.min);
      expect(
        spread,
        lessThanOrEqualTo(_levelSpreadDb),
        reason: 'the four hits must sound even against each other in a '
            'pattern; they span ${spread.toStringAsFixed(2)} dB: $levels',
      );
    });
  });

  group('AUDIO_CREDITS.md — Aspect 3 rows', () {
    late List<CreditsRow> rows;

    setUpAll(() {
      rows = rowsForPaths(readCreditsRows(), aspect3SoundPaths);
    });

    test('has exactly one row per Aspect 3 sound', () {
      final credited = rows.map((r) => r.key).toList();
      for (final key in aspect3SoundPaths.keys) {
        expect(
          credited,
          contains(key),
          reason: '"$key" is bundled but has no AUDIO_CREDITS.md row',
        );
      }
      expect(
        credited,
        hasLength(credited.toSet().length),
        reason: 'duplicate AUDIO_CREDITS.md rows for an Aspect 3 sound',
      );
      expect(rows, hasLength(aspect3SoundPaths.length));
    });

    test('every row is credited to a bundled Aspect 3 sound', () {
      for (final row in rows) {
        expect(
          aspect3SoundPaths,
          contains(row.key),
          reason: '"${row.key}" is credited but is not in aspect3SoundPaths',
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
  });

  group('layering', () {
    test('no View or ViewModel imports aspect3_sounds.dart', () {
      expect(
        viewLayerImportersOf('aspect3_sounds.dart'),
        isEmpty,
        reason: 'aspect3_sounds.dart may only be used from data/repository/',
      );
    });
  });
}
