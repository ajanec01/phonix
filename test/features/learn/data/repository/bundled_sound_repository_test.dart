@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/bundled_sound_repository.dart';
import 'package:phonix/features/learn/data/repository/sound_repository.dart';
import 'package:phonix/features/learn/data/service/bundled_sound_service.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';
import 'package:phonix/features/learn/data/service/sound_service.dart';
import 'package:phonix/features/learn/domain/model/attribution.dart';
import 'package:phonix/features/learn/domain/model/sound.dart';

import 'audio_credits_test_helper.dart';

/// A [SoundService] with a hand-written two-clip data set.
///
/// The join is the only thing this repository does, so most of these tests
/// use a fake rather than the 58 bundled clips: a fake makes "a path with no
/// credit" and "a credit with no path" expressible, which the real bundle
/// cannot be bent into.
class _FakeSoundService implements SoundService {
  const _FakeSoundService({
    this.paths = const {},
    this.attributions = const {},
  });

  final Map<String, String> paths;
  final Map<String, Attribution> attributions;

  @override
  Map<String, String> fetchSoundPaths() => paths;

  @override
  Map<String, Attribution> fetchAttributions() => attributions;
}

const _credit = Attribution(
  soundName: 'fake.wav',
  author: 'someone',
  licence: 'Attribution',
  url: 'https://freesound.org/people/someone/sounds/1/',
);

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

  group('service injection', () {
    test('defaults to the bundled source', () {
      const injected = BundledSoundRepository(service: BundledSoundService());

      expect(
        repository.getSounds().keys,
        injected.getSounds().keys,
        reason: 'the default constructor must read the real bundle',
      );
    });

    test('joins only what the injected service provides', () {
      const fake = _FakeSoundService(
        paths: {'one': 'assets/sounds/one.mp3', 'two': 'assets/sounds/two.mp3'},
        attributions: {'two': _credit},
      );
      const subject = BundledSoundRepository(service: fake);

      final sounds = subject.getSounds();

      expect(sounds.keys, ['one', 'two']);
      expect(sounds['one']!.path, 'assets/sounds/one.mp3');
      expect(sounds['one']!.attribution, isNull);
      expect(sounds['two']!.attribution, same(_credit));
      expect(subject.getAttributedSounds().keys, ['two']);
    });

    test('ignores a credit whose key has no path', () {
      const subject = BundledSoundRepository(
        service: _FakeSoundService(attributions: {'ghost': _credit}),
      );

      expect(
        subject.getSounds(),
        isEmpty,
        reason: 'a credit alone must not conjure a playable sound',
      );
      expect(subject.getAttributedSounds(), isEmpty);
    });

    test('an empty source yields no sounds', () {
      const subject = BundledSoundRepository(service: _FakeSoundService());

      expect(subject.getSounds(), isEmpty);
      expect(subject.getAttributedSounds(), isEmpty);
    });
  });

  group('SoundRepository contract', () {
    test('is usable through the abstract type a ViewModel depends on', () {
      const SoundRepository subject = BundledSoundRepository(
        service: _FakeSoundService(
          paths: {'one': 'assets/sounds/one.mp3'},
          attributions: {'one': _credit},
        ),
      );

      final sounds = subject.getSounds();

      expect(sounds['one'], isA<Sound>());
      expect(sounds['one']!.attribution, same(_credit));
      expect(subject.getAttributedSounds().keys, ['one']);
    });

    test('the bundled implementation satisfies it', () {
      expect(repository, isA<SoundRepository>());
    });
  });
}
