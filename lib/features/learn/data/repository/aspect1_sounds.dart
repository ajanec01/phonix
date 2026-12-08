/// Asset paths for the Phase 1 — Aspect 1 (Environmental Sounds) clip set.
///
/// Aspect 1 underpins two Letters and Sounds activities: *Sound Recognition*
/// (the child hears a sound and taps the matching picture) and *Describe and
/// find it* (the child identifies and imitates a farmyard animal), which is
/// why the farmyard animals sit alongside the general environmental sounds.
///
/// Every clip is bundled rather than streamed, so Aspect 1 works with no
/// network. Provenance and licensing for all 13 clips are recorded in
/// `AUDIO_CREDITS.md` at the repository root; `aspect1_sounds_test.dart`
/// asserts the two cannot drift apart.
///
/// Layering: this map belongs to the repository layer and must only be read
/// from within `data/repository/`. A ViewModel or View that imports it would
/// reach past the repository boundary; `aspect1_sounds_test.dart` enforces
/// this.
library;

/// Maps an Aspect 1 sound key to its bundled asset path.
///
/// Keys are the sound's plain-English name, which is also the key used by
/// `AUDIO_CREDITS.md`.
const Map<String, String> aspect1SoundPaths = {
  // Environmental sounds.
  'rain': 'assets/sounds/aspect1/rain.mp3',
  'traffic': 'assets/sounds/aspect1/traffic.mp3',
  'birds': 'assets/sounds/aspect1/birds.mp3',
  'bell': 'assets/sounds/aspect1/bell.mp3',
  'dog': 'assets/sounds/aspect1/dog.mp3',
  // Farmyard animals, for "Describe and find it".
  'cow': 'assets/sounds/aspect1/cow.mp3',
  'cat': 'assets/sounds/aspect1/cat.mp3',
  'duck': 'assets/sounds/aspect1/duck.mp3',
  'horse': 'assets/sounds/aspect1/horse.mp3',
  'sheep': 'assets/sounds/aspect1/sheep.mp3',
  'pig': 'assets/sounds/aspect1/pig.mp3',
  'hen': 'assets/sounds/aspect1/hen.mp3',
  'goat': 'assets/sounds/aspect1/goat.mp3',
};
