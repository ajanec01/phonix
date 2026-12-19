import '../../../core/viewmodel/view_model.dart';
import '../data/repository/bundled_sound_repository.dart';
import '../data/repository/sound_repository.dart';
import '../domain/model/attribution.dart';
import '../domain/model/sound_aspect.dart';
import 'credits_state.dart';

/// Collects every credit the app's bundled audio obliges it to show.
///
/// `CLAUDE.md` → Audio licensing requires each CC-BY clip to be credited to
/// app users, so this sweeps **all** of [SoundAspect.values] rather than one
/// aspect: [SoundRepository] has no credits-only read, and a screen fed a
/// single aspect would discharge the obligation only for a user who visited
/// every aspect.
class CreditsViewModel extends ViewModel<CreditsState> {
  /// [repository] is typed as the abstract [SoundRepository] so a test can
  /// pass a two-clip fake instead of asserting against all 24 bundled
  /// credits.
  ///
  /// Its default is the bundled implementation because the default has to
  /// live somewhere, and `CLAUDE.md` → Dependency rules bars the other
  /// candidate: a View may not import a repository. Keeping it here lets
  /// `CreditsScreen` build a working ViewModel while importing nothing below
  /// the ViewModel layer.
  CreditsViewModel({this._repository = const BundledSoundRepository()})
    : super(CreditsStateLoading());

  final SoundRepository _repository;

  /// Reads every aspect and emits the credits of the clips that carry one.
  ///
  /// The aspects are read in [SoundAspect.values] order and each aspect's
  /// clips in the order the repository returns them, so the list a user sees
  /// is stable between launches rather than ordered by whichever read
  /// finished first.
  Future<void> load() async {
    emit(CreditsStateLoading());
    try {
      final credits = <Attribution>[];
      for (final aspect in SoundAspect.values) {
        final sounds = await _repository.getSounds(aspect);
        for (final sound in sounds.values) {
          final attribution = sound.attribution;
          // A CC0 clip carries none, and needs no credit.
          if (attribution != null) credits.add(attribution);
        }
      }
      emit(CreditsStateLoaded(credits: credits));
    } catch (_) {
      emit(
        CreditsStateError(message: 'Could not load credits. Please try again.'),
      );
    }
  }
}
