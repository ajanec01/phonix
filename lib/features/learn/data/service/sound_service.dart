import '../../domain/model/sound_aspect.dart';
import 'sound_data.dart';

/// The raw sound data a [SoundRepository] turns into domain models.
///
/// Abstract so the repository depends on the capability rather than on the
/// compile-time maps behind it: a repository test passes a fake with two
/// keys instead of reasoning about all 58 bundled clips, and a remote source
/// can later arrive as a second implementation without the repository
/// changing. [BundledSoundService] is today's only implementation.
///
/// Async and per-aspect for the same reasons [SoundRepository] is — this is
/// the layer where a remote source's I/O would actually happen, so a
/// synchronous contract here would make the repository unable to hold one. A
/// bundled implementation satisfies it by completing immediately.
///
/// One method, not one per field. Everything the source knows about a sound
/// arrives together as a [SoundData]; see that typedef for why.
abstract class SoundService {
  /// Everything the source knows about [aspect]'s sounds, keyed by sound key.
  ///
  /// A key absent from the result is a sound this source cannot serve for
  /// this aspect. A key present with a null `attribution` is a CC0 clip that
  /// needs no credit, not a clip whose credit is missing.
  Future<Map<String, SoundData>> fetchSounds(SoundAspect aspect);
}
