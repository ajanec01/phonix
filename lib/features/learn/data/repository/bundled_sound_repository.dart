import '../../domain/model/sound.dart';
import '../service/bundled_sound_service.dart';
import '../service/sound_service.dart';
import 'sound_repository.dart';

/// Joins the bundled asset paths to their attribution data.
///
/// [SoundService] says where each clip lives and which clips carry a credit.
/// Neither half answers the question a caller actually has — "what is this
/// sound, and does playing it oblige us to credit anyone?" — so this
/// repository joins them into [BundledSound]s and is the only place outside
/// `data/` that should know either source exists.
///
/// Reads are synchronous because the bundled sources are compile-time
/// constants; there is nothing to await. A remote source would be a separate
/// [SoundRepository] implementation with its own async contract, so this one
/// stays honest about costing nothing.
class BundledSoundRepository implements SoundRepository {
  /// [service] defaults to the bundled source so a screen can build the
  /// repository without reaching into `data/service/` itself, which
  /// `CLAUDE.md` → Dependency rules forbids. Tests and any future source
  /// pass their own.
  const BundledSoundRepository({
    this._service = const BundledSoundService(),
  });

  final SoundService _service;

  /// Every bundled sound, keyed by its sound key.
  ///
  /// `attribution` is populated only for the clips the service credits; a
  /// CC0 clip comes back with it null.
  @override
  Map<String, BundledSound> getSounds() {
    final attributions = _service.fetchAttributions();
    return {
      for (final entry in _service.fetchSoundPaths().entries)
        entry.key: BundledSound(
          path: entry.value,
          attribution: attributions[entry.key],
        ),
    };
  }

  /// Only the sounds that oblige the app to show a credit.
  ///
  /// This is what an in-app credits screen lists: `CLAUDE.md` → Audio
  /// licensing requires every CC-BY clip to be credited where app users can
  /// see it, and nothing else has to appear there.
  @override
  Map<String, BundledSound> getAttributedSounds() => {
    for (final entry in getSounds().entries)
      if (entry.value.attribution != null) entry.key: entry.value,
  };
}
