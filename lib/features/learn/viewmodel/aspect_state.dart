import '../domain/model/aspect.dart';

sealed class AspectState {}

class AspectStateLoading extends AspectState {}

class AspectStateLoaded extends AspectState {
  AspectStateLoaded({required this.aspects, this.playingAspectNumber});

  final List<Aspect> aspects;

  /// The `number` of the aspect whose preview clip is playing, or `null` when
  /// nothing is.
  ///
  /// It lives in the state rather than in a private ViewModel field because
  /// the cards rebuild from `AspectState` alone, and only one aspect can play
  /// at a time — so a single number says both which card shows a stop control
  /// and that every other card shows a play one.
  final int? playingAspectNumber;
}

class AspectStateError extends AspectState {
  AspectStateError({required this.message});
  final String message;
}
