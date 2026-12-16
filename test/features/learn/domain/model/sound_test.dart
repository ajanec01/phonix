import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/domain/model/attribution.dart';
import 'package:phonix/features/learn/domain/model/sound.dart';

/// Switching over a [Sound] with no default arm only compiles while
/// [BundledSound] is the sole variant, so this function is the test that the
/// hierarchy is still sealed and exhaustive: adding a variant breaks the
/// build here rather than silently falling through at runtime.
String pathOf(Sound sound) => switch (sound) {
  BundledSound(:final path) => path,
};

void main() {
  group('BundledSound', () {
    test('carries no attribution for a CC0 clip', () {
      const sound = BundledSound(path: 'assets/sounds/aspect1/rain.mp3');

      expect(sound.path, 'assets/sounds/aspect1/rain.mp3');
      expect(sound.attribution, isNull);
    });

    test('carries the credit for an Attribution-licensed clip', () {
      const sound = BundledSound(
        path: 'assets/sounds/aspect4/carfamily_car.mp3',
        attribution: Attribution(
          soundName: 'car.wav',
          author: 'tim.kahn',
          licence: 'Attribution',
          url: 'https://freesound.org/people/tim.kahn/sounds/109869/',
        ),
      );

      expect(sound.path, 'assets/sounds/aspect4/carfamily_car.mp3');
      expect(sound.attribution?.author, 'tim.kahn');
      expect(sound.attribution?.licence, 'Attribution');
    });

    test('is the only Sound variant, so the type replaces a bundled flag', () {
      const Sound sound = BundledSound(path: 'assets/sounds/aspect1/cow.mp3');

      expect(sound, isA<BundledSound>());
      expect(pathOf(sound), 'assets/sounds/aspect1/cow.mp3');
    });
  });
}
