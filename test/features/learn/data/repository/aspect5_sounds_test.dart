@TestOn('vm')
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect5_sounds.dart';

import 'audio_credits_test_helper.dart';
import 'audio_envelope_test_helper.dart';

/// One Aspect 5 alliteration group: the sound its first three words share,
/// and the odd word that does not share it.
class _Group {
  const _Group({
    required this.phoneme,
    required this.sharing,
    required this.odd,
  });

  /// The group's shared initial phoneme, which is also its key prefix.
  final String phoneme;

  /// The three words that begin with [phoneme].
  final List<String> sharing;

  /// The one word that does not.
  final String odd;

  List<String> get words => <String>[...sharing, odd];
}

/// The four groups, as the keys encode them.
const List<_Group> _groups = <_Group>[
  _Group(phoneme: 'k', sharing: <String>['cow', 'key', 'king'], odd: 'egg'),
  _Group(phoneme: 'l', sharing: <String>['lion', 'leaf', 'lemon'], odd: 'fire'),
  _Group(
    phoneme: 'b',
    sharing: <String>['bear', 'boat', 'butterfly'],
    odd: 'juice',
  ),
  _Group(
    phoneme: 'h',
    sharing: <String>['horse', 'helicopter', 'hammer'],
    odd: 'mouse',
  ),
];

/// The initial phoneme of every word in the set.
///
/// Spelled out rather than derived from the first letter of the word, because
/// Phase 1 is oral: `cow` begins with /k/ and `key` begins with /k/, and the
/// c/k spelling split is irrelevant until Phase 2. Deriving the phoneme from
/// the spelling would make `kgroup` look wrong and would let a group whose
/// words only *look* alike pass.
const Map<String, String> _initialPhonemes = {
  'cow': 'k',
  'key': 'k',
  'king': 'k',
  'egg': 'e',
  'lion': 'l',
  'leaf': 'l',
  'lemon': 'l',
  'fire': 'f',
  'bear': 'b',
  'boat': 'b',
  'butterfly': 'b',
  'juice': 'j',
  'horse': 'h',
  'helicopter': 'h',
  'hammer': 'h',
  'mouse': 'm',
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
/// The sixteen bundled clips run 0.63–1.22 s. Unlike Aspect 4 this set holds
/// multi-syllable words — *butterfly*, *helicopter* — so the ceiling is set
/// above the longest of them rather than at a single syllable's length, and
/// the one-word guard below is what rules out a second word.
const double _maxClipSeconds = 1.5;

/// Longest the word itself may last inside its clip.
///
/// *helicopter*, the longest, is spoken for 1.00 s.
const double _maxWordSeconds = 1.2;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('aspect5SoundPaths', () {
    test('contains exactly the 16 words of the 4 groups', () {
      expect(aspect5SoundPaths, hasLength(16));
      for (final group in _groups) {
        for (final word in group.words) {
          expect(
            aspect5SoundPaths,
            contains('${group.phoneme}group_$word'),
            reason: '"$word" is missing from the ${group.phoneme} group',
          );
        }
      }
    });

    test('every key is <phoneme>group_<word>', () {
      final key = RegExp(r'^([a-z])group_([a-z]+)$');
      for (final entry in aspect5SoundPaths.keys) {
        expect(
          key.hasMatch(entry),
          isTrue,
          reason: '"$entry" must group its shared sound into the key, so the '
              'map can stay flat for rowsForPaths() and '
              'bundledSoundPathsByAspect',
        );
      }
    });

    test('every group holds four words, three sharing its initial sound', () {
      // This is the activity: three words that start alike and one that does
      // not. A group of four alike, or of two and two, has no odd one out.
      final grouped = <String, List<String>>{};
      for (final key in aspect5SoundPaths.keys) {
        final parts = key.split('_');
        grouped
            .putIfAbsent(parts.first.replaceAll('group', ''), () => <String>[])
            .add(parts.last);
      }
      expect(grouped, hasLength(4), reason: 'Aspect 5 needs 4 groups');
      grouped.forEach((phoneme, words) {
        expect(
          words,
          hasLength(4),
          reason: '$phoneme must hold exactly four words, found $words',
        );
        final sharing =
            words.where((w) => _initialPhonemes[w] == phoneme).toList();
        expect(
          sharing,
          hasLength(3),
          reason: '$phoneme group must hold exactly three words beginning '
              'with /$phoneme/, found $sharing in $words',
        );
      });
    });

    test('every word has a known initial phoneme', () {
      for (final key in aspect5SoundPaths.keys) {
        expect(
          _initialPhonemes,
          contains(key.split('_').last),
          reason: '"$key" has no initial phoneme recorded, so whether it is '
              'the odd one out cannot be checked',
        );
      }
    });

    test('each group has exactly one odd word, and it is the recorded one', () {
      for (final group in _groups) {
        final odd = group.words
            .where((w) => _initialPhonemes[w] != group.phoneme)
            .toList();
        expect(
          odd,
          <String>[group.odd],
          reason: 'the ${group.phoneme} group must have exactly one odd word',
        );
      }
    });

    test('no odd word starts with another group\'s shared sound', () {
      // Two groups whose odd word is the other group's sound would make the
      // same clip the answer in one round and a distractor in the next.
      final shared = _groups.map((g) => g.phoneme).toSet();
      for (final group in _groups) {
        expect(
          shared,
          isNot(contains(_initialPhonemes[group.odd])),
          reason: '"${group.odd}" begins with a sound another group is built '
              'on, so it is both the odd one out and a group member',
        );
      }
    });

    test('no word belongs to two groups', () {
      // A word in two groups would be the odd one out in one and not in the
      // other, which is a contradiction a child would hear as unfairness.
      final words = aspect5SoundPaths.keys.map((k) => k.split('_').last);
      expect(
        words.toSet(),
        hasLength(words.length),
        reason: 'the same word appears in two groups: $words',
      );
    });

    test('every path points into assets/sounds/aspect5/ and is an mp3', () {
      for (final entry in aspect5SoundPaths.entries) {
        expect(
          entry.value,
          'assets/sounds/aspect5/${entry.key}.mp3',
          reason: 'path for "${entry.key}" must be derived from its key',
        );
      }
    });

    test('every asset loads from the bundle with non-empty audio data',
        () async {
      for (final entry in aspect5SoundPaths.entries) {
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
      for (final entry in aspect5SoundPaths.entries) {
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
          for (final path in aspect5SoundPaths.values) {
            final data = await rootBundle.load(path);
            expect(data.lengthInBytes, greaterThan(1024));
          }
        },
        createHttpClient: (_) => throw StateError(
          'Aspect 5 audio must come from the bundle, never the network',
        ),
      );
    });
  });

  group('every clip is one spoken word', () {
    // Odd One Out plays each of four words and asks the child which one starts
    // differently. A clip that holds a second word, a repeat, or silence where
    // the word should be breaks that judgement, so the shape of the shipped
    // bytes is asserted rather than argued for in a pull request. Whether the
    // word is *recognisably* the named word stays a human gate (`CLAUDE.md` →
    // Audio licensing).
    test('each clip holds exactly one word, and it is not silent', () {
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      for (final entry in aspect5SoundPaths.entries) {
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
              'is not one word',
        );
      }
    });

    test('each clip is matched to the set and clears the peak ceiling', () {
      // All sixteen words are heard against each other across the activity,
      // and a group's four within a single round, so one clip jumping out is
      // both a defect and — since the odd word is the answer — a way to be
      // right without listening for the sound.
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      final levels = <String, double>{};
      for (final entry in aspect5SoundPaths.entries) {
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
        reason: 'the sixteen words must sound even against each other; they '
            'span ${spread.toStringAsFixed(2)} dB: $levels',
      );
    });
  });

  group('nothing but the initial sound gives the odd word away', () {
    test('the odd word is never the longest or the shortest in its group', () {
      // A child who learned "the answer is the long one" would score well
      // without ever hearing an initial sound, so the odd word is spoken for
      // longer than one of its group and less time than another.
      if (!ffmpegAvailable) {
        markTestSkipped(ffmpegMissingReason);
        return;
      }
      double spokenSeconds(String word, String phoneme) {
        final path = aspect5SoundPaths['${phoneme}group_$word']!;
        final segments = detectSpeechSegments(decodeMonoSamples(path));
        return segments.single.durationSeconds;
      }

      for (final group in _groups) {
        final sharing = <String, double>{
          for (final word in group.sharing)
            word: spokenSeconds(word, group.phoneme),
        };
        final odd = spokenSeconds(group.odd, group.phoneme);
        expect(
          odd,
          greaterThan(sharing.values.reduce(math.min)),
          reason: '"${group.odd}" is the shortest word in the '
              '${group.phoneme} group, so it can be picked without listening '
              'to how it starts: $odd vs $sharing',
        );
        expect(
          odd,
          lessThan(sharing.values.reduce(math.max)),
          reason: '"${group.odd}" is the longest word in the '
              '${group.phoneme} group, so it can be picked without listening '
              'to how it starts: $odd vs $sharing',
        );
      }
    });

    test('every clip in the set is credited to one speaker', () {
      // A group that changed voice on its odd word would hand the answer over
      // without a sound ever being compared. Aspect 4 is split across two
      // speakers and says so; Aspect 5 must not be.
      final authors = rowsForPaths(readCreditsRows(), aspect5SoundPaths)
          .map((r) => r.author)
          .toSet();
      expect(
        authors,
        hasLength(1),
        reason: 'Aspect 5 must be one voice throughout, found $authors',
      );
    });
  });

  group('AUDIO_CREDITS.md — Aspect 5 rows', () {
    late List<CreditsRow> rows;

    setUpAll(() {
      rows = rowsForPaths(readCreditsRows(), aspect5SoundPaths);
    });

    test('has exactly one row per Aspect 5 word', () {
      final credited = rows.map((r) => r.key).toList();
      for (final key in aspect5SoundPaths.keys) {
        expect(
          credited,
          contains(key),
          reason: '"$key" is bundled but has no AUDIO_CREDITS.md row',
        );
      }
      expect(
        credited,
        hasLength(credited.toSet().length),
        reason: 'duplicate AUDIO_CREDITS.md rows for an Aspect 5 word',
      );
      expect(rows, hasLength(aspect5SoundPaths.length));
    });

    test('every row is credited to a bundled Aspect 5 word', () {
      for (final row in rows) {
        expect(
          aspect5SoundPaths,
          contains(row.key),
          reason: '"${row.key}" is credited but is not in aspect5SoundPaths',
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

    test('no row credits a sound another aspect already bundles', () {
      // Two keys pointing at one Freesound id would bundle the same recording
      // twice and credit it twice, which is waste in the app and noise in the
      // record. Aspect 5 draws on the pack Aspect 4 used, so this is the
      // mistake worth guarding.
      final elsewhere = readCreditsRows()
          .where((r) => !aspect5SoundPaths.containsKey(r.key))
          .map((r) => r.freesoundId)
          .toSet();
      for (final row in rows) {
        expect(
          elsewhere,
          isNot(contains(row.freesoundId)),
          reason: '"${row.key}" credits Freesound ${row.freesoundId}, which '
              'another aspect already bundles',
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
    test('no View or ViewModel imports aspect5_sounds.dart', () {
      expect(
        viewLayerImportersOf('aspect5_sounds.dart'),
        isEmpty,
        reason: 'aspect5_sounds.dart may only be used from data/repository/',
      );
    });
  });
}
