@TestOn('vm')
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect4_sounds.dart';

import 'audio_credits_test_helper.dart';
import 'audio_envelope_test_helper.dart';

/// The four rhyme families and their two words, as the keys encode them.
const Map<String, List<String>> _families = {
  'carfamily': <String>['car', 'star'],
  'dogfamily': <String>['dog', 'frog'],
  'rainfamily': <String>['rain', 'train'],
  'shoefamily': <String>['shoe', 'two'],
};

/// Level figures stated in `AUDIO_CREDITS.md` → "How these clips were
/// modified". They are asserted here so the record and the files cannot drift:
/// change the two together or this test fails.
const double _levelTargetDbfs = -17.5;
const double _levelToleranceDb = 1;
const double _levelSpreadDb = 0.5;

/// Sample-peak ceiling, 0.5 dB under the -1.5 dBFS true-peak ceiling in
/// `AUDIO_CREDITS.md` so inter-sample peaks above the sample peak still clear
/// it. Measuring true peak needs oversampling ffmpeg does not expose here.
const double _samplePeakCeilingDbfs = -2;

/// Longest a clip holding one spoken word can plausibly be.
///
/// The eight bundled words run 0.64–1.04 s. A clip much past that is a phrase,
/// a repeat or a word with a tail of room on the end.
const double _maxClipSeconds = 1.5;

/// Longest the word itself may last inside its clip.
const double _maxWordSeconds = 1.2;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('aspect4SoundPaths', () {
    test('contains exactly the 8 words of the 4 rhyme families', () {
      expect(aspect4SoundPaths, hasLength(8));
      for (final family in _families.entries) {
        for (final word in family.value) {
          expect(
            aspect4SoundPaths,
            contains('${family.key}_$word'),
            reason: '"$word" is missing from the ${family.key} family',
          );
        }
      }
    });

    test('every key is <family>family_<word>', () {
      final key = RegExp(r'^([a-z]+)family_([a-z]+)$');
      for (final entry in aspect4SoundPaths.keys) {
        expect(
          key.hasMatch(entry),
          isTrue,
          reason: '"$entry" must group its family into the key, so the map '
              'can stay flat for rowsForPaths() and bundledSoundPathsByAspect',
        );
      }
    });

    test('every family holds exactly two words, one of which names it', () {
      final grouped = <String, List<String>>{};
      for (final key in aspect4SoundPaths.keys) {
        final parts = key.split('_');
        grouped.putIfAbsent(parts.first, () => <String>[]).add(parts.last);
      }
      expect(grouped, hasLength(4), reason: 'Aspect 4 needs 4 rhyme families');
      grouped.forEach((family, words) {
        expect(
          words,
          hasLength(2),
          reason: '$family must pair exactly two words, found $words',
        );
        expect(
          words,
          contains(family.replaceAll('family', '')),
          reason: '$family must be named after one of its words, found $words',
        );
      });
    });

    test('no word belongs to two families', () {
      // A word that rhymed with two families would have two valid partners,
      // and the matching activity could not mark a pairing wrong.
      final words = aspect4SoundPaths.keys.map((k) => k.split('_').last);
      expect(
        words.toSet(),
        hasLength(words.length),
        reason: 'the same word appears in two rhyme families: $words',
      );
    });

    test('every path points into assets/sounds/aspect4/ and is an mp3', () {
      for (final entry in aspect4SoundPaths.entries) {
        expect(
          entry.value,
          'assets/sounds/aspect4/${entry.key}.mp3',
          reason: 'path for "${entry.key}" must be derived from its key',
        );
      }
    });

    test('every asset loads from the bundle with non-empty audio data',
        () async {
      for (final entry in aspect4SoundPaths.entries) {
        final data = await rootBundle.load(entry.value);
        expect(
          data.lengthInBytes,
          greaterThan(1024),
          reason: '${entry.value} loaded but is implausibly small',
        );
      }
    });

    test('every asset is short enough to be a single word', () async {
      // At the bundled 128 kbps, 1.5 seconds is about 24 kB; 32 kB would be
      // two seconds, which is a phrase rather than one spoken word.
      for (final entry in aspect4SoundPaths.entries) {
        final data = await rootBundle.load(entry.value);
        expect(
          data.lengthInBytes,
          lessThan(32 * 1024),
          reason: '${entry.value} is too long to be one spoken word',
        );
      }
    });

    test('every asset loads with networking unavailable', () async {
      // The clips are bundled, so loading them must not touch the network.
      // Any HttpClient created inside this zone fails the test.
      await HttpOverrides.runZoned(
        () async {
          for (final path in aspect4SoundPaths.values) {
            final data = await rootBundle.load(path);
            expect(data.lengthInBytes, greaterThan(1024));
          }
        },
        createHttpClient: (_) => throw StateError(
          'Aspect 4 audio must come from the bundle, never the network',
        ),
      );
    });
  });

  group('every clip is one spoken word', () {
    // Rhyming Pairs plays a card's word when the child taps it, and the child
    // decides whether two cards rhyme by their endings. A clip that holds a
    // second word, a repeat, or silence where the word should be breaks that
    // judgement, so the shape of the shipped bytes is asserted rather than
    // argued for in a pull request. Whether the word is *recognisably* the
    // named word stays a human gate (`CLAUDE.md` → Audio licensing).
    test('each clip holds exactly one word, and it is not silent', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final entry in aspect4SoundPaths.entries) {
        final samples = decodeMonoSamples(entry.value);
        final segments = detectSpeechSegments(samples);
        expect(
          segments,
          hasLength(1),
          reason: '${entry.key} must hold one word, found '
              '${segments.length}: $segments',
        );
        expect(
          samples.length / envelopeSampleRate,
          lessThanOrEqualTo(_maxClipSeconds),
          reason: '${entry.key} is longer than one word needs',
        );
        expect(
          segments.single.durationSeconds,
          inInclusiveRange(0.1, _maxWordSeconds),
          reason: '${entry.key} speaks for '
              '${segments.single.durationSeconds.toStringAsFixed(2)}s, which '
              'is not one single-syllable word',
        );
      }
    });

    test('each clip is matched to the set and clears the peak ceiling', () {
      // The eight words are heard against each other within a single round,
      // so one card jumping out or disappearing is a defect in the activity.
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      final levels = <String, double>{};
      for (final entry in aspect4SoundPaths.entries) {
        final samples = decodeMonoSamples(entry.value);
        levels[entry.key] = loudest300msDbfs(samples);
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
              'on its loudest 300 ms, not the $_levelTargetDbfs dBFS '
              'AUDIO_CREDITS.md records for the set',
        );
      }
      final spread =
          levels.values.reduce(math.max) - levels.values.reduce(math.min);
      expect(
        spread,
        lessThanOrEqualTo(_levelSpreadDb),
        reason: 'the eight words must sound even against each other; they '
            'span ${spread.toStringAsFixed(2)} dB: $levels',
      );
    });
  });

  group('AUDIO_CREDITS.md — Aspect 4 rows', () {
    late List<CreditsRow> rows;

    setUpAll(() {
      rows = rowsForPaths(readCreditsRows(), aspect4SoundPaths);
    });

    test('has exactly one row per Aspect 4 word', () {
      final credited = rows.map((r) => r.key).toList();
      for (final key in aspect4SoundPaths.keys) {
        expect(
          credited,
          contains(key),
          reason: '"$key" is bundled but has no AUDIO_CREDITS.md row',
        );
      }
      expect(
        credited,
        hasLength(credited.toSet().length),
        reason: 'duplicate AUDIO_CREDITS.md rows for an Aspect 4 word',
      );
      expect(rows, hasLength(aspect4SoundPaths.length));
    });

    test('every row is credited to a bundled Aspect 4 word', () {
      for (final row in rows) {
        expect(
          aspect4SoundPaths,
          contains(row.key),
          reason: '"${row.key}" is credited but is not in aspect4SoundPaths',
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

    test('every Attribution row is listed for in-app credit', () {
      // CC-BY is only discharged by crediting the clip to app users
      // (`CLAUDE.md` → Audio licensing), so a row that declares Attribution
      // must also appear in the section the credits screen is built from.
      final credits = File('AUDIO_CREDITS.md').readAsStringSync();
      final section = credits.split(
        '## Clips requiring in-app attribution (CC-BY)',
      );
      expect(
        section,
        hasLength(2),
        reason: 'AUDIO_CREDITS.md must keep its CC-BY section',
      );
      for (final row in rows.where((r) => r.licence == 'Attribution')) {
        expect(
          section.last,
          contains(row.key),
          reason: '"${row.key}" is CC-BY but is not listed under "Clips '
              'requiring in-app attribution", so the credits screen would '
              'ship without it',
        );
      }
    });
  });

  group('layering', () {
    test('no View or ViewModel imports aspect4_sounds.dart', () {
      expect(
        viewLayerImportersOf('aspect4_sounds.dart'),
        isEmpty,
        reason: 'aspect4_sounds.dart may only be used from data/repository/',
      );
    });
  });

  group('the one-word guard itself', () {
    // The quality argument for these clips rests on the guard above, so the
    // guard is tested on signals whose shape is known rather than only on the
    // clips it is meant to vet.
    List<double> tone(double amplitude, int lengthSamples) => <double>[
          for (var i = 0; i < lengthSamples; i++)
            amplitude * math.sin(2 * math.pi * 220 * i / envelopeSampleRate),
        ];
    List<double> silence(int lengthSamples) =>
        List<double>.filled(lengthSamples, 0);

    test('one run of speech between silences reads as one word', () {
      final samples = <double>[
        ...silence(envelopeSampleRate ~/ 20),
        ...tone(0.5, (envelopeSampleRate * 0.4).round()),
        ...silence(envelopeSampleRate ~/ 20),
      ];
      final segments = detectSpeechSegments(samples);
      expect(segments, hasLength(1));
      expect(segments.single.startSeconds, closeTo(0.05, 0.02));
      expect(segments.single.durationSeconds, closeTo(0.4, 0.03));
      expect(segments.single.toString(), startsWith('speech 0.0'));
    });

    test('a quiet consonant inside a word does not split it', () {
      // 20 dB below the vowel, and a 60 ms stop closure: both inside a word.
      final samples = <double>[
        ...tone(0.5, (envelopeSampleRate * 0.1).round()),
        ...tone(0.05, (envelopeSampleRate * 0.06).round()),
        ...silence((envelopeSampleRate * 0.06).round()),
        ...tone(0.5, (envelopeSampleRate * 0.2).round()),
      ];
      expect(detectSpeechSegments(samples), hasLength(1));
    });

    test('two words separated by real silence are both counted', () {
      final samples = <double>[
        ...tone(0.5, (envelopeSampleRate * 0.3).round()),
        ...silence((envelopeSampleRate * 0.3).round()),
        ...tone(0.5, (envelopeSampleRate * 0.3).round()),
      ];
      expect(detectSpeechSegments(samples), hasLength(2));
    });

    test('silence and clips shorter than a window hold no speech', () {
      expect(detectSpeechSegments(silence(envelopeSampleRate ~/ 10)), isEmpty);
      expect(detectSpeechSegments(<double>[0.5, -0.5]), isEmpty);
    });

    test('a longer window reads a lower level on a short burst', () {
      // Why Aspect 4 is matched on 300 ms and Aspect 3 on 20 ms: a window
      // wider than the sound averages in the quiet around it.
      final samples = <double>[
        ...tone(0.5, (envelopeSampleRate * 0.05).round()),
        ...silence((envelopeSampleRate * 0.5).round()),
      ];
      expect(loudest20msDbfs(samples), greaterThan(loudest300msDbfs(samples)));
      expect(loudestWindowDbfs(samples, 20), loudest20msDbfs(samples));
      expect(loudestWindowDbfs(samples, 300), loudest300msDbfs(samples));
    });

    test('a window longer than the clip falls back to its peak', () {
      final samples = tone(0.5, (envelopeSampleRate * 0.05).round());
      expect(loudestWindowDbfs(samples, 300), peakDbfs(samples));
    });
  });
}
