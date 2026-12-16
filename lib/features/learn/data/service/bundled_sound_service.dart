import '../../domain/model/attribution.dart';
import '../repository/aspect1_sounds.dart';
import '../repository/aspect2_sounds.dart';
import '../repository/aspect3_sounds.dart';
import '../repository/aspect4_sounds.dart';
import '../repository/aspect5_sounds.dart';
import '../repository/aspect6_sounds.dart';
import 'sound_attributions.dart';
import 'sound_service.dart';

/// Reads the sound data that ships inside the app bundle.
///
/// Both sources are compile-time constants — the per-aspect path maps and
/// `soundAttributions` — so the reads are synchronous and cannot fail. A
/// remote source would be a separate [SoundService] with its own async
/// implementation; this one deliberately has no I/O to go wrong.
///
/// The per-aspect maps still live under `data/repository/`, where earlier
/// aspects put them; moving them into `data/service/` is tracked separately
/// and would not change this class's contract.
class BundledSoundService implements SoundService {
  const BundledSoundService();

  /// Every path map the app bundles, in aspect order.
  ///
  /// An aspect that lands without being added here would have its clips
  /// missing from [fetchSoundPaths]; `bundled_sound_service_test.dart`
  /// asserts this list stays complete against the test helper's own
  /// per-aspect map.
  static const List<Map<String, String>> _pathMaps = [
    aspect1SoundPaths,
    aspect2SoundPaths,
    aspect3SoundPaths,
    aspect4SoundPaths,
    aspect5SoundPaths,
    aspect6SoundPaths,
  ];

  @override
  Map<String, String> fetchSoundPaths() => {
    for (final paths in _pathMaps) ...paths,
  };

  @override
  Map<String, Attribution> fetchAttributions() => soundAttributions;
}
