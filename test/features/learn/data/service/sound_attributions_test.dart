@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';

import '../repository/audio_credits_test_helper.dart';

/// Shape assertions over the hardcoded attribution data.
///
/// That the map agrees with `AUDIO_CREDITS.md` is checked in
/// `audio_credits_test.dart`, which can read the file; this file checks the
/// data is usable on its own — a credit with an empty author or a link that
/// does not point at the sound it credits discharges nothing.
void main() {
  group('soundAttributions', () {
    test('credits the 24 Attribution-licensed clips', () {
      expect(soundAttributions, hasLength(24));
    });

    test('covers only Aspect 4 and Aspect 5 keys', () {
      const aspect4Infix = 'family_';
      const aspect5Infix = 'group_';
      for (final key in soundAttributions.keys) {
        expect(
          key.contains(aspect4Infix) || key.contains(aspect5Infix),
          isTrue,
          reason:
              '"$key" is neither an Aspect 4 rhyme word nor an Aspect 5 '
              'alliteration word, and only those two aspects are CC-BY',
        );
      }
    });

    test('every entry declares the Attribution licence', () {
      soundAttributions.forEach((key, attribution) {
        expect(
          attribution.licence,
          'Attribution',
          reason: '$key: only CC-BY clips belong in this map',
        );
      });
    });

    test('every entry names a sound and an author', () {
      soundAttributions.forEach((key, attribution) {
        expect(attribution.soundName, isNotEmpty, reason: '$key: sound name');
        expect(attribution.author, isNotEmpty, reason: '$key: author');
      });
    });

    test('every entry links to a Freesound page for its author', () {
      soundAttributions.forEach((key, attribution) {
        expect(
          attribution.url,
          startsWith('https://freesound.org/people/${attribution.author}/'),
          reason: '$key: the credit link must reach the credited author',
        );
      });
    });
  });

  group('layering', () {
    test('no View or ViewModel imports sound_attributions.dart', () {
      expect(
        viewLayerImportersOf('sound_attributions.dart'),
        isEmpty,
        reason: 'sound_attributions.dart may only be used from data/, never '
            'from a View or a ViewModel',
      );
    });
  });
}
