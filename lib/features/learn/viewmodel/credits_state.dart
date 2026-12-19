import '../domain/model/attribution.dart';

/// What the credits screen shows while, and after, the attributed clips are
/// collected.
///
/// The loaded case carries [Attribution]s rather than `Sound`s because a
/// credit is all the screen renders: the asset path and the sound key say
/// nothing a user reading credits needs. Filtering out the clips that carry
/// no credit is therefore the ViewModel's job, not the view's — a view handed
/// every sound would have to decide which ones oblige the app to show
/// something, and `CLAUDE.md` → Audio licensing makes that a licence
/// question, not a layout one.
sealed class CreditsState {}

class CreditsStateLoading extends CreditsState {}

class CreditsStateLoaded extends CreditsState {
  CreditsStateLoaded({required this.credits});

  /// One entry per clip the app must credit, in aspect order.
  ///
  /// Empty is a legitimate loaded state, not an error: a bundle of nothing
  /// but CC0 clips obliges the app to credit nobody.
  final List<Attribution> credits;
}

class CreditsStateError extends CreditsState {
  CreditsStateError({required this.message});
  final String message;
}
