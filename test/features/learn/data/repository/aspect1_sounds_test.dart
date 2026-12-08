@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect1_sounds.dart';

/// Licence values accepted by `CLAUDE.md` → Audio licensing. Anything else —
/// including `Attribution NonCommercial` — is a hard fail.
const Set<String> acceptedLicences = {'Creative Commons 0', 'Attribution'};

/// One parsed row of the `AUDIO_CREDITS.md` table.
class CreditsRow {
  const CreditsRow({
    required this.key,
    required this.soundName,
    required this.freesoundId,
    required this.author,
    required this.url,
    required this.licence,
    required this.earChecked,
  });

  final String key;
  final String soundName;
  final String freesoundId;
  final String author;
  final String url;
  final String licence;

  /// `pending`, or the `YYYY-MM-DD` date a person listened to the clip.
  final String earChecked;
}

/// Parses the pipe-delimited credits table out of `AUDIO_CREDITS.md`.
///
/// Only rows whose first cell is a backticked key are treated as credits
/// rows, so prose and header/separator lines are ignored.
List<CreditsRow> parseCreditsRows(String markdown) {
  final rows = <CreditsRow>[];
  for (final line in markdown.split('\n')) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('|')) continue;
    // The outer pipes produce a leading and a trailing empty cell, so a
    // seven-column row splits into nine parts.
    final parts = trimmed.split('|').map((c) => c.trim()).toList();
    if (parts.length != 9) continue;
    final key = parts[1];
    if (!key.startsWith('`') || !key.endsWith('`') || key.length < 3) continue;
    rows.add(
      CreditsRow(
        key: key.substring(1, key.length - 1),
        soundName: parts[2],
        freesoundId: parts[3],
        author: parts[4],
        url: parts[5],
        licence: parts[6],
        earChecked: parts[7],
      ),
    );
  }
  return rows;
}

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

  group('AUDIO_CREDITS.md', () {
    late List<CreditsRow> rows;

    setUpAll(() {
      final file = File('AUDIO_CREDITS.md');
      expect(
        file.existsSync(),
        isTrue,
        reason: 'AUDIO_CREDITS.md must exist at the repository root',
      );
      rows = parseCreditsRows(file.readAsStringSync());
    });

    test('has a row for every key in aspect1SoundPaths', () {
      final credited = rows.map((r) => r.key).toSet();
      for (final key in aspect1SoundPaths.keys) {
        expect(
          credited,
          contains(key),
          reason: '"$key" is bundled but has no AUDIO_CREDITS.md row',
        );
      }
    });

    test('has no row for a sound that is not bundled', () {
      for (final row in rows) {
        expect(
          aspect1SoundPaths,
          contains(row.key),
          reason: '"${row.key}" is credited but is not in aspect1SoundPaths',
        );
      }
    });

    test('credits exactly one row per bundled sound', () {
      final keys = rows.map((r) => r.key).toList();
      expect(keys, hasLength(keys.toSet().length), reason: 'duplicate rows');
      expect(rows, hasLength(aspect1SoundPaths.length));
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

    test('every row records full provenance', () {
      for (final row in rows) {
        expect(row.soundName, isNotEmpty, reason: '${row.key}: sound name');
        expect(row.author, isNotEmpty, reason: '${row.key}: author');
        expect(
          int.tryParse(row.freesoundId),
          isNotNull,
          reason: '${row.key}: Freesound id must be numeric',
        );
        expect(
          row.url,
          startsWith('https://freesound.org/'),
          reason: '${row.key}: sound URL must point at Freesound',
        );
        expect(
          row.url,
          contains(row.freesoundId),
          reason: '${row.key}: sound URL must match the Freesound id',
        );
      }
    });
  });

  group('parseCreditsRows', () {
    test('ignores prose, headers and separator lines', () {
      const markdown = '''
# Credits

Some prose about licensing.

| Key | Sound | Freesound ID | Author | Sound URL | Licence | Ear-checked |
|---|---|---|---|---|---|---|
| `rain` | Rain Loop 1 | 584945 | richwise | https://freesound.org/x/584945/ | Creative Commons 0 | 2026-12-08 |

More prose.
''';
      final rows = parseCreditsRows(markdown);
      expect(rows, hasLength(1));
      expect(rows.single.key, 'rain');
      expect(rows.single.soundName, 'Rain Loop 1');
      expect(rows.single.freesoundId, '584945');
      expect(rows.single.author, 'richwise');
      expect(rows.single.licence, 'Creative Commons 0');
      expect(rows.single.earChecked, '2026-12-08');
    });

    test('ignores a table row whose key is not backticked', () {
      const markdown =
          '| rain | Rain | 1 | a | https://freesound.org/1/ | CC0 | pending |';
      expect(parseCreditsRows(markdown), isEmpty);
    });

    test('ignores a row with the wrong number of columns', () {
      const markdown = '| `rain` | Rain | 1 |';
      expect(parseCreditsRows(markdown), isEmpty);
    });
  });

  group('layering', () {
    test('no View or ViewModel imports aspect1_sounds.dart', () {
      final offenders = <String>[];
      for (final entity in Directory('lib').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final isViewOrViewModel = entity.path.contains('/view/') ||
            entity.path.contains('/viewmodel/');
        if (!isViewOrViewModel) continue;
        if (entity.readAsStringSync().contains('aspect1_sounds.dart')) {
          offenders.add(entity.path);
        }
      }
      expect(
        offenders,
        isEmpty,
        reason: 'aspect1_sounds.dart may only be used from data/repository/',
      );
    });
  });
}
