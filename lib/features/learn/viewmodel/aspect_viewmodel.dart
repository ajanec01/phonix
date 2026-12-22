import 'dart:async';

import '../../../core/viewmodel/view_model.dart';
import '../data/repository/audio_repository.dart';
import '../data/repository/bundled_sound_repository.dart';
import '../data/repository/curriculum_repository.dart';
import '../data/repository/sound_repository.dart';
import '../domain/model/aspect.dart';
import '../domain/model/sound.dart';
import '../domain/model/sound_aspect.dart';
import 'aspect_state.dart';

/// Drives one phase's activity list and the preview clip its cards can play.
class AspectViewModel extends ViewModel<AspectState> {
  /// [soundRepository] defaults to the bundled implementation and
  /// [audioRepository] to the real player, for the same reason
  /// `CreditsViewModel` defaults its own: the default has to live somewhere,
  /// and `CLAUDE.md` → Dependency rules bars the other candidate — a View may
  /// not import a repository, let alone the service behind it.
  ///
  /// [audioRepository] is nullable rather than a defaulted value because
  /// [AudioRepository] wraps a stateful player and so cannot be `const`.
  AspectViewModel({
    required this._repository,
    required this._phaseNumber,
    this._soundRepository = const BundledSoundRepository(),
    AudioRepository? audioRepository,
  }) : _audioRepository = audioRepository ?? AudioRepository(),
       super(AspectStateLoading());

  final CurriculumRepository _repository;
  final int _phaseNumber;
  final SoundRepository _soundRepository;
  final AudioRepository _audioRepository;

  /// Counts [play] calls so a superseded one cannot finish.
  ///
  /// Every step of [play] is awaited, so two quick taps interleave: without
  /// this, the slower call could start its clip — or emit its aspect number —
  /// after the newer one already did, leaving two clips playing or the state
  /// naming a card that is not the one being heard. Each call takes a ticket
  /// and abandons itself the moment a newer call, [stop] or [dispose] takes
  /// another.
  int _playRequest = 0;

  Future<void> load() async {
    emit(AspectStateLoading());
    try {
      final aspects = await _repository.getAspects(_phaseNumber);
      emit(AspectStateLoaded(aspects: aspects));
    } catch (e) {
      emit(AspectStateError(message: 'Could not load activities. Please try again.'));
    }
  }

  /// Whether [aspect] has a bundled sound set to preview.
  ///
  /// Only Phase 1's Aspects 1–6 do: [SoundAspect] names exactly the aspects
  /// whose clips ship with the app, and Aspect 7 has none (#58). A card this
  /// answers `false` for shows no preview control at all, rather than one
  /// that does nothing.
  bool canPlay(Aspect aspect) => _soundAspectFor(aspect) != null;

  /// Plays the first bundled clip of [aspect] and records it as playing.
  ///
  /// Whatever was playing is stopped first, so at most one clip is ever
  /// audible. An aspect with no bundled sounds, a sound set that comes back
  /// empty, or a failure anywhere in the chain leaves nothing playing rather
  /// than a card stuck showing a stop control.
  Future<void> play(Aspect aspect) async {
    final soundAspect = _soundAspectFor(aspect);
    if (soundAspect == null) return;

    final request = ++_playRequest;
    try {
      await _audioRepository.stop();
      if (request != _playRequest) return;

      final sounds = await _soundRepository.getSounds(soundAspect);
      if (request != _playRequest) return;

      final path = _firstPath(sounds);
      if (path == null) {
        _setPlaying(null);
        return;
      }

      await _audioRepository.play(path);
      if (request != _playRequest) return;
      _setPlaying(aspect.number);
    } catch (_) {
      if (request == _playRequest) _setPlaying(null);
    }
  }

  /// Stops the playing clip, if any, and clears it from the state.
  ///
  /// A stop that fails still clears the state: there is nothing a user could
  /// do about it, and a card left showing a stop control would be worse than
  /// one whose clip is still audible.
  Future<void> stop() async {
    // Taking a ticket abandons any play() still in flight, so a clip cannot
    // start after the user has asked for silence.
    _playRequest++;
    await _audioRepository.stop().onError<Object>((_, _) {});
    _setPlaying(null);
  }

  /// The sound set [aspect] belongs to, or `null` when it has none.
  ///
  /// Mapped explicitly rather than by `SoundAspect.values[number - 1]` so the
  /// pairing does not silently depend on the enum's declaration order.
  SoundAspect? _soundAspectFor(Aspect aspect) {
    if (_phaseNumber != 1) return null;
    return switch (aspect.number) {
      1 => SoundAspect.aspect1,
      2 => SoundAspect.aspect2,
      3 => SoundAspect.aspect3,
      4 => SoundAspect.aspect4,
      5 => SoundAspect.aspect5,
      6 => SoundAspect.aspect6,
      _ => null,
    };
  }

  /// The asset path of the first clip in [sounds], or `null` if there is none.
  ///
  /// [Sound] is sealed, so the switch is exhaustive today and a second source
  /// — a remote one — would fail to compile here until it is handled, rather
  /// than falling through to "no path".
  String? _firstPath(Map<String, Sound> sounds) {
    if (sounds.isEmpty) return null;
    return switch (sounds.values.first) {
      BundledSound(:final path) => path,
    };
  }

  /// Re-emits the loaded list with [number] playing, if that is a change.
  ///
  /// Nothing is emitted when the list is not loaded — there are no cards to
  /// redraw — or when the value already holds, which keeps a failed or
  /// empty preview from rebuilding every card for no visible difference.
  void _setPlaying(int? number) {
    final current = state;
    if (current is! AspectStateLoaded) return;
    if (current.playingAspectNumber == number) return;
    emit(
      AspectStateLoaded(aspects: current.aspects, playingAspectNumber: number),
    );
  }

  /// Stops and releases the player; a preview must not outlive the screen.
  ///
  /// Both calls are asynchronous and `dispose` is not, so the chain is left
  /// running and its outcome ignored: the player is being discarded, and an
  /// error from either call has nowhere left to be shown.
  @override
  void dispose() {
    _playRequest++;
    _audioRepository.stop().whenComplete(_audioRepository.dispose).ignore();
    super.dispose();
  }
}
