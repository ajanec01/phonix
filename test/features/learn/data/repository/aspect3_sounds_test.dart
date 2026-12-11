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

    test('nothing sounds again after a clip\'s hit has decayed', () {
      // `detectHits` counts bursts reaching a quarter of the clip's peak, and
      // a second knee tap 21 dB down slipped under that: quiet enough to miss
      // the count, loud enough to be an extra beat. So the shape after the
      // hit is asserted too — once the decay is over, the clip stays over.
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final entry in aspect3SoundPaths.entries) {
        final headroom = decayFloorHeadroom(decodeMonoSamples(entry.value));
        expect(
          headroom,
          greaterThanOrEqualTo(decayFloorHeadroomDb),
          reason: '${entry.key} rises back to within '
              '${headroom.toStringAsFixed(1)} dB of its peak after the hit '
              'has decayed, so it holds a second attack rather than a tail',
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

  group('the single-hit guard itself', () {
    // The quality argument for these clips rests on the guard above, so the
    // guard is tested on signals whose shape is known rather than only on the
    // clips it is meant to vet.
    List<double> burst(double amplitude, int lengthSamples) => <double>[
          for (var i = 0; i < lengthSamples; i++)
            amplitude *
                math.exp(-8 * i / lengthSamples) *
                math.sin(2 * math.pi * 300 * i / envelopeSampleRate),
        ];
    List<double> silence(int lengthSamples) =>
        List<double>.filled(lengthSamples, 0);

    test('a lone hit that decays into silence clears the decay floor', () {
      final samples = <double>[
        ...burst(0.8, envelopeSampleRate ~/ 10),
        ...silence(envelopeSampleRate ~/ 10),
      ];
      expect(detectHits(samples), hasLength(1));
      expect(
        decayFloorHeadroom(samples),
        greaterThanOrEqualTo(decayFloorHeadroomDb),
      );
    });

    test('a second attack 21 dB down is missed by the hit count but caught '
        'by the decay floor', () {
      // 21 dB below peak is 8.9% of it — under the 25% a hit must reach, so
      // this is exactly the case that shipped and had to be re-cut.
      final samples = <double>[
        ...burst(0.8, envelopeSampleRate ~/ 20),
        ...silence(envelopeSampleRate ~/ 10),
        ...burst(0.8 * 0.089, envelopeSampleRate ~/ 20),
        ...silence(envelopeSampleRate ~/ 20),
      ];
      expect(
        detectHits(samples),
        hasLength(1),
        reason: 'a quarter-of-peak threshold cannot see a 21 dB-down attack',
      );
      final headroom = decayFloorHeadroom(samples);
      expect(headroom, closeTo(21, 2));
      expect(headroom, lessThan(decayFloorHeadroomDb));
    });

    test('two hits of the same size are both counted', () {
      final samples = <double>[
        ...burst(0.8, envelopeSampleRate ~/ 20),
        ...silence(envelopeSampleRate ~/ 10),
        ...burst(0.8, envelopeSampleRate ~/ 20),
      ];
      expect(detectHits(samples), hasLength(2));
    });

    test('silence and clips shorter than a window measure as empty', () {
      expect(detectHits(silence(envelopeSampleRate ~/ 10)), isEmpty);
      expect(decayFloorHeadroom(silence(envelopeSampleRate ~/ 10)),
          double.infinity);
      expect(detectHits(<double>[0.5, -0.5]), isEmpty);
      expect(decayFloorHeadroom(<double>[0.5, -0.5]), double.infinity);
    });
  });
}
