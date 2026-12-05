// Aspect 1 (Environmental Sounds) bundled audio asset paths.
//
// [aspect1EnvironmentalSoundPaths] lists the five sounds bundled in `assets/`
// and played via the existing `AudioRepository.play(String assetPath)`. These
// are always available, including offline, and form the Sound Recognition
// activity's offline-first core set.
//
// Layer boundary: this map is consumed only from within the repository layer.
// No ViewModel or View imports this file directly.
//
// Online streaming set — deferred to the wire-up follow-up issue:
// an extended online set (farmyard animals + wind/thunder/ocean) is planned
// to be streamed from Pixabay's CDN via `just_audio.setUrl()`. That URL map
// is intentionally not committed here because every entry must be sourced
// from Pixabay's download button and verified to stream before commit
// (per the issue's acceptance criteria), and the implementer's sandbox
// cannot reach Pixabay to do so. The follow-up wire-up issue will add:
// - `AudioService.playUrl(String url)`
// - `JustAudioService` calling `_player.setUrl(url)` then `_player.play()`
// - `AudioRepository.playUrl(String url)` passthrough
// - the verified `aspect1OnlineSoundUrls` map alongside these changes.

const Map<String, String> aspect1EnvironmentalSoundPaths = {
  'rain': 'assets/sounds/aspect1/rain.mp3',
  'traffic': 'assets/sounds/aspect1/traffic.mp3',
  'birds': 'assets/sounds/aspect1/birds.mp3',
  'bell': 'assets/sounds/aspect1/bell.mp3',
  'dog': 'assets/sounds/aspect1/dog.mp3',
};
