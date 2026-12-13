@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'audio_credits_test_helper.dart';

/// Holds the Aspect 7 sourcing decision to the repository.
///
/// Aspects 1–6 each ship a sound map, and their test files assert things about
/// bundled bytes. Aspect 7 ships nothing: Oral Blending needs isolated
/// phonemes, and Freesound has none under a licence `CLAUDE.md` accepts — the
/// only English phoneme set on the site is `Attribution NonCommercial`, and the
/// only CC0 phoneme library records every consonant as the consonant plus the
/// vowel `[a]`, which is the "suh" form Letters and Sounds p.45 forbids.
/// `AUDIO_CREDITS.md` → *Phase 1 — Aspect 7* is the record of that search.
///
/// A record in a markdown file is not a guard, so this file supplies the two
/// that matter:
///
/// * **Aspect 7 is absent in all three places or present in all three.** A map,
///   an `assets/sounds/aspect7/` directory and a `pubspec.yaml` entry are what
///   a shipped aspect needs; any one of them alone is a half-landing. The
///   licensing failure mode is specifically audio reaching the app bundle with
///   no map and no credits row behind it, which is exactly what a directory
///   added without a map would be.
/// * **The record cannot be deleted quietly.** If the section goes, so does the
///   reason the next agent does not repeat a search that has already been run
///   to its end.
///
/// These assertions stay correct when Aspect 7 *is* eventually sourced: both
/// are written as agreements between the three places rather than as "aspect7
/// does not exist", so landing it properly makes them pass rather than forcing
/// this file to be deleted.
void main() {
  group('Aspect 7 is not half-landed', () {
    test('a map, an asset directory and a pubspec entry agree', () {
      final hasMap = bundledSoundPathsByAspect.containsKey('aspect7');
      final hasDir = Directory('assets/sounds/aspect7').existsSync();
      final hasPubspecEntry = declaredSoundAssetDirs().contains('aspect7');

      expect(
        <bool>{hasMap, hasDir, hasPubspecEntry},
        hasLength(1),
        reason: 'Aspect 7 is half-landed: sound map $hasMap, '
            'assets/sounds/aspect7/ $hasDir, pubspec entry $hasPubspecEntry. '
            'Either all three or none — a directory without a map ships '
            'uncredited audio, and a map without a directory throws at '
            'runtime.',
      );
    });

    test('no credits row names an Aspect 7 asset', () {
      // The cross-aspect test already forbids a row for an unbundled sound,
      // but it matches on key. This catches a row whose *path* points into
      // aspect7 while the key looks like something else.
      for (final row in readCreditsRows()) {
        expect(
          row.url,
          isNot(contains('aspect7')),
          reason: '"${row.key}" credits an Aspect 7 asset, but Aspect 7 '
              'bundles nothing',
        );
      }
    });
  });

  group('the Aspect 7 sourcing record survives', () {
    late String credits;

    setUpAll(() {
      credits = File('AUDIO_CREDITS.md').readAsStringSync();
    });

    test('AUDIO_CREDITS.md carries the Aspect 7 section', () {
      expect(
        credits,
        contains('## Phase 1 — Aspect 7: oral blending and segmenting'),
        reason: 'the Aspect 7 sourcing record is the only thing that stops '
            'the next agent repeating a search that has been run to its end',
      );
    });

    test('the section names every candidate word the framework gives', () {
      // Letters and Sounds p.43 lists six three-phoneme words for "Which
      // one?". The record is only useful if it says which of them were tried,
      // so a reader can tell an exhausted search from an abandoned one.
      const candidates = <String>[
        'leaf',
        'sheep',
        'soap',
        'fish',
        'sock',
        'bus',
      ];
      final section = credits
          .split('## Phase 1 — Aspect 7: oral blending and segmenting')
          .last;
      for (final word in candidates) {
        expect(
          section,
          contains(word),
          reason: 'the Aspect 7 record does not say what happened to '
              '"$word", one of the framework\'s six candidate words',
        );
      }
    });

    test('the section states the outcome while nothing is bundled', () {
      if (bundledSoundPathsByAspect.containsKey('aspect7')) return;
      expect(
        credits,
        contains('**Nothing is bundled for Aspect 7'),
        reason: 'Aspect 7 bundles nothing, so AUDIO_CREDITS.md must say so '
            'in as many words rather than leaving it to be inferred',
      );
    });
  });
}
