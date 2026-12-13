/// Asset paths for the Phase 1 — Aspect 5 (Alliteration) clip set.
///
/// Aspect 5 of Letters and Sounds is the alliteration work, and the activity
/// this set feeds is Odd One Out: the child hears four words, three of which
/// begin with the same sound, and picks the one that does not. So like Aspect
/// 4 and unlike Aspects 1–3, every clip here is a spoken word rather than a
/// sound effect — one adult voice saying one word, with nothing else in the
/// clip.
///
/// Four groups of four words. The first three words of each group share an
/// initial phoneme and the fourth is the odd one out:
///
/// | Group | Shares the sound | Odd one out |
/// |---|---|---|
/// | `kgroup` | /k/ — *cow*, *key*, *king* | *egg* |
/// | `lgroup` | /l/ — *lion*, *leaf*, *lemon* | *fire* |
/// | `bgroup` | /b/ — *bear*, *boat*, *butterfly* | *juice* |
/// | `hgroup` | /h/ — *horse*, *helicopter*, *hammer* | *mouse* |
///
/// The framework supplies two of the four: *cup, cow, candle, car* ("Digging
/// for treasure") and *a lion, a lizard, a leopard, a llama* ("Bertha goes to
/// the zoo"). Only `cow` and `lion` of those can be sourced as isolated
/// spoken-word recordings, so each group keeps the framework's initial sound
/// and fills the other two places from the same voice; `AUDIO_CREDITS.md` →
/// Aspect 5 says what was available and what was not.
///
/// Letters and Sounds itself names "Odd one out" under Aspect 4, where the odd
/// word is the one that does not *rhyme*. Running it on the sound at the start
/// of the word instead is Aspect 5's own skill — "to listen to sounds at the
/// beginning of words and hear the differences between them" — so this set
/// takes the activity's shape from the Aspect 4 pages and its word sets from
/// the Aspect 5 ones.
///
/// **A group is named after the phoneme its three words share, not a letter.**
/// `kgroup` holds *cow*, *key* and *king*: Phase 1 is entirely oral, so a
/// group is a set of words that *sound* alike at the start, and the c/k
/// spelling split is irrelevant until Phase 2. The odd word is therefore the
/// one in the group whose name does not begin with the group's phoneme, which
/// `aspect5_sounds_test.dart` asserts against the phoneme of every word.
///
/// Keys are composite — `<phoneme>group_<word>` — so a group's four words
/// share a key prefix and the map stays flat. Flat matters: the credits
/// helpers (`rowsForPaths`, `bundledSoundPathsByAspect`) type against
/// `Map<String, String>`, and `aspect1_sounds.dart` groups the same way, with
/// the grouping carried by the key rather than by a nested type.
///
/// **Nothing but the initial sound may give the answer away.** Odd One Out
/// asks a child to pick a word out of four by how it starts, so any other
/// difference that tracks the odd word is a way to be right without
/// listening. Three are measurable, and all three are asserted against the
/// bundled files rather than argued for in a pull request:
///
/// * *Voice* — all sixteen clips are the same speaker from one Freesound pack,
///   so no group changes voice on its odd word. This is the one thing Aspect 4
///   could not do (`AUDIO_CREDITS.md` → Aspect 4), and for Odd One Out it is
///   not optional: a voice change would hand over the answer.
/// * *Loudness* — all sixteen are matched to one level, as Aspect 4's eight
///   are, so the odd word is neither louder nor quieter than its group.
/// * *Length* — in every group the odd word is spoken for longer than the
///   shortest of the other three and for less time than the longest, so the
///   odd one out is never the long word or the short word.
///
/// Every clip is bundled rather than streamed, so Aspect 5 works with no
/// network. Provenance and licensing for all 16 clips are recorded in
/// `AUDIO_CREDITS.md` at the repository root; `aspect5_sounds_test.dart`
/// asserts the two cannot drift apart.
///
/// **These clips are Creative Commons Attribution, not CC0.** CC0 was searched
/// first for every one of the sixteen words and returned sound effects of the
/// thing rather than anyone saying it (see `AUDIO_CREDITS.md` → Aspect 5
/// sourcing), the same result Aspect 4 reached, so the set carries a permanent
/// attribution obligation and must not ship before the app's own credits
/// screen exists.
///
/// Layering: this map belongs to the repository layer and must only be read
/// from within `data/repository/`. A ViewModel or View that imports it would
/// reach past the repository boundary; `aspect5_sounds_test.dart` enforces
/// this.
library;

/// Maps an Aspect 5 alliteration-group word key to its bundled asset path.
///
/// Keys are `<phoneme>group_<word>`, which is also the key used by
/// `AUDIO_CREDITS.md`.
const Map<String, String> aspect5SoundPaths = {
  // /k/ group: cow, key and king share the sound; egg is the odd one out.
  'kgroup_cow': 'assets/sounds/aspect5/kgroup_cow.mp3',
  'kgroup_key': 'assets/sounds/aspect5/kgroup_key.mp3',
  'kgroup_king': 'assets/sounds/aspect5/kgroup_king.mp3',
  'kgroup_egg': 'assets/sounds/aspect5/kgroup_egg.mp3',
  // /l/ group: lion, leaf and lemon share the sound; fire is the odd one out.
  'lgroup_lion': 'assets/sounds/aspect5/lgroup_lion.mp3',
  'lgroup_leaf': 'assets/sounds/aspect5/lgroup_leaf.mp3',
  'lgroup_lemon': 'assets/sounds/aspect5/lgroup_lemon.mp3',
  'lgroup_fire': 'assets/sounds/aspect5/lgroup_fire.mp3',
  // /b/ group: bear, boat and butterfly share it; juice is the odd one out.
  'bgroup_bear': 'assets/sounds/aspect5/bgroup_bear.mp3',
  'bgroup_boat': 'assets/sounds/aspect5/bgroup_boat.mp3',
  'bgroup_butterfly': 'assets/sounds/aspect5/bgroup_butterfly.mp3',
  'bgroup_juice': 'assets/sounds/aspect5/bgroup_juice.mp3',
  // /h/ group: horse, helicopter and hammer share it; mouse is the odd one.
  'hgroup_horse': 'assets/sounds/aspect5/hgroup_horse.mp3',
  'hgroup_helicopter': 'assets/sounds/aspect5/hgroup_helicopter.mp3',
  'hgroup_hammer': 'assets/sounds/aspect5/hgroup_hammer.mp3',
  'hgroup_mouse': 'assets/sounds/aspect5/hgroup_mouse.mp3',
};
