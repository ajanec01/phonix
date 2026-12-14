@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';

import 'audio_credits_test_helper.dart';

/// Cross-aspect assertions over `AUDIO_CREDITS.md`.
///
/// Each aspect's own test file checks that its sounds are credited; this file
/// checks the other two directions over *every* bundled map at once, so a row
/// can never be left behind for a sound that is no longer bundled, and no
/// audio file can sit in the bundle with no map and no row behind it.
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

    test('no audio file is bundled that no aspect claims', () {
      // The assertions above start from the maps, so they are blind to a clip
      // that is in `assets/sounds/` and in `pubspec.yaml` but in no map: it
      // ships in the app bundle, and therefore carries whatever licence
      // obligation it came with, while nothing credits it. That is the one
      // drift this file exists to stop which cannot be seen from the Dart
      // side alone, so it is checked against the files on disk.
      final claimed = allSoundPaths.values.toSet();
      for (final path in bundledAudioFiles()) {
        expect(
          claimed,
          contains(path),
          reason: '$path is bundled but no aspect map references it, so it '
              'ships uncredited; add it to its aspect map and to '
              'AUDIO_CREDITS.md, or delete the file',
        );
      }
    });

    test('every aspect that bundles clips declares its asset directory', () {
      // A map whose directory is missing from pubspec.yaml fails only at
      // runtime, when rootBundle.load() throws for a path that looks right.
      final declared = declaredSoundAssetDirs();
      for (final aspect in bundledSoundPathsByAspect.keys) {
        expect(
          declared,
          contains(aspect),
          reason: '$aspect has a sound map but pubspec.yaml declares no '
              'assets/sounds/$aspect/ entry, so its clips are not bundled',
        );
      }
      for (final dir in declared) {
        expect(
          bundledSoundPathsByAspect,
          contains(dir),
          reason: 'pubspec.yaml bundles assets/sounds/$dir/ but no sound map '
              'claims it, so anything in it ships unreferenced',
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

  group('markdownSection', () {
    const markdown = '''
# Credits

## Aspect 6

### A subsection

Aspect 6 prose.

## Aspect 7

Aspect 7 prose.

### A subsection of Aspect 7

More Aspect 7 prose.

### Another subsection

Prose of the second subsection.

## Later section

Aspect 7 is mentioned again here.
''';

    test('stops at the next top-level heading', () {
      final section = markdownSection(markdown, '## Aspect 7');
      expect(section, contains('Aspect 7 prose.'));
      expect(section, contains('### A subsection of Aspect 7'));
      expect(section, isNot(contains('mentioned again')));
      expect(section, isNot(contains('Aspect 6 prose.')));
    });

    test('runs to the end of the document for a final section', () {
      expect(
        markdownSection(markdown, '## Later section'),
        contains('mentioned again'),
      );
    });

    test('returns the empty string for a heading the document lacks', () {
      expect(markdownSection(markdown, '## Aspect 8'), isEmpty);
    });

    test('stops a subsection at the next subsection', () {
      final subsection =
          markdownSection(markdown, '### A subsection of Aspect 7');
      expect(subsection, contains('More Aspect 7 prose.'));
      expect(subsection, isNot(contains('### Another subsection')));
      expect(subsection, isNot(contains('second subsection')));
      expect(subsection, isNot(contains('mentioned again')));
    });

    test('stops a subsection at the next top-level heading', () {
      final subsection = markdownSection(markdown, '### Another subsection');
      expect(subsection, contains('second subsection'));
      expect(subsection, isNot(contains('mentioned again')));
    });
  });

  group('viewLayerImportersOf', () {
    test('finds nothing for a file no view layer references', () {
      expect(viewLayerImportersOf('definitely_not_a_real_file.dart'), isEmpty);
    });
  });
}
