@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/service/bundled_sound_service.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';
import 'package:phonix/features/learn/data/service/sound_service.dart';
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';

import '../repository/audio_credits_test_helper.dart';

/// Checks the bundled source exposes both raw data sets whole.
///
/// This service does no joining — that is `BundledSoundRepository`'s job —
/// so the only things that can go wrong here are an aspect wired to the
/// wrong map and a mangled attribution map.
///
/// `bundledSoundPathsByAspect` is the test-side list of every bundled map,
/// keyed by aspect name. Comparing [SoundAspect] against it is what catches
/// an aspect that lands with a map and a credits row but never reaches the
/// enum, which no `switch` can detect.
void main() {
  const service = BundledSoundService();

  Future<Map<String, String>> allPaths() async {
    final paths = <String, String>{};
    for (final aspect in SoundAspect.values) {
      paths.addAll(await service.fetchSoundPaths(aspect));
    }
    return paths;
  }

  test('is a SoundService, so the repository can take a fake instead', () {
    expect(service, isA<SoundService>());
    // Constructed without `const` on purpose: every production use is a
    // const expression, so without one runtime construction the constructor
    // never executes and drops out of coverage.
    // ignore: prefer_const_constructors
    expect(BundledSoundService(), isA<SoundService>());
  });

  group('fetchSoundPaths', () {
    test('serves every aspect that bundles a sound map', () {
      expect(
        SoundAspect.values.map((a) => a.name).toList(),
        bundledSoundPathsByAspect.keys.toList(),
        reason:
            'an aspect whose map exists but has no SoundAspect value is '
            'unreachable: nothing can ask the repository for it',
      );
    });

    test('returns that aspect\'s map and no other\'s', () async {
      for (final aspect in SoundAspect.values) {
        expect(
          await service.fetchSoundPaths(aspect),
          same(bundledSoundPathsByAspect[aspect.name]),
          reason: '${aspect.name}: wired to the wrong path map',
        );
      }
    });

    test('together the aspects cover every bundled path', () async {
      final paths = await allPaths();
      final expected = {
        for (final aspect in bundledSoundPathsByAspect.values) ...aspect,
      };

      expect(paths.keys.toSet(), expected.keys.toSet());
      expected.forEach((key, path) {
        expect(paths[key], path, reason: '$key: wrong asset path');
      });
    });

    test('every path points into assets/sounds', () async {
      (await allPaths()).forEach((key, path) {
        expect(path, startsWith('assets/sounds/'), reason: '$key: asset path');
      });
    });
  });

  group('fetchAttributions', () {
    test('returns the credited clips unchanged', () async {
      expect(await service.fetchAttributions(), same(soundAttributions));
    });

    test('credits only clips the service can also play', () async {
      final paths = await allPaths();

      for (final key in (await service.fetchAttributions()).keys) {
        expect(
          paths,
          contains(key),
          reason:
              '"$key" is credited but has no bundled path, so nothing '
              'would ever play it',
        );
      }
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
  });
}
