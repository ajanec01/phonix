import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/domain/model/sound_aspect.dart';

/// Pins the enum's shape, which the repository contract and the exhaustive
/// `switch` in `BundledSoundService` are both written against.
///
/// That the enum covers every aspect the app actually bundles is checked in
/// `bundled_sound_service_test.dart`, where the path maps are in scope.
void main() {
  group('SoundAspect', () {
    test('names each aspect by its Letters and Sounds number', () {
      expect(SoundAspect.values.map((a) => a.name), [
        'aspect1',
        'aspect2',
        'aspect3',
        'aspect4',
        'aspect5',
        'aspect6',
      ]);
    });

    test(
      'values are in framework order, so index + 1 is the aspect number',
      () {
        for (final aspect in SoundAspect.values) {
          expect(
            aspect.name,
            'aspect${aspect.index + 1}',
            reason:
                'a value declared out of order would make the enum read as '
                'a different aspect than it names',
          );
        }
      },
    );

    test('is usable as a map key, which both data sources rely on', () {
      const paths = {SoundAspect.aspect4: 'assets/sounds/aspect4'};

      expect(paths[SoundAspect.aspect4], 'assets/sounds/aspect4');
      expect(paths[SoundAspect.aspect5], isNull);
    });
  });
}
