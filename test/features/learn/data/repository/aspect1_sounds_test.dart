@TestOn('vm')
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect1_sounds.dart';

import 'audio_credits_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('aspect1SoundPaths', () {
    test('contains exactly the 13 Aspect 1 sounds', () {
      expect(aspect1SoundPaths, hasLength(13));
      expect(
        aspect1SoundPaths.keys,
        containsAll(<String>[
          'rain', 'traffic', 'birds', 'bell', 'dog',
          'cow', 'cat', 'duck', 'horse', 'sheep', 'pig', 'hen', 'goat',
        ]),
      );
    });

    test('every path points into assets/sounds/aspect1/ and is an mp3', () {
      for (final entry in aspect1SoundPaths.entries) {
        expect(
          entry.value,
          'assets/sounds/aspect1/${entry.key}.mp3',
          reason: 'path for "${entry.key}" must be derived from its key',
        );
      }
    });

    test('every asset loads from the bundle with non-empty audio data',
        () async {
      for (final entry in aspect1SoundPaths.entries) {
        final data = await rootBundle.load(entry.value);
        expect(
          data.lengthInBytes,
          greaterThan(1024),
          reason: '${entry.value} loaded but is implausibly small',
        );
      }
    });
  });

  group('AUDIO_CREDITS.md — Aspect 1 rows', () {
    late List<CreditsRow> rows;

    setUpAll(() {
      rows = rowsForPaths(readCreditsRows(), aspect1SoundPaths);
    });

    test('has exactly one row per Aspect 1 sound', () {
      final credited = rows.map((r) => r.key).toList();
      for (final key in aspect1SoundPaths.keys) {
        expect(
          credited,
          contains(key),
          reason: '"$key" is bundled but has no AUDIO_CREDITS.md row',
        );
      }
      expect(
        credited,
        hasLength(credited.toSet().length),
        reason: 'duplicate AUDIO_CREDITS.md rows for an Aspect 1 sound',
      );
      expect(rows, hasLength(aspect1SoundPaths.length));
    });

    test('every row is credited to a bundled Aspect 1 sound', () {
      for (final row in rows) {
        expect(
          aspect1SoundPaths,
          contains(row.key),
          reason: '"${row.key}" is credited but is not in aspect1SoundPaths',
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
    test('no View or ViewModel imports aspect1_sounds.dart', () {
      expect(
        viewLayerImportersOf('aspect1_sounds.dart'),
        isEmpty,
        reason: 'aspect1_sounds.dart may only be used from data/repository/',
      );
    });
  });
}
