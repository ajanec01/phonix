import '../../domain/model/attribution.dart';
import '../../domain/model/sound.dart';
import '../../domain/model/sound_aspect.dart';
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
/// Every read here resolves immediately because the bundled sources are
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
  Future<Map<String, BundledSound>> getSounds(SoundAspect aspect) async =>
      _join(
        await _service.fetchSoundPaths(aspect),
        await _service.fetchAttributions(),
      );

  /// Every sound, across every aspect, that obliges the app to show a credit.
  ///
  /// This is what an in-app credits screen lists: `CLAUDE.md` → Audio
  /// licensing requires every CC-BY clip to be credited where app users can
  /// see it, and nothing else has to appear there.
  ///
  /// The credits are fetched once and joined against each aspect's paths in
  /// turn, rather than by calling [getSounds] per aspect, so a remote source
  /// is asked for them once instead of once per aspect.
  @override
  Future<Map<String, BundledSound>> getAttributedSounds() async {
    final attributions = await _service.fetchAttributions();
    final attributed = <String, BundledSound>{};
    for (final aspect in SoundAspect.values) {
      final sounds = _join(
        await _service.fetchSoundPaths(aspect),
        attributions,
      );
      for (final entry in sounds.entries) {
        if (entry.value.attribution != null) {
          attributed[entry.key] = entry.value;
        }
      }
    }
    return attributed;
  }

  /// Pairs each path with its credit, where the clip has one.
  Map<String, BundledSound> _join(
    Map<String, String> paths,
    Map<String, Attribution> attributions,
  ) => {
    for (final entry in paths.entries)
      entry.key: BundledSound(
        path: entry.value,
        attribution: attributions[entry.key],
      ),
  };
}
