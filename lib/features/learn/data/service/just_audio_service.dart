import 'dart:async';

import 'package:just_audio/just_audio.dart';

import 'audio_service.dart';

class JustAudioService implements AudioService {
  JustAudioService({required this._player});

  final AudioPlayer _player;

  /// Loads [assetPath] and starts it, without waiting for it to finish.
  ///
  /// `AudioPlayer.play()` is deliberately not awaited: its future completes
  /// only when playback completes, is paused or is stopped, so awaiting it
  /// would make this method resolve at the end of the clip and leave a caller
  /// unable to show a stop control for the whole time the clip is audible.
  /// `setAsset` *is* awaited, so a failure to load still surfaces here.
  ///
  /// With the future dropped, a failure raised after playback starts has
  /// nowhere to go, so it is swallowed rather than left to surface as an
  /// unhandled asynchronous error; [playbackComplete] still reports a clip
  /// that reaches its end.
  @override
  Future<void> play(String assetPath) async {
    await _player.setAsset(assetPath);
    unawaited(_player.play().onError<Object>((_, _) {}));
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();

  /// `ProcessingState.completed` is the player reaching the end of the audio.
  /// [stop] moves it to `idle` instead, so an explicit stop emits nothing.
  @override
  Stream<void> get playbackComplete => _player.processingStateStream
      .where((state) => state == ProcessingState.completed);
}
