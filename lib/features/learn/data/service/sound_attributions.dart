/// Attribution data for every bundled clip whose licence requires a credit.
///
/// This is the raw static data source behind `BundledSoundRepository`: it
/// holds no domain logic, only one row per credited clip, keyed by the same
/// sound key the per-aspect path maps use.
///
/// **Only `Attribution`-licensed clips appear here.** The CC0 clips of
/// Aspects 1, 2, 3 and 6 need no credit, so listing them would be provenance
/// with no runtime reader — `AUDIO_CREDITS.md` is where every clip's full
/// provenance lives, including the Freesound id and the ear-check date that
/// no screen shows.
///
/// `AUDIO_CREDITS.md` is never read at runtime. The two cannot drift apart
/// anyway: `audio_credits_test.dart` asserts this map and the file's
/// `Attribution` rows name the same keys and the same four fields, so a clip
/// re-sourced under a new licence fails the test rather than silently losing
/// its credit.
library;

import '../../domain/model/attribution.dart';

/// Maps a sound key to the credit its licence obliges the app to show.
///
/// A key missing from this map is CC0, which is why
/// `BundledSoundRepository` leaves such a sound's `attribution` null.
const Map<String, Attribution> soundAttributions = {
  // Aspect 4 — the "car / star" rhyme family.
  'carfamily_car': Attribution(
    soundName: 'car.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109869/',
  ),
  'carfamily_star': Attribution(
    soundName: 'star.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109919/',
  ),
  // Aspect 4 — the "dog / frog" rhyme family.
  'dogfamily_dog': Attribution(
    soundName: 'dog.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109872/',
  ),
  'dogfamily_frog': Attribution(
    soundName: 'frog.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109879/',
  ),
  // Aspect 4 — the "rain / train" rhyme family.
  'rainfamily_rain': Attribution(
    soundName: 'rain.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109915/',
  ),
  'rainfamily_train': Attribution(
    soundName: 'train.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109922/',
  ),
  // Aspect 4 — the "shoe / two" rhyme family.
  'shoefamily_shoe': Attribution(
    soundName: 'Shoe (f).wav',
    author: 'margo_heston',
    licence: 'Attribution',
    url: 'https://freesound.org/people/margo_heston/sounds/196543/',
  ),
  'shoefamily_two': Attribution(
    soundName: 'Two (f).wav',
    author: 'margo_heston',
    licence: 'Attribution',
    url: 'https://freesound.org/people/margo_heston/sounds/197016/',
  ),
  // Aspect 5 — the "k" alliteration group.
  'kgroup_cow': Attribution(
    soundName: 'cow.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109870/',
  ),
  'kgroup_key': Attribution(
    soundName: 'key.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109894/',
  ),
  'kgroup_king': Attribution(
    soundName: 'king.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109895/',
  ),
  'kgroup_egg': Attribution(
    soundName: 'egg.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109875/',
  ),
  // Aspect 5 — the "l" alliteration group.
  'lgroup_lion': Attribution(
    soundName: 'lion.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109898/',
  ),
  'lgroup_leaf': Attribution(
    soundName: 'leaf.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109896/',
  ),
  'lgroup_lemon': Attribution(
    soundName: 'lemon.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109897/',
  ),
  'lgroup_fire': Attribution(
    soundName: 'fire.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109877/',
  ),
  // Aspect 5 — the "b" alliteration group.
  'bgroup_bear': Attribution(
    soundName: 'bear.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109865/',
  ),
  'bgroup_boat': Attribution(
    soundName: 'boat.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109866/',
  ),
  'bgroup_butterfly': Attribution(
    soundName: 'butterfly.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109867/',
  ),
  'bgroup_juice': Attribution(
    soundName: 'juice.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109892/',
  ),
  // Aspect 5 — the "h" alliteration group.
  'hgroup_horse': Attribution(
    soundName: 'horse.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109885/',
  ),
  'hgroup_helicopter': Attribution(
    soundName: 'helicopter.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109884/',
  ),
  'hgroup_hammer': Attribution(
    soundName: 'hammer.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109883/',
  ),
  'hgroup_mouse': Attribution(
    soundName: 'mouse.wav',
    author: 'tim.kahn',
    licence: 'Attribution',
    url: 'https://freesound.org/people/tim.kahn/sounds/109900/',
  ),
};
