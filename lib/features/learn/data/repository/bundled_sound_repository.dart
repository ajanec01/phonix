import '../../domain/model/sound.dart';
import '../service/sound_attributions.dart';
import 'aspect1_sounds.dart';
import 'aspect2_sounds.dart';
import 'aspect3_sounds.dart';
import 'aspect4_sounds.dart';
import 'aspect5_sounds.dart';
import 'aspect6_sounds.dart';

/// Joins the bundled asset paths to their attribution data.
///
/// The per-aspect maps say where each clip lives; `soundAttributions` says
/// which clips carry a credit. Neither answers the question a caller actually
/// has — "what is this sound, and does playing it oblige us to credit
/// anyone?" — so this repository joins them into [BundledSound]s and is the
/// only place outside `data/` that should know either source exists.
///
/// Reads are synchronous because both sources are compile-time constants;
/// there is nothing to await. A future remote source would arrive as a second
/// [Sound] variant with its own async path, not by making these futures.
class BundledSoundRepository {
  const BundledSoundRepository();

  /// Every path map the app bundles, in aspect order.
  ///
  /// An aspect that lands without being added here would have its clips
  /// missing from [getSounds]; `bundled_sound_repository_test.dart` asserts
  /// this list stays complete against the test helper's own per-aspect map.
  static const List<Map<String, String>> _pathMaps = [
    aspect1SoundPaths,
    aspect2SoundPaths,
    aspect3SoundPaths,
    aspect4SoundPaths,
    aspect5SoundPaths,
    aspect6SoundPaths,
  ];

  /// Every bundled sound, keyed by its sound key.
  ///
  /// `attribution` is populated only for the clips `soundAttributions` names;
  /// a CC0 clip comes back with it null.
  Map<String, BundledSound> getSounds() => {
    for (final paths in _pathMaps)
      for (final entry in paths.entries)
        entry.key: BundledSound(
          path: entry.value,
          attribution: soundAttributions[entry.key],
        ),
  };

  /// Only the sounds that oblige the app to show a credit.
  ///
  /// This is what an in-app credits screen lists: `CLAUDE.md` → Audio
  /// licensing requires every CC-BY clip to be credited where app users can
  /// see it, and nothing else has to appear there.
  Map<String, BundledSound> getAttributedSounds() => {
    for (final entry in getSounds().entries)
      if (entry.value.attribution != null) entry.key: entry.value,
  };
}
