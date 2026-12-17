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
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';

import 'audio_credits_test_helper.dart';

/// A [SoundService] with a hand-written data set.
///
/// The join is the only thing this repository does, so most of these tests
/// use a fake rather than the 58 bundled clips: a fake makes "a path with no
/// credit" and "a credit with no path" expressible, which the real bundle
/// cannot be bent into. It also counts its calls, which is how the
/// one-fetch-per-read claim in `getAttributedSounds` is checked rather than
/// just asserted in a comment.
class _FakeSoundService implements SoundService {
  _FakeSoundService({
    this.pathsByAspect = const {},
    this.attributions = const {},
  });

  final Map<SoundAspect, Map<String, String>> pathsByAspect;
  final Map<String, Attribution> attributions;

  final List<SoundAspect> pathRequests = [];
  int attributionRequests = 0;

  @override
  Future<Map<String, String>> fetchSoundPaths(SoundAspect aspect) async {
    pathRequests.add(aspect);
    return pathsByAspect[aspect] ?? const {};
  }

  @override
  Future<Map<String, Attribution>> fetchAttributions() async {
    attributionRequests++;
    return attributions;
  }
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
    test('returns one sound per bundled asset path, for each aspect', () async {
      for (final aspect in SoundAspect.values) {
        final sounds = await repository.getSounds(aspect);
        final paths = bundledSoundPathsByAspect[aspect.name]!;

        expect(
          sounds.keys.toSet(),
          paths.keys.toSet(),
          reason: '${aspect.name}: every bundled clip must be reachable',
        );
        paths.forEach((key, path) {
          expect(sounds[key]!.path, path, reason: '$key: wrong asset path');
        });
      }
    });

    test('returns only the asked-for aspect, not the whole bundle', () async {
      final aspect2 = await repository.getSounds(SoundAspect.aspect2);

      expect(aspect2, isNotEmpty);
      expect(
        aspect2,
        isNot(contains('rain')),
        reason:
            'rain is an Aspect 1 clip; asking for Aspect 2 must not '
            'return it, or the aspect argument buys nothing',
      );
      expect(aspect2.keys.toSet(), bundledSoundPathsByAspect['aspect2']!.keys);
    });

    test('leaves attribution null for a CC0 clip', () async {
      final rain = (await repository.getSounds(SoundAspect.aspect1))['rain'];

      expect(rain, isNotNull);
      expect(rain!.attribution, isNull);
    });

    test('populates attribution for an Attribution-licensed clip', () async {
      final sounds = await repository.getSounds(SoundAspect.aspect4);
      final car = sounds['carfamily_car'];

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

    test('carries every attributed clip through unchanged', () async {
      final sounds = <String, Sound>{};
      for (final aspect in SoundAspect.values) {
        sounds.addAll(await repository.getSounds(aspect));
      }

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
    test('returns exactly the clips that oblige the app to credit', () async {
      final attributed = await repository.getAttributedSounds();

      expect(attributed.keys.toSet(), soundAttributions.keys.toSet());
      expect(attributed, hasLength(24));
    });

    test(
      'every returned sound has a non-null attribution and a path',
      () async {
        (await repository.getAttributedSounds()).forEach((key, sound) {
          expect(sound.attribution, isNotNull, reason: '$key: attribution');
          expect(sound.path, isNotEmpty, reason: '$key: asset path');
        });
      },
    );

    test('spans the aspects, so a credits screen needs no aspect', () async {
      final attributed = await repository.getAttributedSounds();
      final aspect4 = bundledSoundPathsByAspect['aspect4']!.keys.toSet();
      final aspect5 = bundledSoundPathsByAspect['aspect5']!.keys.toSet();

      expect(attributed.keys.toSet().intersection(aspect4), isNotEmpty);
      expect(attributed.keys.toSet().intersection(aspect5), isNotEmpty);
    });

    test('excludes the CC0 clips', () async {
      final attributed = await repository.getAttributedSounds();

      expect(attributed, isNot(contains('rain')));
      expect(
        attributed.length,
        lessThan(
          bundledSoundPathsByAspect.values.fold<int>(0, (n, m) => n + m.length),
        ),
      );
    });

    test('asks the source for the credits once, not once per aspect', () async {
      final fake = _FakeSoundService(
        pathsByAspect: const {
          SoundAspect.aspect1: {'one': 'assets/sounds/one.mp3'},
        },
      );

      await BundledSoundRepository(service: fake).getAttributedSounds();

      expect(fake.attributionRequests, 1);
      expect(fake.pathRequests, SoundAspect.values);
    });
  });

  group('service injection', () {
    test('defaults to the bundled source', () async {
      const injected = BundledSoundRepository(service: BundledSoundService());

      for (final aspect in SoundAspect.values) {
        expect(
          (await repository.getSounds(aspect)).keys,
          (await injected.getSounds(aspect)).keys,
          reason: 'the default constructor must read the real bundle',
        );
      }
    });

    test('joins only what the injected service provides', () async {
      final fake = _FakeSoundService(
        pathsByAspect: const {
          SoundAspect.aspect1: {
            'one': 'assets/sounds/one.mp3',
            'two': 'assets/sounds/two.mp3',
          },
        },
        attributions: const {'two': _credit},
      );
      final subject = BundledSoundRepository(service: fake);

      final sounds = await subject.getSounds(SoundAspect.aspect1);

      expect(sounds.keys, ['one', 'two']);
      expect(sounds['one']!.path, 'assets/sounds/one.mp3');
      expect(sounds['one']!.attribution, isNull);
      expect(sounds['two']!.attribution, same(_credit));
      expect((await subject.getAttributedSounds()).keys, ['two']);
    });

    test('an aspect the source has no sounds for comes back empty', () async {
      final subject = BundledSoundRepository(service: _FakeSoundService());

      expect(await subject.getSounds(SoundAspect.aspect6), isEmpty);
    });

    test('ignores a credit whose key has no path', () async {
      final subject = BundledSoundRepository(
        service: _FakeSoundService(attributions: const {'ghost': _credit}),
      );

      expect(
        await subject.getSounds(SoundAspect.aspect1),
        isEmpty,
        reason: 'a credit alone must not conjure a playable sound',
      );
      expect(await subject.getAttributedSounds(), isEmpty);
    });

    test('an empty source yields no sounds', () async {
      final subject = BundledSoundRepository(service: _FakeSoundService());

      for (final aspect in SoundAspect.values) {
        expect(await subject.getSounds(aspect), isEmpty);
      }
      expect(await subject.getAttributedSounds(), isEmpty);
    });
  });

  group('SoundRepository contract', () {
    test(
      'is usable through the abstract type a ViewModel depends on',
      () async {
        final SoundRepository subject = BundledSoundRepository(
          service: _FakeSoundService(
            pathsByAspect: const {
              SoundAspect.aspect1: {'one': 'assets/sounds/one.mp3'},
            },
            attributions: const {'one': _credit},
          ),
        );

        final sounds = await subject.getSounds(SoundAspect.aspect1);

        expect(sounds['one'], isA<Sound>());
        expect(sounds['one']!.attribution, same(_credit));
        expect((await subject.getAttributedSounds()).keys, ['one']);
      },
    );

    test('the bundled implementation satisfies it', () {
      expect(repository, isA<SoundRepository>());
    });
  });
}
