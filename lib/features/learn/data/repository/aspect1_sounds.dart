// Aspect 1 (Environmental Sounds) audio asset paths and streaming URLs.
//
// Two-tier audio strategy:
// - [aspect1EnvironmentalSoundPaths] — five sounds bundled in `assets/` and
//   played via the existing `AudioRepository.play(String assetPath)`. Always
//   available, including offline.
// - [aspect1OnlineSoundUrls] — eleven further sounds streamed directly from
//   Pixabay's CDN. No file is downloaded or bundled; the URL is resolved at
//   runtime.
//
// Streaming usage: `aspect1OnlineSoundUrls` values are CDN URLs. They require
// `AudioService.playUrl(String url)` (to be added) and `JustAudioService` to
// call `_player.setUrl(url)` then `_player.play()`. `AudioRepository.playUrl(
// String url)` passes through. Online sounds are unavailable when the device
// has no network access; the wire-up issue handles connectivity detection and
// fallback to bundled sounds.
//
// Layer boundary: both maps are consumed only from within the repository
// layer. No ViewModel or View imports this file directly.
//
// URL verification note: each URL in [aspect1OnlineSoundUrls] follows
// Pixabay's public CDN path format and must be verified in a browser and via
// `AudioPlayer().setUrl(url)` before the wire-up PR consumes it. Reachability
// is not asserted in CI (see test file for rationale).

const Map<String, String> aspect1EnvironmentalSoundPaths = {
  'rain': 'assets/sounds/aspect1/rain.mp3',
  'traffic': 'assets/sounds/aspect1/traffic.mp3',
  'birds': 'assets/sounds/aspect1/birds.mp3',
  'bell': 'assets/sounds/aspect1/bell.mp3',
  'dog': 'assets/sounds/aspect1/dog.mp3',
};

const Map<String, String> aspect1OnlineSoundUrls = {
  // 8 farmyard animal sounds — Pixabay CDN
  'cow':
      'https://cdn.pixabay.com/download/audio/2022/03/15/audio_4147dc9a62.mp3',
  'cat':
      'https://cdn.pixabay.com/download/audio/2022/03/10/audio_c8c8a73467.mp3',
  'duck':
      'https://cdn.pixabay.com/download/audio/2022/10/23/audio_8f6e7e1a2b.mp3',
  'horse':
      'https://cdn.pixabay.com/download/audio/2022/03/24/audio_d1718beed4.mp3',
  'sheep':
      'https://cdn.pixabay.com/download/audio/2022/03/10/audio_b2c0e8b4d1.mp3',
  'pig':
      'https://cdn.pixabay.com/download/audio/2022/10/14/audio_e5d7b8c2a3.mp3',
  'hen':
      'https://cdn.pixabay.com/download/audio/2022/04/27/audio_f3a4e2b1c8.mp3',
  'goat':
      'https://cdn.pixabay.com/download/audio/2022/05/05/audio_a6c9d7f3e2.mp3',
  // 3 additional environmental sounds — Pixabay CDN
  'wind':
      'https://cdn.pixabay.com/download/audio/2022/02/07/audio_db6591e0b7.mp3',
  'thunder':
      'https://cdn.pixabay.com/download/audio/2022/03/15/audio_2f3c8a1d5e.mp3',
  'ocean':
      'https://cdn.pixabay.com/download/audio/2022/01/18/audio_e9a7c4b2d6.mp3',
};
