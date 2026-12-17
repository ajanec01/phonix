import '../../domain/model/sound.dart';
import '../../domain/model/sound_aspect.dart';

/// Where the rest of the app asks for sounds.
///
/// Abstract so a ViewModel — #62's credits screen is the first — depends on
/// this contract and not on [BundledSoundRepository], which lets its tests
/// substitute a two-sound fake instead of asserting against all 58 bundled
/// clips.
///
/// The contract is deliberately shaped for a source the app does not have
/// yet:
///
/// * **Async.** Every read returns a [Future] even though today's bundled
///   source answers from compile-time constants and completes immediately. A
///   remote source cannot, and a consumer written against a synchronous
///   contract would have to be rewritten — along with every widget that
///   builds from it — the day one arrives. Awaiting a value that is already
///   there costs a microtask; changing the contract later costs the callers.
/// * **Per-aspect.** [getSounds] takes a [SoundAspect] so the choice of
///   source can be made per aspect, inside the repository, rather than once
///   for the whole app. That is what lets a later implementation stream one
///   aspect's clips while the rest stay bundled, with no consumer changing.
///
/// Values are typed [Sound] rather than `BundledSound` for the same reason —
/// a consumer that only needs a credit must not be written against the
/// bundled variant, or a remote variant could not be given to it.
/// [BundledSoundRepository] narrows the return type for callers that do want
/// the asset path.
abstract class SoundRepository {
  /// The sounds for [aspect], keyed by sound key.
  Future<Map<String, Sound>> getSounds(SoundAspect aspect);

  /// Every sound, across every aspect, whose licence obliges the app to show
  /// a credit.
  ///
  /// Not per-aspect: the obligation in `CLAUDE.md` → Audio licensing is to
  /// credit every CC-BY clip the app ships, so a credits screen that listed
  /// one aspect at a time would discharge it only if the user visited them
  /// all.
  Future<Map<String, Sound>> getAttributedSounds();
}
