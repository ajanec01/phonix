import '../../domain/model/attribution.dart';
import '../../domain/model/sound_aspect.dart';

/// The raw sound data a [SoundRepository] joins into domain models.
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
/// The two halves stay separate because they are separate data: every clip
/// has a path, only the CC-BY ones have a credit. Joining them is the
/// repository's job, not this layer's.
abstract class SoundService {
  /// The sound keys [aspect] can play, each mapped to its asset path.
  Future<Map<String, String>> fetchSoundPaths(SoundAspect aspect);

  /// The credit each CC-BY clip obliges the app to show, keyed by sound key,
  /// across every aspect.
  ///
  /// A key absent here is CC0 and needs no credit, so callers must treat a
  /// missing entry as "no attribution", not as missing data.
  Future<Map<String, Attribution>> fetchAttributions();
}
