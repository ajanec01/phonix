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
cannot drift apart as Aspects 5–7 land.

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
  needs at least 3 seconds of audio. So the four hits were matched on the RMS
  of their loudest 20 ms window — 20 ms window, 1 ms hop, measured on the
  encoded MP3 after decoding it to mono. Every level quoted below is that one
  measure. The shared target is the loudest level all four can hold with no
  true peak above −1.5 dBFS, which the knee pat's 14 dB crest caps at
  −16.0 dBFS; as encoded the four land at −16.3 (`clap`), −16.5 (`stamp`),
  −16.3 (`pat`) and −16.4 dBFS (`click`) — a 0.2 dB spread — with the highest
  sample peak at −2.4 dBFS and the highest true peak at −2.3 dBFS. That keeps
  a *clap, stamp, clap* pattern even.
  It also puts the set about 1.8 dB below the quietest Aspect 1 or 2 clip
  (−14.6 dBFS on the same measure). That is the −1.5 dBFS ceiling meeting a
  sharp transient, not a judgement about how loud body percussion should be:
  a knee pat spends far more of its level on a 1 ms attack than a bird call
  does, so matching the 20 ms body of the hit leaves its peak the constraint.
  `aspect3_sounds_test.dart` asserts the target, the spread and the peak
  ceiling against the bundled files, so these figures cannot drift from them.
- **Aspect 4** — trimmed to the one spoken word. The cut starts 30 ms before
  the word's onset and ends 60 ms after its last audio 35 dB below the clip's
  loudest 20 ms window, so a leading fricative or a final stop is not clipped;
  the fade-in is half the silence ahead of the word (6–15 ms), so it is over
  before the word starts, and the 40 ms fade-out sits inside the trailing pad.
  Integrated loudness is unusable for the same reason as Aspect 3 — every clip
  is under 1.1 s — and Aspect 3's 20 ms measure is phoneme-dependent on
  speech: it lands on the plosive burst of "two" and on the vowel of "star",
  so matching on it would leave words of different shapes sounding uneven. The
  eight words are therefore matched on the RMS of their loudest **300 ms**
  window, which covers the whole voiced core of a single-syllable word,
  measured on the encoded MP3 after decoding it to mono. All eight land at
  −17.5 dBFS on that measure (within 0.02 dB), the loudest sample peak is
  −3.2 dBFS, and on Aspect 3's 20 ms measure they span −12.7 to −15.5 dBFS —
  which puts the set within about a decibel of both the quietest Aspect 1 or 2
  clip (−14.6 dBFS) and the Aspect 3 hits (−16.4 dBFS), so a word is neither
  louder nor quieter than the rest of the app. `aspect4_sounds_test.dart`
  asserts the target, the 0.5 dB spread, the peak ceiling and the one-word
  shape against the bundled files.

  The Aspect 4 source audio is the Freesound API's 128 kbps hq MP3 preview of
  each sound, which is the audio token authentication exposes; the uploaded
  originals are WAV. Re-encoding a preview at 128 kbps codes the clip twice,
  which matters less for a 0.8 s spoken word than for music, but whoever
  ear-checks these should listen for coding artefacts as well as for the word.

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
`pat` is 7.36–7.69 s of a 22.9 s recording of a rhythm tapped out on knees.
That recording holds 56 taps reaching a quarter of its peak, and none of them
is in silence; the one at 7.42 s is the cleanest, with the previous tap 0.60 s
earlier (6.82 s) and the next 0.46 s later (7.88 s), and the 60 ms before it at
or below −46 dBFS.

**The window is deliberately shorter than the gap to the next tap.** Between the
two there is a low-level event at 7.73 s, 21 dB below the tap — audible or not,
it is a second attack rather than the first one still ringing, and it sat in the
clip as first cut. The tap's own decay is 46 dB down by 7.60 s, so cutting the
window at 7.69 s (0.33 s, with a 30 ms fade-out) drops that event and nothing
else. Whoever ear-checks `pat` should listen for a faint second tick after the
hit and reject the clip if one is there.

A clip that holds two hits would make every beat in a pattern land as two, so
`aspect3_sounds_test.dart` measures the shipped files and fails a clip that
contains a second burst reaching a quarter of its own peak, **or** that rises
back to within 28 dB of its own peak once the first hit has decayed. The second
assertion is the one that catches an attack as quiet as the 7.73 s event: the
four shipped clips measure 33–35 dB, and the two knee-pat cuts that held a
second attack measured 9.5 and 21.1 dB. Those guards are on the files, not on
this paragraph.

## Phase 1 — Aspect 4: rhyming pairs

Used by the Letters and Sounds Aspect 4 (Rhythm and Rhyme) activity *Rhyming
Pairs*, where the child matches pairs of picture cards whose words rhyme. Every
clip is one adult voice saying one word, so these are spoken-word recordings
rather than sound effects. Keys are composite — `<family>family_<word>` — so a
family's two words share a key prefix while the map stays flat.

| Key | Sound | Freesound ID | Author | Sound URL | Licence | Ear-checked |
|---|---|---|---|---|---|---|
| `carfamily_car` | car.wav | 109869 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109869/ | Attribution | pending |
| `carfamily_star` | star.wav | 109919 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109919/ | Attribution | pending |
| `dogfamily_dog` | dog.wav | 109872 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109872/ | Attribution | pending |
| `dogfamily_frog` | frog.wav | 109879 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109879/ | Attribution | pending |
| `rainfamily_rain` | rain.wav | 109915 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109915/ | Attribution | pending |
| `rainfamily_train` | train.wav | 109922 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109922/ | Attribution | pending |
| `shoefamily_shoe` | Shoe (f).wav | 196543 | margo_heston | https://freesound.org/people/margo_heston/sounds/196543/ | Attribution | pending |
| `shoefamily_two` | Two (f).wav | 197016 | margo_heston | https://freesound.org/people/margo_heston/sounds/197016/ | Attribution | pending |

Cut windows, against each source preview: `carfamily_car` 0.000–0.811 s,
`carfamily_star` 0.082–1.118 s, `dogfamily_dog` 0.000–0.723 s,
`dogfamily_frog` 0.052–1.095 s, `rainfamily_rain` 0.017–0.841 s,
`rainfamily_train` 0.030–0.913 s, `shoefamily_shoe` 0.120–0.985 s,
`shoefamily_two` 0.150–0.786 s. `car` and `dog` start at the head of their
source file, which already begins about 12 ms before the word, so their
fade-ins are 6 and 7 ms rather than 15.

### Why all eight Aspect 4 clips are Attribution, not CC0

`CLAUDE.md` requires CC0 to be searched first for every sound, and it was, for
every word of every candidate family. **Freesound holds no isolated
spoken-noun recording under CC0.** Searching
`license:"Creative Commons 0" avg_rating:[3 TO *]` for a rhyme word returns
sound effects of the thing (a meow for "cat", rainfall for "rain", a shoe
squeak for "shoe") and vocal interjections (gasps, laughs, "yay") that are not
words; the widest CC0 voice library on the site, Reitanna's 1,146 clips, is
interjections throughout. The only isolated English noun recordings on
Freesound are two Attribution 4.0 sets:

- **tim.kahn's 78-word alphabet pack** (pack 6960) — one American adult female
  voice, purpose-recorded "for each letter of the alphabet", AT4021 microphone
  into an MP105 preamp and an Apogee Duet.
- **margo_heston's auditory-training sets** (packs 12505 words and 12534
  numbers) — male and female versions of each word, Shure SM57.

Two consequences, both deliberate and both open to being overruled:

1. **Two speakers, unevenly split.** Within a single voice, tim.kahn's pack
   carries exactly three rhyme families whose words are both concrete picture
   cards: car/star, dog/frog and rain/train. No fourth exists — the pack holds
   one word per letter, so a second rhyming partner is usually absent. The
   fourth family, shoe/two, is margo_heston's female voice. Six clips are
   therefore one speaker and two are another, which means a child could pair
   shoe/two by voice alone without hearing the rhyme. Balancing the set
   two-and-two is possible (margo_heston also has light/white) but costs a
   concrete picture card, and single-voice is not possible at four families
   from any source on Freesound.
2. **The `avg_rating:[3 TO *]` filter cannot select a rhyme pair.** `shoe`
   (3.0 from 2 raters), `two` (5.0/4), `car` (5.0/1) and `train` (5.0/1) clear
   it; `star` and `frog` are unrated, `dog` averages 2.8/4 and `rain` 1.0/2,
   and no rhyme pair exists on Freesound whose *both* words clear the filter.
   tim.kahn's words are mostly unrated, and the low ratings they do carry read
   as listeners who searched for a sound effect and found a voice. The filter
   stands in for provenance — `CLAUDE.md` prefers "established sounds with a
   real uploader over unrated ones with no provenance" — and a described,
   purpose-recorded pack by a long-established uploader is that provenance, so
   the four unrated-or-low-rated clips were taken from inside it rather than
   from an anonymous one-off upload. Flagged here and in the pull request
   rather than quietly widened.

## Clips requiring in-app attribution (CC-BY)

The eight Aspect 4 spoken words are Creative Commons **Attribution** 4.0:

| Key | Author | Licence | Link |
|---|---|---|---|
| `carfamily_car` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109869/ |
| `carfamily_star` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109919/ |
| `dogfamily_dog` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109872/ |
| `dogfamily_frog` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109879/ |
| `rainfamily_rain` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109915/ |
| `rainfamily_train` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109922/ |
| `shoefamily_shoe` | margo_heston | Attribution | https://freesound.org/people/margo_heston/sounds/196543/ |
| `shoefamily_two` | margo_heston | Attribution | https://freesound.org/people/margo_heston/sounds/197016/ |

**This file does not discharge that obligation, and the Aspect 4 audio must
not ship until the app's own credits screen does.** Creative Commons requires
the credit to reach the people the work is distributed to — app users, not
only whoever reads this repository — so each row above has to appear on an
in-app credits screen listing the sound name, author, licence and a link
(`CLAUDE.md` → Audio licensing). That screen is the next unchecked item on the
Phase 1 epic; until it exists, bundling these clips is preparation, not
shipping.

Every Aspects 1, 2 and 3 clip remains Creative Commons 0, so no attribution is
outstanding for those three aspects and the credits screen does not block
them.

Any future `Attribution` clip must be added to the table above as well as to
the credits screen before it ships.
