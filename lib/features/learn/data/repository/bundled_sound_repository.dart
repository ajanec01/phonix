import '../../domain/model/sound.dart';
import '../../domain/model/sound_aspect.dart';
import '../service/bundled_sound_service.dart';
import '../service/sound_service.dart';
import 'sound_repository.dart';

/// Turns the bundled sound data into domain models.
///
/// [SoundService] answers in [SoundData] records — raw path plus raw credit —
/// which is the shape a source holds, not the shape the app reasons about.
/// This repository converts them into [BundledSound]s and is the only place
/// outside `data/` that should know the service exists.
///
/// Every read here resolves immediately because the bundled source is made of
/// compile-time constants. The [SoundRepository] contract is still async, so
/// that a remote source — or a mixed one that streams a single aspect — can
/// replace or sit beside this class without any consumer changing.
class BundledSoundRepository implements SoundRepository {
  /// [service] defaults to the bundled source so a screen can build the
  /// repository without reaching into `data/service/` itself, which
  /// `CLAUDE.md` → Dependency rules forbids. Tests and any future source
  /// pass their own.
  const BundledSoundRepository({this._service = const BundledSoundService()});

  final SoundService _service;

  /// The bundled sounds for [aspect], keyed by sound key.
  ///
  /// `attribution` is populated only for the clips the service credits; a
  /// CC0 clip comes back with it null.
  @override
  Future<Map<String, BundledSound>> getSounds(SoundAspect aspect) async => {
    for (final entry in (await _service.fetchSounds(aspect)).entries)
      entry.key: BundledSound(
        path: entry.value.path,
        attribution: entry.value.attribution,
      ),
  };
}
