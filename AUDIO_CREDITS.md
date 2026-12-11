# Audio credits

Provenance for every audio clip bundled in Phonix. Required by
`CLAUDE.md` → Audio licensing: **every** bundled clip is recorded here,
including Creative Commons 0 ones, which need no attribution but are listed
anyway so provenance is provable rather than assumed.

All clips are sourced from the [Freesound API](https://freesound.org/apiv2/).
The accepted licences are `Creative Commons 0` and `Attribution`;
`Attribution NonCommercial` and anything else are rejected.
The tests under `test/features/learn/data/repository/` assert that every bundled
sound has a row here, that every row's licence is an accepted one, and that no
row here is credited to a sound that is not bundled, so the bundle and this file
cannot drift apart as Aspects 4–7 land.

## Ear-check

An agent cannot listen to audio, so "recognisably the named sound" is a human
gate (`CLAUDE.md` → Audio licensing). Every row starts as `pending`. Before a
clip ships, a person listens to it and replaces `pending` with the date
(`YYYY-MM-DD`). A clip that fails the listen is re-sourced, not kept.

## How these clips were modified

Every clip was trimmed, downmixed to mono, level-matched, faded in and out to
avoid an edit click, and encoded as a 128 kbps 44.1 kHz MP3.

- **Aspects 1 and 2** — trimmed to a 2–5 second excerpt and normalised to
  −16 LUFS (true peak ≤ −1.5 dBFS).
- **Aspect 3** — trimmed to a single body-percussion hit under a second.
  EBU R 128 integrated loudness is not a useful target for a clip that short:
  its 400 ms blocks mostly measure the silence around the hit, and `loudnorm`
  needs at least 3 seconds of audio. So the four hits were matched on the
  loudest 20 ms of the hit itself, at the loudest level all four can share
  without any of them breaching a −1.5 dBFS true peak (−13.7 dBFS; every clip
  landed within 0.3 dB of it). That keeps a *clap, stamp, clap* pattern even,
  and sits inside the range of the Aspect 1 and 2 clips.

Per `CLAUDE.md` → Audio licensing, **modification does not remove a licence
obligation or make a clip ours.** Creative Commons 0 still forbids claiming
authorship of a sound, so the authors below are credited as the creators of the
recordings these excerpts come from.

Each MP3 also carries its author, licence, Freesound id and sound URL in its own
ID3 tags, so a file separated from this table can still be traced back.

## Phase 1 — Aspect 1: environmental sounds

| Key | Sound | Freesound ID | Author | Sound URL | Licence | Ear-checked |
|---|---|---|---|---|---|---|
| `rain` | Recorded_Rain_2.mp3 | 456419 | JDEzekude | https://freesound.org/people/JDEzekude/sounds/456419/ | Creative Commons 0 | pending |
| `traffic` | Autobahn Bridge | 861359 | qubodup | https://freesound.org/people/qubodup/sounds/861359/ | Creative Commons 0 | pending |
| `birds` | Birds chirping in spring season | 532192 | mcmikai | https://freesound.org/people/mcmikai/sounds/532192/ | Creative Commons 0 | pending |
| `bell` | Old Church Bell (no noise) | 633208 | igroglaz | https://freesound.org/people/igroglaz/sounds/633208/ | Creative Commons 0 | pending |
| `dog` | Dog - Bark 1 | 737885 | Vrymaa | https://freesound.org/people/Vrymaa/sounds/737885/ | Creative Commons 0 | pending |

## Phase 1 — Aspect 1: farmyard animals

Used by the Letters and Sounds "Describe and find it" activity.

| Key | Sound | Freesound ID | Author | Sound URL | Licence | Ear-checked |
|---|---|---|---|---|---|---|
| `cow` | Moo 1 - Moo Moo the Cow | 700378 | manofham | https://freesound.org/people/manofham/sounds/700378/ | Creative Commons 0 | pending |
| `cat` | Animal - Cat Meow | 756236 | Vrymaa | https://freesound.org/people/Vrymaa/sounds/756236/ | Creative Commons 0 | pending |
| `duck` | Duck Quack | 365133 | gibarroule | https://freesound.org/people/gibarroule/sounds/365133/ | Creative Commons 0 | pending |
| `horse` | horse.mp3 | 59569 | 3bagbrew | https://freesound.org/people/3bagbrew/sounds/59569/ | Creative Commons 0 | pending |
| `sheep` | Ewe Shetland Sheep Baa | 692900 | satoristudios3 | https://freesound.org/people/satoristudios3/sounds/692900/ | Creative Commons 0 | pending |
| `pig` | Angry Pig Oinking | 352698 | Jofae | https://freesound.org/people/Jofae/sounds/352698/ | Creative Commons 0 | pending |
| `hen` | Chicken clucking | 456803 | Breviceps | https://freesound.org/people/Breviceps/sounds/456803/ | Creative Commons 0 | pending |
| `goat` | Single Goat Bleating 2x | 581240 | Kinoton | https://freesound.org/people/Kinoton/sounds/581240/ | Creative Commons 0 | pending |

## Phase 1 — Aspect 2: instrumental sounds

Used by the Letters and Sounds Aspect 2 "instrument identification" activity.
Every clip is one instrument played on its own.

| Key | Sound | Freesound ID | Author | Sound URL | Licence | Ear-checked |
|---|---|---|---|---|---|---|
| `drum` | Drum Fill 1 (toms, snare, kick, crash, hihats) .wav | 478554 | RutgerMuller | https://freesound.org/people/RutgerMuller/sounds/478554/ | Creative Commons 0 | pending |
| `trumpet` | Clean and Pompous Fanfare Trumpet.mp3 | 413203 | joepayne | https://freesound.org/people/joepayne/sounds/413203/ | Creative Commons 0 | pending |
| `violin` | violin carnatic phrase Am.wav | 429671 | violinsimma | https://freesound.org/people/violinsimma/sounds/429671/ | Creative Commons 0 | pending |
| `piano` | Upright Piano Remeau up close XY - C4 | 794435 | Sadiquecat | https://freesound.org/people/Sadiquecat/sounds/794435/ | Creative Commons 0 | pending |
| `shaker` | Shaker1.wav | 51314 | marvman | https://freesound.org/people/marvman/sounds/51314/ | Creative Commons 0 | pending |

## Phase 1 — Aspect 3: body percussion

Used by the Letters and Sounds Aspect 3 rhythm-copying game, whose patterns are
built from the sounds a child makes with their own body (clap, stamp, knee pat,
finger click). Each clip is one hit, excerpted at the timestamp given below
where the source recording holds more than one.

| Key | Sound | Freesound ID | Author | Sound URL | Licence | Ear-checked |
|---|---|---|---|---|---|---|
| `clap` | clap.wav | 478657 | xUMR | https://freesound.org/people/xUMR/sounds/478657/ | Creative Commons 0 | pending |
| `stamp` | single foot stamp on wooden floor.m4a | 592838 | aebttny | https://freesound.org/people/aebttny/sounds/592838/ | Creative Commons 0 | pending |
| `pat` | knee tapping.wav | 36426 | marvman | https://freesound.org/people/marvman/sounds/36426/ | Creative Commons 0 | pending |
| `click` | Finger Snap | 743671 | qubodup | https://freesound.org/people/qubodup/sounds/743671/ | Creative Commons 0 | pending |

Excerpt points: `clap` 0.00–0.50 s, `stamp` 0.46–1.36 s, `click` 0.15–0.55 s.
`pat` is 19.86–20.28 s of a 22.9 s recording of a rhythm tapped out on knees —
that window is one isolated tap, with 0.29 s of silence before it and the next
tap 0.47 s after it.

## Clips requiring in-app attribution (CC-BY)

Every clip currently bundled — Aspects 1, 2 and 3 alike — is Creative
Commons 0, so **no in-app attribution is outstanding** and the in-app credits
screen is not yet a blocker for shipping Aspect 1, 2 or 3 audio.

Any future `Attribution` clip must be listed in this section *and* credited on
the app's own credits screen — listing sound name, author, licence and link —
before it ships. `AUDIO_CREDITS.md` alone does not discharge a CC-BY
obligation, because Creative Commons requires the credit to reach app users,
not just whoever reads this repository.
