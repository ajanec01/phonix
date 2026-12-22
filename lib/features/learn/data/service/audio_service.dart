/// Plays one clip at a time.
///
/// [play] resolves when playback has *begun*, not when the clip ends. The two
/// are reported separately on purpose: a caller that wants to show a stop
/// control while a clip is audible needs the start, and `just_audio`'s own
/// `AudioPlayer.play()` future completes only once playback "completes or is
/// paused or stopped" — awaiting that would hand the caller the end of the
/// clip and call it the beginning.
abstract class AudioService {
  /// Starts [assetPath], resolving once the clip has started playing.
  Future<void> play(String assetPath);

  Future<void> stop();

  Future<void> dispose();

  /// Emits once each time a clip reaches its own end.
  ///
  /// A clip ended by [stop] or by starting another one does not emit: the
  /// caller already knows it asked for that, and the event exists only for
  /// the ending it cannot predict.
  Stream<void> get playbackComplete;
}
