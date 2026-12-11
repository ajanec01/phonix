@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect3_sounds.dart';

import 'audio_credits_test_helper.dart';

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
