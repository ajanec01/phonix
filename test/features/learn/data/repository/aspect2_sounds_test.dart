@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect2_sounds.dart';

import 'audio_credits_test_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('aspect2SoundPaths', () {
    test('contains exactly the 5 Aspect 2 instruments', () {
      expect(aspect2SoundPaths, hasLength(5));
      expect(
        aspect2SoundPaths.keys,
        containsAll(<String>['drum', 'trumpet', 'violin', 'piano', 'shaker']),
      );
    });

    test('every path points into assets/sounds/aspect2/ and is an mp3', () {
      for (final entry in aspect2SoundPaths.entries) {
        expect(
          entry.value,
          'assets/sounds/aspect2/${entry.key}.mp3',
          reason: 'path for "${entry.key}" must be derived from its key',
        );
      }
    });

    test('every asset loads from the bundle with non-empty audio data',
        () async {
      for (final entry in aspect2SoundPaths.entries) {
        final data = await rootBundle.load(entry.value);
        expect(
          data.lengthInBytes,
          greaterThan(1024),
          reason: '${entry.value} loaded but is implausibly small',
        );
      }
    });

    test('every asset loads with networking unavailable', () async {
      // The clips are bundled, so loading them must not touch the network.
      // Any HttpClient created inside this zone fails the test.
      await HttpOverrides.runZoned(
        () async {
          for (final path in aspect2SoundPaths.values) {
            final data = await rootBundle.load(path);
            expect(data.lengthInBytes, greaterThan(1024));
          }
        },
        createHttpClient: (_) => throw StateError(
          'Aspect 2 audio must come from the bundle, never the network',
        ),
      );
    });
  });

  group('AUDIO_CREDITS.md — Aspect 2 rows', () {
    late List<CreditsRow> rows;

    setUpAll(() {
      rows = rowsForPaths(readCreditsRows(), aspect2SoundPaths);
    });

    test('has exactly one row per Aspect 2 sound', () {
      final credited = rows.map((r) => r.key).toList();
      for (final key in aspect2SoundPaths.keys) {
        expect(
          credited,
          contains(key),
          reason: '"$key" is bundled but has no AUDIO_CREDITS.md row',
        );
      }
      expect(
        credited,
        hasLength(credited.toSet().length),
        reason: 'duplicate AUDIO_CREDITS.md rows for an Aspect 2 sound',
      );
      expect(rows, hasLength(aspect2SoundPaths.length));
    });

    test('every row is credited to a bundled Aspect 2 sound', () {
      for (final row in rows) {
        expect(
          aspect2SoundPaths,
          contains(row.key),
          reason: '"${row.key}" is credited but is not in aspect2SoundPaths',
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
    test('no View or ViewModel imports aspect2_sounds.dart', () {
      expect(
        viewLayerImportersOf('aspect2_sounds.dart'),
        isEmpty,
        reason: 'aspect2_sounds.dart may only be used from data/repository/',
      );
    });
  });
}
