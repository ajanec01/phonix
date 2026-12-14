@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'audio_credits_test_helper.dart';

/// The `AUDIO_CREDITS.md` heading the sourcing record lives under.
const aspect7Heading = '## Phase 1 — Aspect 7: oral blending and segmenting';

/// The subsection holding what Freesound returned for each of the twelve
/// phonemes.
const searchedHeading = '### The words and phonemes searched';

/// The subsection holding the measurement of the synthesiser route.
const synthesiserHeading = '### Could a synthesiser do it?';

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
/// A record in a markdown file is not a guard, so this file supplies the three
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
/// * **The record's headline claim agrees with its own evidence table.** The
///   decision rests on one count — how many of the twelve phonemes came back as
///   clean, isolated sounds — and on all of them being vowels. Prose and table
///   drifting apart is not hypothetical: this section first said "six of the
///   twelve" against a table listing four, having counted the CC0 library's
///   vowel clips rather than the candidate words' phonemes.
///
/// The first two assertions stay correct when Aspect 7 *is* eventually
/// sourced: they are written as agreements between the three places rather
/// than as "aspect7 does not exist", so landing it properly makes them pass
/// rather than forcing this file to be deleted. The third is deliberately not
/// like that — it is a claim about *this* search, and whoever supersedes the
/// search rewrites the claim and this guard with it.

/// The number words the record spells out, so a stated count can be compared
/// with a counted one.
const Map<String, int> numberWords = {
  'none': 0,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
  'eleven': 11,
  'twelve': 12,
};

/// The rows of the Aspect 7 phoneme table: what each of the twelve phonemes
/// returned under CC0.
///
/// A row is a four-column table line whose first cell is a slash-delimited
/// phoneme, which is what separates this table from the segment-measurement
/// table and from the header and separator lines. Pass the [searchedHeading]
/// subsection rather than the whole Aspect 7 section: the synthesiser
/// measurement below it is a phoneme table too, and telling the two apart by
/// their shape alone would be one column edit away from silently merging
/// them.
List<({String phoneme, String cc0Result})> phonemeTableRows(String section) {
  final rows = <({String phoneme, String cc0Result})>[];
  final phonemeCell = RegExp(r'^/\w+/$');
  for (final line in section.split('\n')) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('|')) continue;
    // The outer pipes produce a leading and a trailing empty cell, so a
    // four-column row splits into six parts.
    final parts = trimmed.split('|').map((c) => c.trim()).toList();
    if (parts.length != 6) continue;
    if (!phonemeCell.hasMatch(parts[1])) continue;
    rows.add((phoneme: parts[1], cc0Result: parts[3]));
  }
  return rows;
}

/// The rows of the synthesiser measurement table: what eSpeak NG rendered for
/// each of the twelve phonemes.
///
/// A five-column row whose first cell is a slash-delimited phoneme. The peak
/// cell carries either a measured level or the word `silent`, for a render
/// whose every sample is zero — the finding the route turns on.
List<({String phoneme, String peak})> synthesisedPhonemeRows(String section) {
  final rows = <({String phoneme, String peak})>[];
  final phonemeCell = RegExp(r'^/\w+/$');
  for (final line in section.split('\n')) {
    final trimmed = line.trim();
    if (!trimmed.startsWith('|')) continue;
    // The outer pipes produce a leading and a trailing empty cell, so a
    // five-column row splits into seven parts.
    final parts = trimmed.split('|').map((c) => c.trim()).toList();
    if (parts.length != 7) continue;
    if (!phonemeCell.hasMatch(parts[1])) continue;
    rows.add((phoneme: parts[1], peak: parts[4]));
  }
  return rows;
}

/// The blank-line-delimited paragraph of [section] that contains [match].
///
/// A claim and the phonemes it is about have to sit in the same paragraph for
/// "the record names them" to mean anything: scoping that assertion to the
/// whole subsection would be satisfied by the very table the claim is being
/// checked against.
String paragraphContaining(String section, Match match) {
  final before = section.lastIndexOf('\n\n', match.start);
  final after = section.indexOf('\n\n', match.end);
  return section.substring(
    before < 0 ? 0 : before,
    after < 0 ? section.length : after,
  );
}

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
  });

  group('the Aspect 7 sourcing record survives', () {
    late String credits;

    setUpAll(() {
      credits = File('AUDIO_CREDITS.md').readAsStringSync();
    });

    test('AUDIO_CREDITS.md carries the Aspect 7 section', () {
      expect(
        credits,
        contains(aspect7Heading),
        reason: 'the Aspect 7 sourcing record is the only thing that stops '
            'the next agent repeating a search that has been run to its end',
      );
    });

    test('the section names every candidate word the framework gives', () {
      // Letters and Sounds p.43 lists six three-phoneme words for "Which
      // one?". The record is only useful if it says which of them were tried,
      // so a reader can tell an exhausted search from an abandoned one.
      //
      // Scoped to the subsection that lists them, not to the whole Aspect 7
      // section: prose elsewhere in the section mentions *leaf* in passing —
      // it is the one candidate that exists as a spoken word on Freesound, and
      // Aspect 5 already bundles it — so a section-wide slice would be
      // satisfied by that mention after the word had been dropped from the
      // search record itself.
      const candidates = <String>[
        'leaf',
        'sheep',
        'soap',
        'fish',
        'sock',
        'bus',
      ];
      final section = markdownSection(
        markdownSection(credits, aspect7Heading),
        searchedHeading,
      );
      for (final word in candidates) {
        expect(
          section,
          matches(RegExp('\\b$word\\b')),
          reason: 'the Aspect 7 record does not say what happened to '
              '"$word", one of the framework\'s six candidate words',
        );
      }
    });

    test('the stated clean-phoneme count matches the table', () {
      final section = markdownSection(
        markdownSection(credits, aspect7Heading),
        searchedHeading,
      );
      final rows = phonemeTableRows(section);

      expect(
        rows,
        hasLength(12),
        reason: 'the six candidate words need twelve distinct phonemes, and '
            'the record claims every one of them was searched, so the table '
            'must have a row for each — found ${rows.length}',
      );
      expect(
        rows.map((r) => r.phoneme).toSet(),
        hasLength(12),
        reason: 'the twelve rows must be twelve *distinct* phonemes — a row '
            'duplicating another keeps the count right while losing a '
            'phoneme from the record; found '
            '${rows.map((r) => r.phoneme).toSet().length} distinct in '
            '${rows.map((r) => r.phoneme).join(', ')}',
      );

      // "clean vowel `[i]`" and the like; everything else is a `[Ca aCa]`
      // syllable, a wrong-unit result or nothing at all.
      final clean = rows.where((r) => r.cc0Result.startsWith('clean')).toList();
      final stated = RegExp(
        r'\*\*(\w+)\*\* of the twelve are available as clean',
      ).firstMatch(section);

      expect(
        stated,
        isNotNull,
        reason: 'the record must state, in as many words, how many of the '
            'twelve phonemes came back clean — that count is the whole '
            'feasibility decision',
      );
      expect(
        numberWords[stated!.group(1)!.toLowerCase()],
        clean.length,
        reason: 'the record says "${stated.group(1)} of the twelve are '
            'available as clean, isolated sounds", but the table above it '
            'marks ${clean.length} clean '
            '(${clean.map((r) => r.phoneme).join(', ')})',
      );

      for (final row in clean) {
        expect(
          row.cc0Result,
          contains('vowel'),
          reason: 'the record concludes "not one consonant is" available, so '
              'a clean non-vowel row — ${row.phoneme} — contradicts it; if a '
              'consonant has since been found, the conclusion has to be '
              'rewritten, not just the table',
        );
      }
    });

    test('the section states the outcome while nothing is bundled', () {
      if (bundledSoundPathsByAspect.containsKey('aspect7')) return;
      expect(
        markdownSection(credits, aspect7Heading),
        contains('**Nothing is bundled for Aspect 7'),
        reason: 'Aspect 7 bundles nothing, so AUDIO_CREDITS.md must say so '
            'in as many words rather than leaving it to be inferred',
      );
    });
  });

  // The synthesiser route was asked about on the pull request, and unlike the
  // Freesound searches it is a measurement this repository can take itself, so
  // the record carries numbers rather than an opinion. Those numbers cannot be
  // re-taken in CI: eSpeak NG is not installed there, and the envelope guards
  // that depend on ffmpeg already show what a guard needing an absent binary
  // does — it skips while the run reports green (see
  // `audio_envelope_test_helper.dart`). So these two hold the *record* to
  // itself, as the CC0 guards above do, and the subsection names the engine,
  // its version and the commands so that a person can re-run it.
  group('the synthesiser measurement holds together', () {
    late String credits;
    late String section;

    setUpAll(() {
      credits = File('AUDIO_CREDITS.md').readAsStringSync();
      section = markdownSection(
        markdownSection(credits, aspect7Heading),
        synthesiserHeading,
      );
    });

    test('it probed the same twelve phonemes the search did', () {
      final searched = phonemeTableRows(
        markdownSection(
          markdownSection(credits, aspect7Heading),
          searchedHeading,
        ),
      ).map((r) => r.phoneme).toSet();
      final synthesised =
          synthesisedPhonemeRows(section).map((r) => r.phoneme).toSet();

      expect(
        synthesised,
        isNotEmpty,
        reason: 'the synthesiser subsection must carry its measurement table: '
            'a conclusion about synthesis with no measurement behind it is '
            'the opinion this subsection exists to replace',
      );
      expect(
        synthesised,
        equals(searched),
        reason: 'the synthesiser probe must cover exactly the phonemes the '
            'Freesound search covered, or the two halves of the record answer '
            'different questions — searched but not probed: '
            '${searched.difference(synthesised).join(', ')}; probed but not '
            'searched: ${synthesised.difference(searched).join(', ')}',
      );
    });

    test('the stated silent count matches the table, and names them', () {
      final silent = synthesisedPhonemeRows(section)
          .where((r) => r.peak.contains('silent'))
          .toList();
      final stated = RegExp(
        r'\*\*(\w+) of the twelve renders? as digital silence',
      ).firstMatch(section);

      expect(
        stated,
        isNotNull,
        reason: 'the synthesiser route is rejected on one finding — that a '
            'phoneme a candidate word needs renders as silence — so the '
            'subsection has to state in as many words how many did',
      );
      expect(
        numberWords[stated!.group(1)!.toLowerCase()],
        silent.length,
        reason: 'the record says "${stated.group(1)} of the twelve renders as '
            'digital silence", but its table marks ${silent.length} silent '
            '(${silent.map((r) => r.phoneme).join(', ')})',
      );

      final claim = paragraphContaining(section, stated);
      for (final row in silent) {
        expect(
          claim,
          contains(row.phoneme),
          reason: 'the table marks ${row.phoneme} silent, but the paragraph '
              'making the claim does not name it, leaving a reader to work '
              'out from the table alone which phoneme sinks the route',
        );
      }
    });
  });
}
