@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/bundled_sound_repository.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';

import 'audio_credits_test_helper.dart';

void main() {
  const repository = BundledSoundRepository();

  group('getSounds', () {
    test('returns one sound per bundled asset path, across every aspect', () {
      final sounds = repository.getSounds();
      final allPaths = {
        for (final paths in bundledSoundPathsByAspect.values) ...paths,
      };

      expect(
        sounds.keys.toSet(),
        allPaths.keys.toSet(),
        reason:
            'an aspect map added to the test helper but not to the '
            'repository would leave its clips unreachable',
      );
      allPaths.forEach((key, path) {
        expect(sounds[key]!.path, path, reason: '$key: wrong asset path');
      });
    });

    test('leaves attribution null for a CC0 clip', () {
      final rain = repository.getSounds()['rain'];

      expect(rain, isNotNull);
      expect(rain!.attribution, isNull);
    });

    test('populates attribution for an Attribution-licensed clip', () {
      final car = repository.getSounds()['carfamily_car'];

      expect(car, isNotNull);
      expect(car!.attribution, isNotNull);
      expect(car.attribution!.soundName, 'car.wav');
      expect(car.attribution!.author, 'tim.kahn');
      expect(car.attribution!.licence, 'Attribution');
      expect(
        car.attribution!.url,
        'https://freesound.org/people/tim.kahn/sounds/109869/',
      );
    });

    test('carries every attributed clip through unchanged', () {
      final sounds = repository.getSounds();

      soundAttributions.forEach((key, attribution) {
        expect(
          sounds[key]?.attribution,
          same(attribution),
          reason: '$key: the credit must survive the join intact',
        );
      });
    });
  });

  group('getAttributedSounds', () {
    test('returns exactly the clips that oblige the app to credit', () {
      final attributed = repository.getAttributedSounds();

      expect(attributed.keys.toSet(), soundAttributions.keys.toSet());
      expect(attributed, hasLength(24));
    });

    test('every returned sound has a non-null attribution and a path', () {
      repository.getAttributedSounds().forEach((key, sound) {
        expect(sound.attribution, isNotNull, reason: '$key: attribution');
        expect(sound.path, isNotEmpty, reason: '$key: asset path');
      });
    });

    test('excludes the CC0 clips', () {
      final attributed = repository.getAttributedSounds();
      final all = repository.getSounds();

      expect(attributed.length, lessThan(all.length));
      expect(attributed, isNot(contains('rain')));
    });
  });
}
