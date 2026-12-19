@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/service/bundled_sound_service.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';
import 'package:phonix/features/learn/data/service/sound_data.dart';
import 'package:phonix/features/learn/data/service/sound_service.dart';
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';

import '../repository/audio_credits_test_helper.dart';

/// Checks the bundled source answers each aspect with its own clips, each
/// already paired with its credit.
///
/// The only things that can go wrong here are an aspect wired to the wrong
/// path map, a credit attached to the wrong key, and an aspect whose map
/// exists but never reaches [SoundAspect].
///
/// `bundledSoundPathsByAspect` is the test-side list of every bundled map,
/// keyed by aspect name. Comparing [SoundAspect] against it is what catches
/// that last case, which no `switch` can detect.
void main() {
  const service = BundledSoundService();

  Future<Map<String, SoundData>> allSounds() async {
    final sounds = <String, SoundData>{};
    for (final aspect in SoundAspect.values) {
      sounds.addAll(await service.fetchSounds(aspect));
    }
    return sounds;
  }

  test('is a SoundService, so the repository can take a fake instead', () {
    expect(service, isA<SoundService>());
    // Constructed without `const` on purpose: every production use is a
    // const expression, so without one runtime construction the constructor
    // never executes and drops out of coverage.
    // ignore: prefer_const_constructors
    expect(BundledSoundService(), isA<SoundService>());
  });

  group('fetchSounds', () {
    test('serves every aspect that bundles a sound map', () {
      expect(
        SoundAspect.values.map((a) => a.name).toList(),
        bundledSoundPathsByAspect.keys.toList(),
        reason:
            'an aspect whose map exists but has no SoundAspect value is '
            'unreachable: nothing can ask the repository for it',
      );
    });

    test('returns that aspect\'s keys and no other\'s', () async {
      for (final aspect in SoundAspect.values) {
        final paths = bundledSoundPathsByAspect[aspect.name]!;
        final sounds = await service.fetchSounds(aspect);

        expect(
          sounds.keys.toSet(),
          paths.keys.toSet(),
          reason: '${aspect.name}: wired to the wrong path map',
        );
        paths.forEach((key, path) {
          expect(sounds[key]!.path, path, reason: '$key: wrong asset path');
        });
      }
    });

    test('together the aspects cover every bundled path', () async {
      final sounds = await allSounds();
      final expected = {
        for (final aspect in bundledSoundPathsByAspect.values) ...aspect,
      };

      expect(sounds.keys.toSet(), expected.keys.toSet());
      expected.forEach((key, path) {
        expect(sounds[key]!.path, path, reason: '$key: wrong asset path');
      });
    });

    test('every path points into assets/sounds', () async {
      (await allSounds()).forEach((key, sound) {
        expect(
          sound.path,
          startsWith('assets/sounds/'),
          reason: '$key: asset path',
        );
      });
    });

    test('attaches each credit to the clip it credits', () async {
      final sounds = await allSounds();

      soundAttributions.forEach((key, attribution) {
        expect(
          sounds[key]?.attribution,
          same(attribution),
          reason:
              '"$key" is credited but the source did not hand its credit '
              'back with the clip, so nothing could display it',
        );
      });
    });

    test('leaves attribution null for a clip with no credit', () async {
      final aspect1 = await service.fetchSounds(SoundAspect.aspect1);

      expect(aspect1['rain'], isNotNull);
      expect(
        aspect1['rain']!.attribution,
        isNull,
        reason: 'rain is CC0, and a CC0 clip must carry no credit',
      );
    });

    test('credits only clips the service can also play', () async {
      final sounds = await allSounds();

      for (final key in soundAttributions.keys) {
        expect(
          sounds,
          contains(key),
          reason:
              '"$key" is credited but has no bundled path, so nothing '
              'would ever play it',
        );
      }
    });

    test('attributes no clip outside the credited set', () async {
      (await allSounds()).forEach((key, sound) {
        if (sound.attribution != null) {
          expect(
            soundAttributions,
            contains(key),
            reason: '$key: a credit appeared from outside the credits map',
          );
        }
      });
    });
  });

  group('layering', () {
    test('no View or ViewModel imports bundled_sound_service.dart', () {
      expect(
        viewLayerImportersOf('bundled_sound_service.dart'),
        isEmpty,
        reason:
            'a View or ViewModel must reach sounds through '
            'SoundRepository, never through the service directly; '
            'BundledSoundRepository defaults to this service so no screen '
            'needs to name it',
      );
    });

    test('no View or ViewModel imports sound_service.dart', () {
      expect(
        viewLayerImportersOf('sound_service.dart'),
        isEmpty,
        reason: 'the service contract belongs to data/, not to the view layer',
      );
    });

    test('no View or ViewModel imports sound_data.dart', () {
      expect(
        viewLayerImportersOf('sound_data.dart'),
        isEmpty,
        reason:
            'SoundData is the service layer\'s raw shape; a View or '
            'ViewModel sees Sound, which the repository builds from it',
      );
    });
  });
}
