/// Which Letters and Sounds Phase 1 aspect a sound belongs to.
///
/// This is the argument [SoundRepository] takes, and it is what makes the
/// bundled/remote choice a repository-level decision: a caller asks for "the
/// sounds for Aspect 4" and the repository decides where that aspect's clips
/// come from. Without it a repository could only ever hand back everything it
/// has, so the choice would have to be made once for the whole app.
///
/// The framework numbers the aspects 1–7. Only the aspects whose clips are
/// bundled today appear here, and a new one is added as its sound set lands;
/// `BundledSoundService.fetchSoundPaths` switches over this enum without a
/// default arm, so adding a value fails the build until that aspect is given
/// a source rather than silently returning no sounds.
///
/// Distinct from the `Aspect` content model, which carries an aspect's
/// title and parent guide as read from the curriculum. This names the aspect;
/// that one describes it.
enum SoundAspect { aspect1, aspect2, aspect3, aspect4, aspect5, aspect6 }
