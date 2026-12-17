import '../../domain/model/attribution.dart';
import '../../domain/model/sound_aspect.dart';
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
/// `soundAttributions` — so there is no I/O to go wrong and both futures
/// complete immediately. The async signatures come from [SoundService],
/// which has to be able to hold a remote implementation; see that class.
///
/// The per-aspect maps still live under `data/repository/`, where earlier
/// aspects put them; moving them into `data/service/` is tracked separately
/// and would not change this class's contract.
class BundledSoundService implements SoundService {
  const BundledSoundService();

  /// The bundled path map for [aspect].
  ///
  /// The `switch` has no default arm, so a [SoundAspect] added for a new
  /// aspect fails to compile here until it is given a source — which is
  /// better than the aspect's clips coming back as an empty map that looks
  /// like a sound set with nothing in it.
  @override
  Future<Map<String, String>> fetchSoundPaths(SoundAspect aspect) async =>
      switch (aspect) {
        SoundAspect.aspect1 => aspect1SoundPaths,
        SoundAspect.aspect2 => aspect2SoundPaths,
        SoundAspect.aspect3 => aspect3SoundPaths,
        SoundAspect.aspect4 => aspect4SoundPaths,
        SoundAspect.aspect5 => aspect5SoundPaths,
        SoundAspect.aspect6 => aspect6SoundPaths,
      };

  @override
  Future<Map<String, Attribution>> fetchAttributions() async =>
      soundAttributions;
}
