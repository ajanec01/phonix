/// Asset paths for the Phase 1 — Aspect 3 (Body Percussion) clip set.
///
/// Aspect 3 of Letters and Sounds is the rhythm-copying game: a pattern of
/// body-percussion sounds is played, and the child copies it back. The
/// framework builds those patterns from the sounds a child can make with
/// their own body — "claps, knee pats and foot stamps" — and passes short
/// sequences such as *clap, stamp, clap* around the group, so each clip here
/// is a single hit rather than a phrase: a clap, a foot stamp, a knee pat and
/// a finger click.
///
/// Every clip is one short hit (under a second) so sequences can be built
/// from them at a child's tapping speed; the four are level-matched to each
/// other so no hit in a pattern jumps out or disappears. A clip holding two
/// hits would make every beat land as two, so `aspect3_sounds_test.dart`
/// measures the bundled files and fails if one does — including on a second
/// attack far too quiet to count as a hit of its own.
///
/// Every clip is bundled rather than streamed, so Aspect 3 works with no
/// network. Provenance and licensing for all 4 clips are recorded in
/// `AUDIO_CREDITS.md` at the repository root; `aspect3_sounds_test.dart`
/// asserts the two cannot drift apart.
///
/// Layering: this map belongs to the repository layer and must only be read
/// from within `data/repository/`. A ViewModel or View that imports it would
/// reach past the repository boundary; `aspect3_sounds_test.dart` enforces
/// this.
library;

/// Maps an Aspect 3 body-percussion key to its bundled asset path.
///
/// Keys are the sound's plain-English name, which is also the key used by
/// `AUDIO_CREDITS.md`.
const Map<String, String> aspect3SoundPaths = {
  'clap': 'assets/sounds/aspect3/clap.mp3',
  'stamp': 'assets/sounds/aspect3/stamp.mp3',
  'pat': 'assets/sounds/aspect3/pat.mp3',
  'click': 'assets/sounds/aspect3/click.mp3',
};
