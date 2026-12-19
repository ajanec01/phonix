import '../../domain/model/sound_aspect.dart';
import '../repository/aspect1_sounds.dart';
import '../repository/aspect2_sounds.dart';
import '../repository/aspect3_sounds.dart';
import '../repository/aspect4_sounds.dart';
import '../repository/aspect5_sounds.dart';
import '../repository/aspect6_sounds.dart';
import 'sound_attributions.dart';
import 'sound_data.dart';
import 'sound_service.dart';

/// Reads the sound data that ships inside the app bundle.
///
/// Both sources are compile-time constants — the per-aspect path maps and
/// `soundAttributions` — so there is no I/O to go wrong and the future
/// completes immediately. The async signature comes from [SoundService],
/// which has to be able to hold a remote implementation; see that class.
///
/// The per-aspect maps still live under `data/repository/`, where earlier
/// aspects put them; moving them into `data/service/` is tracked separately
/// and would not change this class's contract.
class BundledSoundService implements SoundService {
  const BundledSoundService();

  /// Every bundled clip in [aspect], each paired with its credit where the
  /// licence asks for one.
  ///
  /// Pairing here rather than leaving the caller two maps to join is the
  /// point of [SoundData]: a CC0 clip and a clip whose credit went missing
  /// would look identical to a caller holding the halves apart.
  @override
  Future<Map<String, SoundData>> fetchSounds(SoundAspect aspect) async => {
    for (final entry in _pathsFor(aspect).entries)
      entry.key: (
        path: entry.value,
        attribution: soundAttributions[entry.key],
      ),
  };

  /// The bundled path map for [aspect].
  ///
  /// The `switch` has no default arm, so a [SoundAspect] added for a new
  /// aspect fails to compile here until it is given a source — which is
  /// better than the aspect's clips coming back as an empty map that looks
  /// like a sound set with nothing in it.
  Map<String, String> _pathsFor(SoundAspect aspect) => switch (aspect) {
    SoundAspect.aspect1 => aspect1SoundPaths,
    SoundAspect.aspect2 => aspect2SoundPaths,
    SoundAspect.aspect3 => aspect3SoundPaths,
    SoundAspect.aspect4 => aspect4SoundPaths,
    SoundAspect.aspect5 => aspect5SoundPaths,
    SoundAspect.aspect6 => aspect6SoundPaths,
  };
}
