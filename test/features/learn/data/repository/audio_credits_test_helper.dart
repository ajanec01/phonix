/// Shared helpers for the `AUDIO_CREDITS.md` tests.
///
/// Each aspect's test file reasons only about its own sound map, so the
/// parsing of the credits table — and the set of licences `CLAUDE.md` accepts
/// — lives here rather than in any one aspect's test. `audio_credits_test.dart`
/// holds the cross-aspect assertions that need every bundled map at once.
library;

import 'dart:io';

import 'package:phonix/features/learn/data/repository/aspect1_sounds.dart';
import 'package:phonix/features/learn/data/repository/aspect2_sounds.dart';
import 'package:phonix/features/learn/data/repository/aspect3_sounds.dart';
import 'package:phonix/features/learn/data/repository/aspect4_sounds.dart';
import 'package:phonix/features/learn/data/repository/aspect5_sounds.dart';
import 'package:phonix/features/learn/data/repository/aspect6_sounds.dart';

/// Licence values accepted by `CLAUDE.md` → Audio licensing. Anything else —
/// including `Attribution NonCommercial` — is a hard fail.
const Set<String> acceptedLicences = {'Creative Commons 0', 'Attribution'};

/// Every bundled sound map, keyed by the aspect that owns it.
///
/// Aspect 7 adds its map here as it lands, which is what keeps the
/// cross-aspect drift guard in `audio_credits_test.dart` complete.
const Map<String, Map<String, String>> bundledSoundPathsByAspect = {
  'aspect1': aspect1SoundPaths,
  'aspect2': aspect2SoundPaths,
  'aspect3': aspect3SoundPaths,
  'aspect4': aspect4SoundPaths,
  'aspect5': aspect5SoundPaths,
  'aspect6': aspect6SoundPaths,
};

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

/// Reads and parses every credits row in `AUDIO_CREDITS.md`.
///
/// Throws if the file is missing, so a test that depends on it fails loudly
/// rather than passing against an empty row list.
List<CreditsRow> readCreditsRows() {
  final file = File('AUDIO_CREDITS.md');
  if (!file.existsSync()) {
    throw StateError('AUDIO_CREDITS.md must exist at the repository root');
  }
  return parseCreditsRows(file.readAsStringSync());
}

/// The credits rows belonging to one aspect's sound map.
///
/// Scoping by key is what lets each aspect's test file assert row counts and
/// coverage without breaking when another aspect adds rows to the same file.
List<CreditsRow> rowsForPaths(
  List<CreditsRow> rows,
  Map<String, String> soundPaths,
) =>
    rows.where((r) => soundPaths.containsKey(r.key)).toList();

/// Whether [source] contains an import whose path ends in `/[fileName]`.
///
/// The match is on the end of a quoted import path, not on the bare name
/// anywhere in the file. A bare-name search would report a doc comment that
/// merely mentions the file, and would also report
/// `bundled_sound_service.dart` as an importer of `sound_service.dart`, since
/// one name ends with the other.
///
/// Both quote styles count. `prefer_single_quotes` is commented out in
/// `analysis_options.yaml`, so `import "…/sound_service.dart";` passes
/// `flutter analyze --fatal-infos` and must not slip past the layering guards.
bool sourceImportsFile(String source, String fileName) =>
    source.contains("/$fileName'") || source.contains('/$fileName"');

/// Returns the `lib/` files under a `view/` or `viewmodel/` directory that
/// import [fileName], which the layering rules in `CLAUDE.md` forbid.
List<String> viewLayerImportersOf(String fileName) {
  final offenders = <String>[];
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final isViewOrViewModel =
        entity.path.contains('/view/') || entity.path.contains('/viewmodel/');
    if (!isViewOrViewModel) continue;
    if (sourceImportsFile(entity.readAsStringSync(), fileName)) {
      offenders.add(entity.path);
    }
  }
  return offenders;
}
