import '../../domain/model/sound.dart';

/// Where the rest of the app asks for sounds.
///
/// Abstract so a ViewModel — #62's credits screen is the first — depends on
/// this contract and not on [BundledSoundRepository], which lets its tests
/// substitute a two-sound fake instead of asserting against all 58 bundled
/// clips. It is also the seam a remote source plugs into: a second
/// implementation can serve [Sound]s the bundle does not carry without any
/// consumer changing.
///
/// Values are typed [Sound] rather than `BundledSound` for the same reason —
/// a consumer that only needs a credit must not be written against the
/// bundled variant. [BundledSoundRepository] narrows the return type for
/// callers that do want the asset path.
abstract class SoundRepository {
  /// Every sound the source can play, keyed by its sound key.
  Map<String, Sound> getSounds();

  /// Only the sounds whose licence obliges the app to show a credit.
  Map<String, Sound> getAttributedSounds();
}
