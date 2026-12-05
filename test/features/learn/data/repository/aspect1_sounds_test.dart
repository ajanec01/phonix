import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phonix/features/learn/data/repository/aspect1_sounds.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('aspect1EnvironmentalSoundPaths', () {
    test('contains the five expected keys', () {
      expect(
        aspect1EnvironmentalSoundPaths.keys,
        containsAll(<String>['rain', 'traffic', 'birds', 'bell', 'dog']),
      );
      expect(aspect1EnvironmentalSoundPaths.length, 5);
    });

    test('every path loads from the asset bundle', () async {
      for (final entry in aspect1EnvironmentalSoundPaths.entries) {
        final bytes = await rootBundle.load(entry.value);
        expect(
          bytes.lengthInBytes,
          greaterThan(0),
          reason: 'Asset for "${entry.key}" (${entry.value}) is empty',
        );
      }
    });
  });

  group('aspect1OnlineSoundUrls', () {
    // Structural check only. URL reachability is verified manually by the
    // implementer when sourcing each clip from Pixabay; CI does not open a
    // network connection.
    test('contains at least 11 entries with non-empty string keys and values',
        () {
      expect(aspect1OnlineSoundUrls.length, greaterThanOrEqualTo(11));
      for (final entry in aspect1OnlineSoundUrls.entries) {
        expect(entry.key, isA<String>());
        expect(entry.key, isNotEmpty);
        expect(entry.value, isA<String>());
        expect(entry.value, isNotEmpty);
      }
    });
  });
}
