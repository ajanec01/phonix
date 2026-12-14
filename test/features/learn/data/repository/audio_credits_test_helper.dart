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
/// The key is the `assets/sounds/<aspect>/` directory the map's clips live in,
/// which is what lets `audio_credits_test.dart` check the bundle against this
/// map in both directions: no credited sound that nothing bundles, and no
/// bundled file that no aspect claims.
///
/// **Aspect 7 is absent on purpose, not pending.** Oral blending needs isolated
/// phonemes, and Freesound has none under an accepted licence — the search and
/// the reasons are in `AUDIO_CREDITS.md` → *Phase 1 — Aspect 7*, and
/// `aspect7_sourcing_test.dart` holds that record to the bundle. Anything that
/// does eventually ship for it adds `'aspect7'` here.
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

/// Returns the `lib/` files under a `view/` or `viewmodel/` directory that
/// import [fileName], which the layering rules in `CLAUDE.md` forbid.
List<String> viewLayerImportersOf(String fileName) {
  final offenders = <String>[];
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final isViewOrViewModel =
        entity.path.contains('/view/') || entity.path.contains('/viewmodel/');
    if (!isViewOrViewModel) continue;
    if (entity.readAsStringSync().contains(fileName)) {
      offenders.add(entity.path);
    }
  }
  return offenders;
}

/// File extensions that count as bundled audio under `assets/sounds/`.
const Set<String> audioExtensions = {'.mp3', '.wav', '.ogg', '.m4a', '.flac'};

/// Every audio file actually present under `assets/sounds/`, as the asset
/// paths a sound map would hold.
///
/// [bundledSoundPathsByAspect] says what the code claims is bundled; this says
/// what is on disk. Checking one against the other is what catches audio that
/// ships in the app bundle — and so carries a licence obligation — while no
/// map references it and no credits row names it. Neither the per-aspect tests
/// nor `rowsForPaths` can see that case, because both start from the maps.
List<String> bundledAudioFiles() {
  final root = Directory('assets/sounds');
  if (!root.existsSync()) return const <String>[];
  final paths = <String>[];
  for (final entity in root.listSync(recursive: true)) {
    if (entity is! File) continue;
    final path = entity.path.replaceAll(r'\', '/');
    final dot = path.lastIndexOf('.');
    if (dot < 0 || !audioExtensions.contains(path.substring(dot))) continue;
    paths.add(path);
  }
  paths.sort();
  return paths;
}

/// The `assets/sounds/<name>/` directories declared in `pubspec.yaml`.
///
/// An aspect's clips only reach the app bundle if its directory is declared
/// here, so this is the third place Aspect 7 would have to appear and the
/// third place its absence has to be consistent.
List<String> declaredSoundAssetDirs() {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    throw StateError('pubspec.yaml must exist at the repository root');
  }
  final entry = RegExp(r'^\s*-\s*(assets/sounds/([A-Za-z0-9_]+)/)\s*$');
  final dirs = <String>[];
  for (final line in pubspec.readAsStringSync().split('\n')) {
    final match = entry.firstMatch(line);
    if (match != null) dirs.add(match.group(2)!);
  }
  dirs.sort();
  return dirs;
}

/// The body of the section introduced by [heading], or `''` if the document
/// has no such heading.
///
/// The slice stops at the next heading of the same level or higher, taken from
/// [heading]'s own `#` count: a `## ` section keeps its `### ` subsections and
/// ends at the next `## `, while a `### ` subsection ends at the next `### `
/// as well. Bounding it is what makes a "this section says X" assertion mean
/// the section rather than the rest of the file: `AUDIO_CREDITS.md` ends with
/// a CC-BY attribution table that names several of the same words an earlier
/// section discusses, so an unbounded "everything after the heading" slice is
/// satisfied by a match far below it. Subsection scoping matters for the same
/// reason one level down — Aspect 7's record holds two phoneme tables, one per
/// subsection, and a guard over either one has to be able to find its own.
String markdownSection(String markdown, String heading) {
  final start = markdown.indexOf(heading);
  if (start < 0) return '';
  final level = RegExp(r'^#+').firstMatch(heading)?.group(0)?.length ?? 1;
  final body = markdown.substring(start + heading.length);
  final nextHeading =
      RegExp('^#{1,$level} ', multiLine: true).firstMatch(body);
  return nextHeading == null ? body : body.substring(0, nextHeading.start);
}
