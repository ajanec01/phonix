/// A sound the app can play, and where its audio comes from.
///
/// [Sound] is sealed so every source the app grows has to be a declared
/// variant: today the only one is [BundledSound], and a future remote source
/// would be a second one. Being sealed is also why the variant replaces what
/// would otherwise be an "is this bundled?" flag — the type answers that.
///
/// Dart requires a sealed type's variants to live in the same library, so
/// [BundledSound] is a `part` of this one. That keeps the one-public-class-per
/// -file rule in `CLAUDE.md` without giving up exhaustiveness: anything that
/// switches over a [Sound] still fails to compile when a variant is added.
library;

import 'attribution.dart';

part 'bundled_sound.dart';

sealed class Sound {
  const Sound({this.attribution});

  /// The credit this clip's licence obliges the app to show, or `null` when
  /// the licence asks for none (every CC0 clip).
  final Attribution? attribution;
}
