import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/domain/model/attribution.dart';

void main() {
  group('Attribution', () {
    test('carries the four fields a CC-BY credit must show', () {
      const attribution = Attribution(
        soundName: 'car.wav',
        author: 'tim.kahn',
        licence: 'Attribution',
        url: 'https://freesound.org/people/tim.kahn/sounds/109869/',
      );

      expect(attribution.soundName, 'car.wav');
      expect(attribution.author, 'tim.kahn');
      expect(attribution.licence, 'Attribution');
      expect(
        attribution.url,
        'https://freesound.org/people/tim.kahn/sounds/109869/',
      );
    });
  });
}
