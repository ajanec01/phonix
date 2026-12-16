@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/service/bundled_sound_service.dart';
import 'package:phonix/features/learn/data/service/sound_attributions.dart';
import 'package:phonix/features/learn/data/service/sound_service.dart';

import '../repository/audio_credits_test_helper.dart';

/// Checks the bundled source exposes both raw data sets whole.
///
/// This service does no joining — that is `BundledSoundRepository`'s job —
/// so the only things that can go wrong here are an aspect map left out of
/// `_pathMaps` and a mangled attribution map.
void main() {
  const service = BundledSoundService();

  test('is a SoundService, so the repository can take a fake instead', () {
    expect(service, isA<SoundService>());
    // Constructed without `const` on purpose: every production use is a
    // const expression, so without one runtime construction the constructor
    // never executes and drops out of coverage.
    // ignore: prefer_const_constructors
    expect(BundledSoundService(), isA<SoundService>());
  });

  group('fetchSoundPaths', () {
    test('returns every bundled path, across every aspect', () {
      final paths = service.fetchSoundPaths();
      final expected = {
        for (final aspect in bundledSoundPathsByAspect.values) ...aspect,
      };

      expect(
        paths.keys.toSet(),
        expected.keys.toSet(),
        reason:
            'an aspect map added to the test helper but not to the service '
            'would leave its clips unreachable',
      );
      expected.forEach((key, path) {
        expect(paths[key], path, reason: '$key: wrong asset path');
      });
    });

    test('every path points into assets/sounds', () {
      service.fetchSoundPaths().forEach((key, path) {
        expect(path, startsWith('assets/sounds/'), reason: '$key: asset path');
      });
    });
  });

  group('fetchAttributions', () {
    test('returns the credited clips unchanged', () {
      expect(service.fetchAttributions(), same(soundAttributions));
    });

    test('credits only clips the service can also play', () {
      final paths = service.fetchSoundPaths();

      for (final key in service.fetchAttributions().keys) {
        expect(
          paths,
          contains(key),
          reason: '"$key" is credited but has no bundled path, so nothing '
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
        reason: 'a View or ViewModel must reach sounds through '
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
