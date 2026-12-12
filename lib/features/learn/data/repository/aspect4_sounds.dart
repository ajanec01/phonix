/// Asset paths for the Phase 1 — Aspect 4 (Rhythm and Rhyme) clip set.
///
/// Aspect 4 of Letters and Sounds is the rhyming work, and the activity this
/// set feeds is Rhyming Pairs: the child matches pairs of picture cards whose
/// words rhyme. So unlike Aspects 1–3, every clip here is a spoken word
/// rather than a sound effect — one adult voice saying one word, with nothing
/// else in the clip.
///
/// Four rhyme families, two words each:
/// *car / star*, *dog / frog*, *rain / train* and *shoe / two*.
///
/// Keys are composite — `<family>family_<word>` — so a family's two words
/// share a key prefix and the map stays flat. Flat matters: the credits
/// helpers (`rowsForPaths`, `bundledSoundPathsByAspect`) type against
/// `Map<String, String>`, and `aspect1_sounds.dart` groups the same way, with
/// the grouping carried by the key rather than by a nested type.
///
/// Every clip is bundled rather than streamed, so Aspect 4 works with no
/// network. Provenance and licensing for all 8 clips are recorded in
/// `AUDIO_CREDITS.md` at the repository root; `aspect4_sounds_test.dart`
/// asserts the two cannot drift apart.
///
/// **These clips are Creative Commons Attribution, not CC0.** No isolated
/// spoken-word recording of any rhyme-pair word was available under CC0 (see
/// `AUDIO_CREDITS.md` → Aspect 4 sourcing), so the set carries a permanent
/// attribution obligation and must not ship before the app's own credits
/// screen exists.
///
/// Layering: this map belongs to the repository layer and must only be read
/// from within `data/repository/`. A ViewModel or View that imports it would
/// reach past the repository boundary; `aspect4_sounds_test.dart` enforces
/// this.
library;

/// Maps an Aspect 4 rhyme-family word key to its bundled asset path.
///
/// Keys are `<family>family_<word>`, which is also the key used by
/// `AUDIO_CREDITS.md`.
const Map<String, String> aspect4SoundPaths = {
  // "car / star" family.
  'carfamily_car': 'assets/sounds/aspect4/carfamily_car.mp3',
  'carfamily_star': 'assets/sounds/aspect4/carfamily_star.mp3',
  // "dog / frog" family.
  'dogfamily_dog': 'assets/sounds/aspect4/dogfamily_dog.mp3',
  'dogfamily_frog': 'assets/sounds/aspect4/dogfamily_frog.mp3',
  // "rain / train" family.
  'rainfamily_rain': 'assets/sounds/aspect4/rainfamily_rain.mp3',
  'rainfamily_train': 'assets/sounds/aspect4/rainfamily_train.mp3',
  // "shoe / two" family.
  'shoefamily_shoe': 'assets/sounds/aspect4/shoefamily_shoe.mp3',
  'shoefamily_two': 'assets/sounds/aspect4/shoefamily_two.mp3',
};
