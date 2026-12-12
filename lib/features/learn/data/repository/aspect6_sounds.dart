/// Asset paths for the Phase 1 — Aspect 6 (Voice Sounds) clip set.
///
/// Aspect 6 of Letters and Sounds is the voice-sounds work, and the activity
/// this set feeds asks the child to hear a vocal sound and tap the feature it
/// has: *loud*, *quiet*, *high* or *low*. "Give me a sound" names a loud sound
/// and a change "from high to low" among the features to talk about, and the
/// aspect's own Voice sounds list supplies the quiet end of it — "Keep
/// everyone quiet – shshshsh".
///
/// Every clip is a non-lexical vocalisation rather than a spoken word, which
/// is what the framework models: *hiss like a snake – ssssss*, *keep everyone
/// quiet – shshshsh*, a squeal, a hum. So unlike Aspect 4, no clip here holds
/// a word a child could read off instead of listening to the sound.
///
/// Two clips per feature, eight in total. Keys are composite —
/// `<feature>_<sound>` — so a feature's two clips share a key prefix and the
/// map stays flat. Flat matters: the credits helpers (`rowsForPaths`,
/// `bundledSoundPathsByAspect`) type against `Map<String, String>`, and
/// `aspect1_sounds.dart` groups the same way, with the grouping carried by the
/// key rather than by a nested type.
///
/// **Loudness is content here, not mastering.** Aspects 3 and 4 match every
/// clip in the set to one level; doing that to Aspect 6 would delete the
/// answer to half its questions. So the `loud` pair is matched to each other
/// at a loud level, the `quiet` pair at a quiet one 16 dB below it, and the
/// `high` and `low` pairs to a shared level in between — so that for those two
/// the pitch is the only thing that differs. `aspect6_sounds_test.dart`
/// asserts all four, along with the pitch bands the `high` and `low` clips sit
/// in, against the bundled files.
///
/// Every clip is bundled rather than streamed, so Aspect 6 works with no
/// network. Provenance and licensing for all 8 clips are recorded in
/// `AUDIO_CREDITS.md` at the repository root; `aspect6_sounds_test.dart`
/// asserts the two cannot drift apart. Every one is Creative Commons 0, so
/// unlike Aspect 4 this set carries no attribution obligation and the in-app
/// credits screen does not block it.
///
/// Layering: this map belongs to the repository layer and must only be read
/// from within `data/repository/`. A ViewModel or View that imports it would
/// reach past the repository boundary; `aspect6_sounds_test.dart` enforces
/// this.
library;

/// Maps an Aspect 6 voice-sound key to its bundled asset path.
///
/// Keys are `<feature>_<sound>`, which is also the key used by
/// `AUDIO_CREDITS.md`.
const Map<String, String> aspect6SoundPaths = {
  // Loud: raised-effort vocal exclamations.
  'loud_cheer': 'assets/sounds/aspect6/loud_cheer.mp3',
  'loud_shout': 'assets/sounds/aspect6/loud_shout.mp3',
  // Quiet: unvoiced breath sounds, the framework's "shshshsh" and "ssssss".
  'quiet_shush': 'assets/sounds/aspect6/quiet_shush.mp3',
  'quiet_hiss': 'assets/sounds/aspect6/quiet_hiss.mp3',
  // High: sustained vocal squeaks, around 1.1 kHz.
  'high_squeal': 'assets/sounds/aspect6/high_squeal.mp3',
  'high_squeak': 'assets/sounds/aspect6/high_squeak.mp3',
  // Low: hummed male vocalisations, around 160 Hz.
  'low_hum': 'assets/sounds/aspect6/low_hum.mp3',
  'low_murmur': 'assets/sounds/aspect6/low_murmur.mp3',
};
