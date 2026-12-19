@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';

import 'audio_credits_test_helper.dart';

/// Cross-aspect assertions over `AUDIO_CREDITS.md`.
///
/// Each aspect's own test file checks that its sounds are credited; this file
/// checks the other direction over *every* bundled map at once, so a row can
/// never be left behind for a sound that is no longer bundled as Aspects 3–7
/// land.
void main() {
  group('AUDIO_CREDITS.md across every bundled aspect', () {
    late List<CreditsRow> rows;
    late Map<String, String> allSoundPaths;

    setUpAll(() {
      rows = readCreditsRows();
      allSoundPaths = {
        for (final paths in bundledSoundPathsByAspect.values) ...paths,
      };
    });

    test('credits at least one aspect', () {
      expect(bundledSoundPathsByAspect, isNotEmpty);
      expect(rows, isNotEmpty);
    });

    test('no row is credited to a sound that is not bundled', () {
      for (final row in rows) {
        expect(
          allSoundPaths,
          contains(row.key),
          reason: '"${row.key}" is credited but no aspect bundles it',
        );
      }
    });

    test('every bundled sound across every aspect has a row', () {
      final credited = rows.map((r) => r.key).toSet();
      for (final key in allSoundPaths.keys) {
        expect(
          credited,
          contains(key),
          reason: '"$key" is bundled but has no AUDIO_CREDITS.md row',
        );
      }
    });

    test('credits exactly one row per bundled sound', () {
      final keys = rows.map((r) => r.key).toList();
      expect(
        keys,
        hasLength(keys.toSet().length),
        reason: 'duplicate AUDIO_CREDITS.md rows',
      );
      expect(rows, hasLength(allSoundPaths.length));
    });

    test('no sound key is claimed by two aspects', () {
      final seen = <String, String>{};
      bundledSoundPathsByAspect.forEach((aspect, paths) {
        for (final key in paths.keys) {
          expect(
            seen,
            isNot(contains(key)),
            reason: '"$key" is bundled by both ${seen[key]} and $aspect, so '
                'one credits row cannot describe both',
          );
          seen[key] = aspect;
        }
      });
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

  group('soundAttributions against AUDIO_CREDITS.md', () {
    late List<CreditsRow> attributionRows;

    setUpAll(() {
      attributionRows =
          readCreditsRows().where((r) => r.licence == 'Attribution').toList();
    });

    test('credits exactly the keys the runtime map carries', () {
      expect(
        attributionRows.map((r) => r.key).toSet(),
        soundAttributions.keys.toSet(),
        reason: 'a CC-BY clip missing from soundAttributions would ship with '
            'no in-app credit, and an entry with no row has no provenance',
      );
    });

    test('every row agrees with its map entry field for field', () {
      for (final row in attributionRows) {
        final attribution = soundAttributions[row.key];
        expect(attribution, isNotNull, reason: '${row.key}: no map entry');
        expect(
          attribution!.soundName,
          row.soundName,
          reason: '${row.key}: sound name',
        );
        expect(attribution.author, row.author, reason: '${row.key}: author');
        expect(attribution.licence, row.licence, reason: '${row.key}: licence');
        expect(attribution.url, row.url, reason: '${row.key}: sound URL');
      }
    });

    test('holds no entry for a CC0 clip', () {
      final cc0Keys = readCreditsRows()
          .where((r) => r.licence == 'Creative Commons 0')
          .map((r) => r.key);
      for (final key in cc0Keys) {
        expect(
          soundAttributions,
          isNot(contains(key)),
          reason: '"$key" is CC0, so it needs no credit at runtime',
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
      expect(rows.single.url, 'https://freesound.org/x/584945/');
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

  group('rowsForPaths', () {
    test('keeps only the rows belonging to the given sound map', () {
      const markdown = '''
| `rain` | Rain | 1 | a | https://freesound.org/1/ | Creative Commons 0 | pending |
| `drum` | Drum | 2 | b | https://freesound.org/2/ | Creative Commons 0 | pending |
''';
      final rows = parseCreditsRows(markdown);
      final scoped = rowsForPaths(rows, const {'drum': 'x.mp3'});
      expect(scoped.map((r) => r.key), <String>['drum']);
    });
  });

  group('viewLayerImportersOf', () {
    test('finds nothing for a file no view layer references', () {
      expect(viewLayerImportersOf('definitely_not_a_real_file.dart'), isEmpty);
    });
  });

  // `viewLayerImportersOf` can only scan the real `lib/`, so the matching
  // itself is asserted here on literal sources. Without the double-quote
  // case a view could import a service in a form `flutter analyze
  // --fatal-infos` accepts while every layering guard stayed green.
  group('sourceImportsFile', () {
    test('matches a single-quoted import', () {
      expect(
        sourceImportsFile(
          "import '../data/service/sound_service.dart';",
          'sound_service.dart',
        ),
        isTrue,
      );
    });

    test('matches a double-quoted import', () {
      expect(
        sourceImportsFile(
          'import "../data/service/sound_service.dart";',
          'sound_service.dart',
        ),
        isTrue,
      );
    });

    test('matches a package: import in either quote style', () {
      const singleQuoted = "import 'package:phonix/features/learn/data/"
          "service/sound_service.dart';";
      const doubleQuoted = 'import "package:phonix/features/learn/data/'
          'service/sound_service.dart";';
      expect(sourceImportsFile(singleQuoted, 'sound_service.dart'), isTrue);
      expect(sourceImportsFile(doubleQuoted, 'sound_service.dart'), isTrue);
    });

    test('ignores a file whose name merely ends with the needle', () {
      for (final source in [
        "import '../data/service/bundled_sound_service.dart';",
        'import "../data/service/bundled_sound_service.dart";',
      ]) {
        expect(sourceImportsFile(source, 'sound_service.dart'), isFalse);
        expect(sourceImportsFile(source, 'bundled_sound_service.dart'), isTrue);
      }
    });

    test('ignores a doc comment that merely names the file', () {
      expect(
        sourceImportsFile(
          '/// See sound_service.dart for the interface.',
          'sound_service.dart',
        ),
        isFalse,
      );
    });
  });
}
