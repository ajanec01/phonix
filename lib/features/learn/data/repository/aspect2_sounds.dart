/// Asset paths for the Phase 1 — Aspect 2 (Instrumental Sounds) clip set.
///
/// Aspect 2 of Letters and Sounds asks the child to listen to an instrument
/// and name or pick it out, so each clip is one instrument played on its own:
/// a drum, a trumpet, a violin, a piano and a shaker.
///
/// Every clip is bundled rather than streamed, so Aspect 2 works with no
/// network. Provenance and licensing for all 5 clips are recorded in
/// `AUDIO_CREDITS.md` at the repository root; `aspect2_sounds_test.dart`
/// asserts the two cannot drift apart.
///
/// Layering: this map belongs to the repository layer and must only be read
/// from within `data/repository/`. A ViewModel or View that imports it would
/// reach past the repository boundary; `aspect2_sounds_test.dart` enforces
/// this.
library;

/// Maps an Aspect 2 instrument key to its bundled asset path.
///
/// Keys are the instrument's plain-English name, which is also the key used by
/// `AUDIO_CREDITS.md`.
const Map<String, String> aspect2SoundPaths = {
  'drum': 'assets/sounds/aspect2/drum.mp3',
  'trumpet': 'assets/sounds/aspect2/trumpet.mp3',
  'violin': 'assets/sounds/aspect2/violin.mp3',
  'piano': 'assets/sounds/aspect2/piano.mp3',
  'shaker': 'assets/sounds/aspect2/shaker.mp3',
};
