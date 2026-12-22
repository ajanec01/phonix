import 'package:just_audio/just_audio.dart';

import '../service/audio_service.dart';
import '../service/just_audio_service.dart';

/// Plays a single clip at a time, wherever that clip comes from.
///
/// The one playback surface the app above `data/` is allowed to hold: a
/// ViewModel asks for an asset path to be played or stopped and never learns
/// which player is behind it.
class AudioRepository {
  /// [service] defaults to the real player so a ViewModel can build this
  /// repository without reaching into `data/service/` itself, which
  /// `CLAUDE.md` → Dependency rules forbids — the same shape
  /// `BundledSoundRepository` uses for its `SoundService`. Tests pass their
  /// own.
  AudioRepository({AudioService? service})
    : _service = service ?? JustAudioService(player: AudioPlayer());

  final AudioService _service;

  Future<void> play(String assetPath) => _service.play(assetPath);
  Future<void> stop() => _service.stop();
  Future<void> dispose() => _service.dispose();
}
