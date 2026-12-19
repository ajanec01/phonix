@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/bundled_sound_repository.dart';
import 'package:phonix/features/learn/data/repository/sound_repository.dart';
import 'package:phonix/features/learn/data/service/bundled_sound_service.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';
import 'package:phonix/features/learn/data/service/sound_data.dart';
import 'package:phonix/features/learn/data/service/sound_service.dart';
import 'package:phonix/features/learn/domain/model/attribution.dart';
import 'package:phonix/features/learn/domain/model/sound.dart';
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';

import 'audio_credits_test_helper.dart';

/// A [SoundService] with a hand-written data set.
///
/// Converting [SoundData] into [BundledSound] is the only thing this
/// repository does, so most of these tests use a fake rather than the 58
/// bundled clips: a fake makes "a clip with no credit" and "an aspect the
/// source has nothing for" expressible, which the real bundle cannot be bent
/// into. It also records which aspects were asked for, so "the repository
/// reads only the aspect it was given" is asserted rather than assumed.
class _FakeSoundService implements SoundService {
  _FakeSoundService({this.soundsByAspect = const {}});

  final Map<SoundAspect, Map<String, SoundData>> soundsByAspect;

  final List<SoundAspect> requests = [];

  @override
  Future<Map<String, SoundData>> fetchSounds(SoundAspect aspect) async {
    requests.add(aspect);
    return soundsByAspect[aspect] ?? const {};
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
          reason: '$key: the credit must survive the conversion intact',
        );
      });
    });

    test('reads only the aspect it was asked for', () async {
      final fake = _FakeSoundService();

      await BundledSoundRepository(service: fake).getSounds(
        SoundAspect.aspect3,
      );

      expect(
        fake.requests,
        [SoundAspect.aspect3],
        reason:
            'one read must cost one source fetch, or a remote source pays '
            'for every aspect on every screen',
      );
    });
  });

  // #62's credits screen has no credits-only read to call: it sweeps the
  // aspects itself and keeps the attributed clips. These tests pin that the
  // sweep reaches every CC-BY clip the app ships, because `CLAUDE.md` →
  // Audio licensing obliges the app to credit all of them.
  group('the attributed sweep a credits screen performs', () {
    Future<Map<String, Sound>> attributedSounds(SoundRepository subject) async {
      final attributed = <String, Sound>{};
      for (final aspect in SoundAspect.values) {
        for (final entry in (await subject.getSounds(aspect)).entries) {
          if (entry.value.attribution != null) {
            attributed[entry.key] = entry.value;
          }
        }
      }
      return attributed;
    }

    test('finds exactly the clips that oblige the app to credit', () async {
      final attributed = await attributedSounds(repository);

      expect(attributed.keys.toSet(), soundAttributions.keys.toSet());
      expect(attributed, hasLength(24));
    });

    test('spans more than one aspect, so no single read would do', () async {
      final attributed = (await attributedSounds(repository)).keys.toSet();
      final aspect4 = bundledSoundPathsByAspect['aspect4']!.keys.toSet();
      final aspect5 = bundledSoundPathsByAspect['aspect5']!.keys.toSet();

      expect(attributed.intersection(aspect4), isNotEmpty);
      expect(attributed.intersection(aspect5), isNotEmpty);
    });

    test('excludes the CC0 clips', () async {
      final attributed = await attributedSounds(repository);

      expect(attributed, isNot(contains('rain')));
      expect(
        attributed.length,
        lessThan(
          bundledSoundPathsByAspect.values.fold<int>(0, (n, m) => n + m.length),
        ),
      );
    });

    test('every clip it finds has a credit and a path', () async {
      (await attributedSounds(repository)).forEach((key, sound) {
        expect(sound.attribution, isNotNull, reason: '$key: attribution');
        expect(
          sound,
          isA<BundledSound>()
              .having((s) => s.path, 'path', isNotEmpty),
          reason: '$key: asset path',
        );
      });
    });

    test('finds nothing when the source credits nothing', () async {
      final subject = BundledSoundRepository(
        service: _FakeSoundService(
          soundsByAspect: const {
            SoundAspect.aspect1: {
              'one': (path: 'assets/sounds/one.mp3', attribution: null),
            },
          },
        ),
      );

      expect(await attributedSounds(subject), isEmpty);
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

    test('converts only what the injected service provides', () async {
      final fake = _FakeSoundService(
        soundsByAspect: const {
          SoundAspect.aspect1: {
            'one': (path: 'assets/sounds/one.mp3', attribution: null),
            'two': (path: 'assets/sounds/two.mp3', attribution: _credit),
          },
        },
      );
      final subject = BundledSoundRepository(service: fake);

      final sounds = await subject.getSounds(SoundAspect.aspect1);

      expect(sounds.keys, ['one', 'two']);
      expect(sounds['one']!.path, 'assets/sounds/one.mp3');
      expect(sounds['one']!.attribution, isNull);
      expect(sounds['two']!.path, 'assets/sounds/two.mp3');
      expect(sounds['two']!.attribution, same(_credit));
    });

    test('an aspect the source has no sounds for comes back empty', () async {
      final subject = BundledSoundRepository(service: _FakeSoundService());

      expect(await subject.getSounds(SoundAspect.aspect6), isEmpty);
    });

    test('an empty source yields no sounds', () async {
      final subject = BundledSoundRepository(service: _FakeSoundService());

      for (final aspect in SoundAspect.values) {
        expect(await subject.getSounds(aspect), isEmpty);
      }
    });
  });

  group('SoundRepository contract', () {
    test(
      'is usable through the abstract type a ViewModel depends on',
      () async {
        final SoundRepository subject = BundledSoundRepository(
          service: _FakeSoundService(
            soundsByAspect: const {
              SoundAspect.aspect1: {
                'one': (path: 'assets/sounds/one.mp3', attribution: _credit),
              },
            },
          ),
        );

        final sounds = await subject.getSounds(SoundAspect.aspect1);

        expect(sounds['one'], isA<Sound>());
        expect(sounds['one']!.attribution, same(_credit));
      },
    );

    test('the bundled implementation satisfies it', () {
      expect(repository, isA<SoundRepository>());
    });
  });
}
