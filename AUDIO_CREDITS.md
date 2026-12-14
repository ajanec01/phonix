# Audio credits

Provenance for every audio clip bundled in Phonix. Required by
`CLAUDE.md` → Audio licensing: **every** bundled clip is recorded here,
including Creative Commons 0 ones, which need no attribution but are listed
anyway so provenance is provable rather than assumed.

All clips are sourced from the [Freesound API](https://freesound.org/apiv2/).
The accepted licences are `Creative Commons 0` and `Attribution`;
`Attribution NonCommercial` and anything else are rejected.
The tests under `test/features/learn/data/repository/` assert that every bundled
sound has a row here, that every row's licence is an accepted one, that no row
here is credited to a sound that is not bundled, and that no audio file is
bundled which no aspect claims, so the bundle and this file cannot drift apart.

Aspects 1–6 are sourced. **Aspect 7 is not, and cannot be from Freesound** — see
*Phase 1 — Aspect 7* below for the search and the reasons.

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
- **Aspect 5** — trimmed and level-matched on exactly Aspect 4's rule, because
  the clips are the same thing: one adult voice saying one word. The cut starts
  30 ms before the word's onset and ends 60 ms after its last audio 35 dB below
  the clip's loudest 20 ms window; the fade-in is half the silence ahead of the
  word (capped at 15 ms) and the 40 ms fade-out sits inside the trailing pad.
  All sixteen are matched to **−17.5 dBFS** on the RMS of their loudest 300 ms
  window — Aspect 4's target and Aspect 4's measure — so a word in Odd One Out
  is no louder than a word in Rhyming Pairs. As encoded they land within
  0.04 dB of each other, the loudest sample peak is −2.85 dBFS
  (`bgroup_butterfly`) and the 4x-oversampled true peak is the same −2.85 dBFS,
  1.35 dB under the −1.5 dBFS ceiling. On Aspect 3's 20 ms measure they span
  −16.51 to −11.99 dBFS, which is Aspect 4's phoneme-dependent spread again
  rather than a difference between the sets. Source audio is the hq MP3
  preview, as for Aspect 4, so the same double-encoding caveat applies.

  **For this set the level match is not only about evenness.** Odd One Out asks
  the child to pick one word out of four by its first sound, so a difference
  that tracks the odd word is a way to answer without listening for the sound.
  One level across all sixteen is what stops loudness being that difference,
  and `aspect5_sounds_test.dart` asserts the target, a 0.5 dB spread and the
  −2 dBFS sample-peak ceiling against the bundled files.

- **Aspect 6** — trimmed to the one vocalisation, on Aspect 4's rule: the cut
  starts 30 ms before the sound's onset and ends 60 ms after its last audio
  25 dB below the clip's loudest 20 ms window, the fade-in is half the silence
  ahead of the sound (capped at 15 ms) and the 40 ms fade-out sits inside the
  trailing pad. Source audio is the hq MP3 preview, as for Aspect 4, so the
  same double-encoding caveat applies.

  **Aspect 6 is the one set that is deliberately not matched to a single
  level.** Half its question *is* the level: a child hearing these is asked
  whether the sound was loud or quiet. Matching all eight — what Aspects 3 and
  4 do — would delete the answer. So there are three targets, and the clips are
  matched within their pair rather than across the set:

  | Pair | Target | As encoded |
  |---|---|---|
  | `loud_*` | −14.0 dBFS | −14.02, −14.01 |
  | `high_*`, `low_*` | −22.0 dBFS | −21.95, −22.04, −22.00, −22.00 |
  | `quiet_*` | −30.0 dBFS | −30.02, −29.98 |

  The loud pair therefore sits 16 dB above the quiet pair, with the two pitch
  pairs 8 dB below the loud one and 8 dB above the quiet one — so neither
  "loud" nor "quiet" is a defensible answer to a high/low question. The
  −14.0 dBFS loud target is about as loud as the pair can go under the
  −1.5 dBFS true-peak ceiling: `loud_shout` spends 11.7 dB of its level on a
  sharp attack, which leaves it the constraint. The highest sample peak in the
  set is −2.36 dBFS (`loud_shout`) and the highest true peak, measured
  4x oversampled, is −2.36 dBFS — 0.9 dB of margin on the ceiling.

  Neither Aspect 3's 20 ms window nor Aspect 4's 300 ms one can measure this
  set evenly: the eight hold between 0.13 s and 1.4 s of actual sound, so a
  fixed window covers a different fraction of each. On these files the 300 ms
  measure lands between 0.3 dB below and 3.7 dB above the sound's own RMS, and
  on the 0.205 s `loud_shout` it cannot be taken at all — the window is longer
  than the clip, so it falls back to the clip's peak — 11.7 dB up, which is
  that clip's crest factor below and the same figure as its attack above. Had
  the four
  pitch clips been matched on the 300 ms window they would sit 3.4 dB apart on
  the sound's own RMS, and 4.7 dB apart had they been matched on the 20 ms one.
  The levels above are therefore the RMS of **the sound's own extent** — the
  run of audio within 25 dB of the clip's loudest 20 ms window — measured on
  the encoded MP3 after decoding it to mono.

  For comparison with the rest of the app, which has no clip this short: on
  Aspect 3's 20 ms measure these files read −8.6 and −8.9 (`loud_*`), −16.3 to
  −21.0 (`high_*`, `low_*`) and −24.1 to −25.0 dBFS (`quiet_*`). That puts the
  pitch pairs within a few decibels of the rest of the app (−14.6 to
  −17.5 dBFS) and the loud and quiet pairs deliberately either side of it.

  Pitch matters as much as level here, so it is recorded and asserted too. The
  `high` clips measure 1103 Hz each and the `low` clips 165 and 149 Hz — a
  ratio of 6.7, or two and three-quarter octaves. The two `quiet` clips are
  unvoiced breath and carry no pitch at all (0% and 10% of their frames read as
  voiced), which is what keeps them out of the high/low question. For the
  record the `loud` pair measures 441 Hz (`loud_cheer`) and 848 Hz
  (`loud_shout`), between the two pitch bands rather than inside either.

  Envelope shape differs across the set as well. Measured as crest factor —
  the loudest sample above the sound's own RMS — the eight read 11.1 and
  11.7 dB (`loud_*`), 15.2 and 22.3 dB (`quiet_*`), 10.3 and 4.6 dB
  (`high_*`) and 10.0 and 10.3 dB (`low_*`). `quiet_hiss`'s 22.3 dB is the
  outlier, and the ear-check note below says what to listen for.

  `aspect6_sounds_test.dart` asserts the following against the bundled files,
  each to its own tolerance: the three level targets (±1 dB), the 0.5 dB
  within-pair spread, the ≥12 dB loud-to-quiet gap, the −2 dBFS sample peak
  ceiling, the pitch bands (≥900 Hz, ≤250 Hz, ≥4x apart), and the per-clip
  pitch, voiced-fraction, ratio and crest figures quoted above (±1% of each
  pitch, ±0.05 on the ratio, ±0.5 dB on each crest). Those tolerances are what
  the figures are pinned to, which is not always the precision they are quoted
  at: the levels table's "As encoded" column reads to 0.01 dB but is asserted
  only within 1 dB of its target, so a clip re-levelled to −14.5 dBFS would
  pass while the table still said −14.02. The pitch, ratio and crest figures
  are pinned tightly enough that re-sourcing or re-levelling a clip fails the
  suite until this section is updated with it.

  Two sets of figures in this section are **not** asserted, and are
  measurements for context rather than claims a test defends: the 20 ms and
  300 ms comparisons against Aspects 1–4 above, and the true peak. (The
  11.7 dB 300 ms fallback is pinned, because for a clip shorter than the
  window that measure returns the clip's peak, which makes the figure
  `loud_shout`'s crest factor.) True peak needs oversampling, which this
  project's test helper does not do — it decodes to sample data, so it
  measures sample peak, and the −2 dBFS ceiling it asserts is set 0.5 dB
  under the −1.5 dBFS true-peak ceiling to cover the difference. The
  4x-oversampled figure above was taken out of band with
  `ffmpeg -af aresample=176400,astats`.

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

## Phase 1 — Aspect 5: alliteration groups

Used by the *Odd One Out* activity, where the child hears four words — three
beginning with the same sound, one not — and picks the odd one. Every clip is
one adult voice saying one word, so these are spoken-word recordings rather
than sound effects. Keys are composite — `<phoneme>group_<word>` — so a group's
four words share a key prefix while the map stays flat.

**Odd One Out is the framework's activity applied to a different aspect.**
Letters and Sounds names "Odd one out" under Aspect 4, where the odd word is
the one that does not *rhyme*; what the app's Aspect 5 screen does is run it on
the sound at the *start* of the word, which is Aspect 5's own skill —
"listen to sounds at the beginning of words and hear the differences between
them". So the activity's shape comes from the Aspect 4 pages and its word sets
from the Aspect 5 ones. Looking for "Odd one out" in the Aspect 5 pages will
not find it.

| Key | Sound | Freesound ID | Author | Sound URL | Licence | Ear-checked |
|---|---|---|---|---|---|---|
| `kgroup_cow` | cow.wav | 109870 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109870/ | Attribution | pending |
| `kgroup_key` | key.wav | 109894 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109894/ | Attribution | pending |
| `kgroup_king` | king.wav | 109895 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109895/ | Attribution | pending |
| `kgroup_egg` | egg.wav | 109875 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109875/ | Attribution | pending |
| `lgroup_lion` | lion.wav | 109898 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109898/ | Attribution | pending |
| `lgroup_leaf` | leaf.wav | 109896 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109896/ | Attribution | pending |
| `lgroup_lemon` | lemon.wav | 109897 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109897/ | Attribution | pending |
| `lgroup_fire` | fire.wav | 109877 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109877/ | Attribution | pending |
| `bgroup_bear` | bear.wav | 109865 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109865/ | Attribution | pending |
| `bgroup_boat` | boat.wav | 109866 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109866/ | Attribution | pending |
| `bgroup_butterfly` | butterfly.wav | 109867 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109867/ | Attribution | pending |
| `bgroup_juice` | juice.wav | 109892 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109892/ | Attribution | pending |
| `hgroup_horse` | horse.wav | 109885 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109885/ | Attribution | pending |
| `hgroup_helicopter` | helicopter.wav | 109884 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109884/ | Attribution | pending |
| `hgroup_hammer` | hammer.wav | 109883 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109883/ | Attribution | pending |
| `hgroup_mouse` | mouse.wav | 109900 | tim.kahn | https://freesound.org/people/tim.kahn/sounds/109900/ | Attribution | pending |

The groups, and which word is the odd one out:

| Group | Shares the sound | Odd one out | From the framework |
|---|---|---|---|
| `kgroup` | /k/ — cow, key, king | egg | *cup, cow, candle, car* — "Digging for treasure" |
| `lgroup` | /l/ — lion, leaf, lemon | fire | *a lion, a lizard, a leopard, a llama* — "Bertha goes to the zoo" |
| `bgroup` | /b/ — bear, boat, butterfly | juice | *a big brown bear* — "Tony the Train's busy day"; *banana, bumble bee and bug* — "Silly soup" |
| `hgroup` | /h/ — horse, helicopter, hammer | mouse | — |

Those activities are on pages 36, 37 and 38 of
`docs/Letters_and_Sounds_-_DFES-00281-2007.pdf` as a PDF reader counts them;
the page numbers printed on the pages themselves run four or five lower.

Cut windows, against each source preview: `kgroup_cow` 0.000–0.796 s,
`kgroup_key` 0.085–0.862 s, `kgroup_king` 0.013–0.765 s, `kgroup_egg`
0.000–0.725 s, `lgroup_lion` 0.000–1.010 s, `lgroup_leaf` 0.000–0.814 s,
`lgroup_lemon` 0.000–0.931 s, `lgroup_fire` 0.050–1.083 s, `bgroup_bear`
0.036–0.737 s, `bgroup_boat` 0.016–0.648 s, `bgroup_butterfly` 0.015–1.035 s,
`bgroup_juice` 0.000–0.888 s, `hgroup_horse` 0.036–0.905 s,
`hgroup_helicopter` 0.058–1.278 s, `hgroup_hammer` 0.059–0.886 s,
`hgroup_mouse` 0.003–1.037 s. Six clips start at the head of their source file,
which already begins at or close to the word, so their fade-ins are shorter
than 15 ms: `kgroup_cow` 12.5, `kgroup_egg` 8, `lgroup_leaf` 9,
`lgroup_lemon` 14, `bgroup_juice` 6.5 and `lgroup_lion` a single sample.
`lgroup_lion` is the only clip where that leaves anything to hide, and its
first 3 ms sits 37.9 dB below the clip's own level, where the other fifteen are
54.7–66.5 dB down.

### Why these four groups, and these four odd words

Three of the sixteen words come straight from the framework's own alliterative
material (`cow`, `lion`, `bear`); the rest fill in around them, and they have
to. The framework's three same-initial-sound sets name thirteen distinct words
— *cup, cow, candle, car*; *lion, lizard, leopard, llama, lobster*; *cat, cap,
cup, cot, comb* — and only four of the thirteen exist as an isolated
spoken-noun recording anywhere on Freesound: `cow`, `car` and `lion` in
tim.kahn's voice, and `comb` in margo_heston's. Of those four, `car` is already
bundled as Aspect 4's `carfamily_car` and bundling one recording twice is a
waste this file's tests now forbid, and `comb` is the second speaker, which
would break the one-voice rule this set depends on (see 4 below). `cow` and
`lion` are what is left.

So the framework's **initial sounds** are kept and the words around them
replaced, which is what Aspect 5 actually teaches: /k/ and /l/ are two of the
four groups, and each still holds three picturable nouns beginning with that
sound.

Every one of the sixteen is a concrete, picturable noun, because epic Milestone
1.5 needs a matching image for each.

The odd words were chosen under four constraints, not just "a different sound":

1. **Not a confusable pair with the group's sound.** /b/–/d/, /r/–/l/, /m/–/n/,
   /k/–/g/, /s/–/ʃ/ and /f/–/θ/ are the contrasts a four-year-old gets wrong
   because they are genuinely close, so none of them is used as the difference
   the activity turns on. The four pairs here are /k/ against a vowel, /l/
   against /f/, /b/ against /dʒ/ and /h/ against /m/.
2. **The odd word must not contain the group's sound anywhere.** This ruled out
   `zebra` and `rabbit` as the /b/ group's odd word — both hold a /b/ in the
   middle, and a child still learning to isolate the *first* sound of a word
   can hear it.
3. **The odd word must not be the long one or the short one.** Spoken for, and
   the three words that share the group's sound either side of it:
   `kgroup` key 0.519 s < **egg 0.544 s** < king 0.569 s < cow 0.584 s;
   `lgroup` leaf 0.659 s < **fire 0.718 s** < lemon 0.748 s < lion 0.813 s;
   `bgroup` boat 0.474 s < bear 0.529 s < **juice 0.758 s** < butterfly 0.838 s;
   `hgroup` hammer 0.614 s < horse 0.713 s < **mouse 0.873 s** <
   helicopter 1.003 s. `aspect5_sounds_test.dart` asserts this on the bundled
   files, measuring how long the word is actually spoken for. Two clips are
   marginally outside their group's range of *file* lengths —
   `kgroup_egg` is 28 ms shorter than the shortest of its group and
   `lgroup_fire` 23 ms longer than the longest of its — but a file length is
   the word plus a fixed pad of silence, so what differs there is inaudible.
4. **One voice, with no exception for the odd word.** All sixteen are the same
   speaker from one pack, so no group changes voice on the word that is the
   answer. Aspect 4 could not manage this across four rhyme families and says
   so; for Odd One Out it is not a nicety, because a voice change *is* the
   answer. It is also why no clip here was taken from margo_heston's sets,
   which supply Aspect 4's fourth family.

One rejected candidate is worth recording, because it was rejected by a
measurement rather than by judgement. `fork` was the /b/ group's first odd
word, and its cut read as **two** words rather than one. That is not a defect
in the cut: "fork" ends in a 170 ms stop closure before its /k/ release, and
170 ms is longer than the 150 ms gap the one-word guard treats as a word
boundary, so a single word measures as two. The word was replaced rather than
the guard loosened — loosening it would weaken the same check on Aspect 4's
eight clips and on every spoken-word clip the app bundles later.

### Why all sixteen Aspect 5 clips are Attribution, not CC0

`CLAUDE.md` requires CC0 to be searched first for every sound, and it was: a
`license:"Creative Commons 0" avg_rating:[3 TO *]` search was run for each of
the sixteen words before the `license:"Attribution"` one, as two sequential
queries. **The CC0 result is the same as Aspect 4's, now confirmed over a
second, larger set of words.** Every CC0 hit is a sound effect of the thing
rather than anyone saying it: a moo for "cow", keys jingling for "key",
hammering for "hammer", a lion's roar for "lion", a lemon being squeezed for
"lemon". Two further probes found nothing either — `tag:speech`, `tag:voice`,
`tag:spoken-word` and `tag:word` under CC0 for these words return 0–2 hits,
none of them the word, and searching the site's largest CC0 voice library
(Reitanna's 1,146 clips) for all sixteen words returns nothing at all for
twelve of them, and for the other four eggshells *cracking* ("egg"), mouse
*clicks* ("mouse"), a cat's meow ("lion") and an animal-noise imitation
("cow") — no spoken noun among them. Freesound's only isolated English noun recordings
remain the two Attribution 4.0 sets named under Aspect 4.

So all sixteen come from **tim.kahn's 78-word alphabet pack** (pack 6960), one
American adult female voice, purpose-recorded "for each letter of the
alphabet". Two things follow:

- **The whole set is one voice, which Aspect 4's is not.** That is the right
  way round: Aspect 4 wanted eight words in four rhyming pairs and the pack
  holds one word per letter, so a fourth pair had to come from elsewhere;
  Aspect 5 wants sixteen words grouped by *initial* sound, which is exactly how
  an alphabet pack is organised. Nothing about Aspect 5 is split across
  speakers.
- **`avg_rating:[3 TO *]` again did not do the selecting.** Six of the sixteen
  (`key`, `lemon`, `horse`, `helicopter`, `hammer`, `mouse`) are unrated and
  would be excluded by the filter as written; the other ten carry 3.0–5.0 from
  1–5 raters, and all sixteen have 108–468 downloads. As under Aspect 4, they
  were taken from inside a described, purpose-recorded pack by a long-
  established uploader, which is the provenance `CLAUDE.md` asks for, rather
  than from an anonymous one-off upload. Flagged here and in the pull request
  rather than quietly widened. (See also the Aspect 6 note below: the filter
  indexes a 0–10 scale, so it is weaker than it looks in either direction.)

## Phase 1 — Aspect 6: voice sounds

Used by the Letters and Sounds Aspect 6 (Voice Sounds) activity, where the child
hears a vocal sound and taps the feature it has: loud, quiet, high or low. Every
clip is a non-lexical vocalisation rather than a spoken word, which is what the
framework models — *hiss like a snake – ssssss*, *keep everyone quiet –
shshshsh*, a squeal, a hum — so no clip holds a word a child could read off
instead of listening. Keys are composite — `<feature>_<sound>` — so a feature's
two clips share a key prefix while the map stays flat.

| Key | Sound | Freesound ID | Author | Sound URL | Licence | Ear-checked |
|---|---|---|---|---|---|---|
| `loud_cheer` | Joyful - Wouhouh | 801291 | Sadiquecat | https://freesound.org/people/Sadiquecat/sounds/801291/ | Creative Commons 0 | pending |
| `loud_shout` | HAH SHARP 1.WAV | 345078 | metrostock99 | https://freesound.org/people/metrostock99/sounds/345078/ | Creative Commons 0 | pending |
| `quiet_shush` | Shush! | 151224 | OwlStorm | https://freesound.org/people/OwlStorm/sounds/151224/ | Creative Commons 0 | pending |
| `quiet_hiss` | hiss2.wav | 343927 | Reitanna | https://freesound.org/people/Reitanna/sounds/343927/ | Creative Commons 0 | pending |
| `high_squeal` | squeal squeak thing.wav | 343972 | Reitanna | https://freesound.org/people/Reitanna/sounds/343972/ | Creative Commons 0 | pending |
| `high_squeak` | ear shattering squeak1.wav | 344063 | Reitanna | https://freesound.org/people/Reitanna/sounds/344063/ | Creative Commons 0 | pending |
| `low_hum` | Voice Male humming - Thinking | 469603 | bolkmar | https://freesound.org/people/bolkmar/sounds/469603/ | Creative Commons 0 | pending |
| `low_murmur` | Voice Male humming - Doubting | 469605 | bolkmar | https://freesound.org/people/bolkmar/sounds/469605/ | Creative Commons 0 | pending |

Cut windows, against each source preview: `loud_cheer` 0.000–0.654 s,
`loud_shout` 0.000–0.205 s, `quiet_shush` 0.030–0.399 s, `quiet_hiss`
0.000–0.639 s, `high_squeal` 0.025–0.430 s, `high_squeak` 0.010–0.484 s,
`low_hum` 0.130–1.631 s, `low_murmur` 0.000–1.013 s. `loud_cheer`, `loud_shout`
and `quiet_hiss` begin at the head of their source file, which already starts at
or within 15 ms of the sound, so their fade-ins are shorter than 15 ms —
`loud_cheer`'s is a single sample. Nothing is faded away there because there is
no edit to hide: each of those clips' first 3 ms sits at least 32 dB below the
clip's own level.

**Every clip is Creative Commons 0, so the in-app credits screen does not block
Aspect 6.** The CC0 pool holds the sounds this aspect needs, which is the
opposite of the Aspect 4 result above: Aspect 4 wanted isolated spoken nouns and
Freesound has none under CC0, while Aspect 6 wants non-lexical vocalisations,
which is most of what the site's large CC0 voice libraries contain. Searching
`license:"Creative Commons 0" avg_rating:[3 TO *]` for shush, hiss, squeal,
humming, woohoo and shout returned a usable candidate for every feature, so the
`"Attribution"` search was never needed and was not run as a fallback for any of
these eight.

Five further notes for whoever ear-checks these, and for review:

- **`avg_rating:[3 TO *]` is a weaker filter than it looks.** Freesound indexes
  `avg_rating` on a 0–10 scale, not the 0–5 the API returns, so the filter
  `CLAUDE.md` prescribes admits anything from 1.5 stars up — verified by
  re-running one search at `[3 TO *]`, `[6 TO *]` and `[9 TO *]` and watching
  which clips dropped out. It was used as prescribed, but it did not do the
  selecting: the eight chosen clips carry 3.9–5.0 stars from 4–51 raters and
  161–5158 downloads each. This also means the Aspect 4 note above, which reads
  the filter as a 3-stars-out-of-5 gate, overstates what it excluded.
- **`quiet_hiss` has three transients in it — listen for clicks.** A steady
  fricative should have an even envelope, and this one does not: on a 20 ms
  window it spikes to −7.7 dBFS at 0.20 s, −11.2 at 0.30 s and −11.5 at
  0.38 s, where the rest of the clip peaks −14 to −19 dBFS. That is a crest of
  22.3 dB against its own level, where the other seven clips run 4.6–15.2 dB.
  The same spikes are in the source preview at the same times, so they are the
  recording's character rather than something the trim or the re-level
  introduced — but an agent cannot tell a breath catch from a mouth click or a
  decode artefact, and only one of those is acceptable in a clip a child hears
  on repeat. **If they read as clicks, re-source the clip rather than keep
  it**; editing the spikes out would be a third pass over already
  double-encoded audio.
- **Provenance is thinnest on `high_squeak`** (5.0 stars, but from only 4 raters
  and 161 downloads). It was taken from inside Reitanna's 1,146-clip CC0 vocal
  library — a long-established uploader whose pack is the reason this aspect
  could be sourced under CC0 at all — rather than from an anonymous one-off
  upload, which is the provenance `CLAUDE.md` asks for.
- **`loud_shout` is the one clip whose pitch is near the high band.** It
  measures 848 Hz against the `high` pair's 1103 Hz — a ratio of 1.3, where the
  high-to-low ratio is 6.7 — because a sharp "hah!" is shouted at a raised
  pitch. It is not asserted against a band, and the activity asks for one
  feature rather than all four, but a child could reasonably hear it as high as
  well as loud. `loud_cheer`, at 441 Hz, sits between the two bands. If the
  ear-check finds this confusing in practice, the fix is to re-source
  `loud_shout` lower rather than to re-level it.
- **Two source names describe the source, not the shipped clip.** `high_squeak`
  is uploaded as "ear shattering squeak1" and `loud_shout` peaks at −0.24 dBFS
  in its source; both were re-levelled to this set's targets, so neither ships
  at the loudness its name suggests. The ear-check should judge the clip as
  bundled.

## Phase 1 — Aspect 7: oral blending and segmenting

**Nothing is bundled for Aspect 7, and no `aspect7SoundPaths` map exists.**
Freesound cannot supply isolated-phoneme audio under a licence `CLAUDE.md`
accepts, and the one synthesiser that could be bundled and tested cannot either.
This section is the record of that search so it is not repeated blindly; the
Phase 1 epic's Aspect 7 item stays unticked.

Aspect 7 is the one Phase 1 aspect whose clips are not sounds or words but
*parts* of words. The Oral Blending activity plays a word's phonemes one at a
time and then the whole word — the framework's "Which one?" game, where the
sound-talking toy "sound-talks the word, leaving a short gap between each
sound" (p.43 as printed). That makes an isolated phoneme the unit, and a
phoneme is not a Freesound category.

### What the framework requires of a phoneme clip

Three rules, all from the Aspect 7 pages, and each one of them is a hard reject
rather than a preference:

- **Single-syllable words only** (p.42): *Use only single-syllable words for
  oral blending.*
- **No adjacent consonants** (p.45): *Avoid using words with adjacent
  consonants (e.g. 'sp' as in 'spoon')*.
- **No trailing 'uh'** (p.45): *It is very important to enunciate the phonemes
  very clearly and not to add an 'uh' to some (e.g. 'ssssssss' and not 'suh',
  'mmmmmmmm' and not 'muh').*

The third is what the search turns on. A letter *name* ("ess", "pee") and a
consonant-plus-vowel syllable ("suh", "puh") are both the wrong unit, and both
are what Freesound actually holds.

### The words and phonemes searched

The framework's own three-phoneme candidates (p.43): *leaf, sheep, soap, fish,
sock, bus*. Between them they need twelve distinct phonemes, and every one was
searched — CC0 first, then `Attribution`, as two sequential queries per
`CLAUDE.md` → Audio licensing:

| Phoneme | Needed by | CC0 result | `Attribution` result |
|---|---|---|---|
| /l/ | leaf | `[la ala]` only (see below) | none |
| /ee/ | leaf, sheep | clean vowel `[i]` | none |
| /f/ | leaf | `[fa afa]` only | none |
| /sh/ | sheep, fish | `[ʃa aʃa]` only | shushes, not /ʃ/ |
| /p/ | sheep, soap | `[pa apa]` only | none |
| /s/ | soap, sock, bus | `[sa asa]` only | none |
| /oa/ | soap | **nothing at all** — no /əʊ/ clip exists | none |
| /i/ | fish | clean vowel `[ɪ]` | none |
| /o/ | sock | clean vowel `[ɒ]` | none |
| /k/ | sock | `[ka aka]` only | aspirated `kh`, Indian-accent |
| /b/ | bus | `[ba aba]` only | none |
| /u/ | bus | clean vowel `[ʌ]` | none |

So **four** of the twelve are available as clean, isolated sounds, and all four
are **vowels**. Not one consonant is, and the fifth vowel, the /əʊ/ of *soap*,
is missing too: the CC0 library records cardinal monophthongs and no diphthong
at all. A three-phoneme word needs at least two consonants, so none of the six
candidate words can be assembled — against an acceptance criterion that asks
for four.

### Every source considered, and why each was rejected

Searched by tag (`tag:phoneme`, `tag:phonemes`, `tag:phonics`, `tag:phonetic`,
`tag:pronunciation`) as well as by the twelve phonemes above, in both the
sound-talk spelling the framework uses (`Ss`, `Shh`, `Ff`) and the "suh"
spelling it forbids (`puh`, `kuh`, `buh`). That turned up seven candidate
sources and no eighth.

**1. `ipapronunciations` — 111 clips, all CC0. The only real phoneme library on
Freesound, and the reason this is a close call rather than an obvious no.**
One speaker, an IPA chart recorded symbol by symbol. The 111 are spread over
seven packs, and two of them hold everything relevant here: **pack 35567 "IPA
Vowels", 28 clips**, and **pack 35572 "IPA Pulmonic Consonants", 59 clips**. The
vowel pack is the right unit — each clip is titled as a single vowel, with no
syllable around it. Four of its 28 are vowels a candidate word needs (`[i]` 640316, `[ɪ]` 640328,
`[ɒ]` 640338, `[ʌ]` 640330), and those four were decoded and measured: one
speech segment each, 0.44–0.62 s long (table below). The other 24 were not
measured, so nothing is claimed about them beyond their titles — but all 28 are
named as monophthongs and the pack holds no diphthong at all, so *soap*'s
/əʊ/ has nothing to draw on. `[o]` and `[u]` are in the pack too, as cardinal
vowels no candidate word asks for.

The **consonant** pack, though, records each consonant *with the vowel `[a]`
attached* — the uploader's own description of `[s]` is "`[sa asa]`", and of
`[p]` "`[pa apa]`". That is "suh", the one thing p.45 singles out. For the seven
consonants the candidate words need it was confirmed by measurement rather than
taken from the description: decoding those clips and running the repository's
own `detectSpeechSegments` finds **two or three** utterances of 0.4–0.9 s in
each, against **one** of 0.44–0.62 s in each of the four vowel clips. Eleven
clips were measured — the eleven the six words need — and no others:

| Clip | Segments found | Durations |
|---|---|---|
| `[s]` 640416 | 2 | 0.649 s, 0.803 s |
| `[l]` 640383 | 2 | 0.529 s, 0.803 s |
| `[ʃ]` 640390 | 2 | 0.574 s, 0.708 s |
| `[f]` 640374 | 2 | 0.589 s, 0.878 s |
| `[p]` 640411 | 3 | 0.494 s, 0.155 s, 0.449 s |
| `[k]` 640378 | 3 | 0.419 s, 0.135 s, 0.384 s |
| `[b]` 640377 | 3 | 0.703 s, 0.170 s, 0.434 s |
| `[i]` 640316 | 1 | 0.624 s |
| `[ɪ]` 640328 | 1 | 0.609 s |
| `[ɒ]` 640338 | 1 | 0.439 s |
| `[ʌ]` 640330 | 1 | 0.484 s |

A bare /s/ does not last 0.65 s and a bare /p/ does not split into three runs;
the three-segment clips are the plosives, whose intervocalic `[aCa]` pass is cut
in two by the stop closure. The measurement says what the description says.

**Trimming the vowel off was considered and rejected**, because it fails on
three counts rather than one:

- *It cannot work for a plosive at all.* The /p/, /k/ and /b/ of *sheep, soap,
  sock* and *bus* are a burst plus aspiration coarticulated with the following
  vowel; cut it and what is left is either an unrecognisable click or "puh" —
  the forbidden form. Only *leaf* (/l/ /ee/ /f/) and *fish* (/f/ /i/ /sh/) are
  plosive-free, which is two words where four are required.
- *An agent cannot certify the result.* Whether a trimmed fricative still
  carries vowel colour on its tail is an ear judgement, and `CLAUDE.md` makes
  that a human gate. A trailing schwa is a *hard reject* under this issue, not a
  `pending` row — so shipping a cut that might have one is not available even
  provisionally.
- *It would not blend.* These are a phonetician's cardinal vowels and
  `[a]`-context allophones, not the English /iː/ of *leaf* or /ɪ/ of *fish*.
  Three fragments spliced from three separate utterances carry none of the
  coarticulation that makes a sequence of sounds blend into a word a child
  recognises — which is the entire skill the aspect teaches.

**2. `margo_heston` — 43 English phonemes, and exactly the right set. All
`Attribution NonCommercial` 4.0, so all rejected.** This is the near miss worth
recording precisely, because it is the set that would solve Aspect 7 outright:
`Ll`, `Ee`, `Ff`, `Shh`, `Pp`, `Ss`, `Ohh`, `Ih`, `K`, `Uh` and the rest, each
1.2–2.3 s, named in the sound-talk spelling the framework itself uses ("Ss", not
"suh"), by an uploader this repository already draws on for two of Aspect 4's
words. Every one of the 43 is `creativecommons.org/licenses/by-nc/4.0/`.
`CLAUDE.md` rejects NC because Phonix may become paid or ad-supported and NC
audio would force re-sourcing every activity that used it. **The right answer
here is not to relax that rule for one aspect** — it is the rule doing its job,
and the clips are a licence change away rather than a search away.

**3. `tim.kahn` pack 4371 — 26 clips, CC-BY 4.0. Letter names.** One file per
letter, 1.5–2.5 s, same speaker as the Aspect 5 set. The description is
explicit: "my girlfriend saying each letter of the english/american alphabet."
A letter name is a hard reject under this issue, and `a.wav` is "ay", not /a/.

**4. `drummy` 842626 — one 51 s file, CC0.** "Me speaking the letters of the
alphabet plus various other phonemes." Two defects. The alphabet half is letter
names again; and the file is a single unlabelled take — segmenting it at 30 dB
below peak recovers 21 runs, the first of which is 24 s long, so the recitation
runs together and nothing in it can be matched to a named phoneme without
listening. Assigning segment *n* to /ʃ/ would be a guess dressed as provenance.

**5. `saknewton` pack 9700 — 126 clips, CC-BY 3.0. Spanish, and syllables.**
"The phoneme pronuciations for the basic spanish phonemes", and the file names
are `gu`, `gue`, `gui`, `ha` — consonant-plus-vowel again, in the wrong
language.

**6. `DaveSeidel` 806925/806927 — "IPA Consonants" and "IPA Vowels", marked
CC0. Rejected on provenance, not on content.** Both are Morphagene reels —
dozens of splices concatenated into one file for a synthesiser module — and the
uploader's own description says they are "taken from the UCLA Phonetics Lab
Archive […] no licensing or copyright declared". A CC0 mark is not the
uploader's to apply to third-party recordings whose licence they describe as
undeclared. `CLAUDE.md` warns that Freesound disclaims responsibility for
infringing uploads and asks for real provenance; an upload that documents its
own licence gap fails that on its face.

**7. The rest of the `tag:phoneme` pool is mis-tagged.** `batchku` is 131 of the
413 CC0 hits and is "automated segmentation" of "rhythmic nonesense talk" —
nonsense vocal syllables. `MFRIEDBERG27`'s 16 are pages of the children's book
*Roar of A Snore* read aloud. `Fratz` offers "demonic" nonsense syllables
(`baaht`, `bilasz`, `hee`). `TheEnglishRoom`'s 65 CC0 clips are whole English
words — *circle, clear, climb, close, colour, count* — and TTS-generated
("Voice generated with TTSmaker.com"), so synthetic as well as the wrong unit
and the wrong words. `dpsa` has `AspiratedConsonant-kh1`, an Indian-accent
aspirated consonant, i.e. "kuh" by construction. `aj13461`'s "phonetic" tag is
on drum samples; `Trebblofang`'s is on shortwave NATO-alphabet number stations;
`chris_m_language` is a Bristol RP speaker but records whole sentences, mostly
under NC.

### The blended whole word was not the blocker

For completeness: the whole-word half of each key (`<word>_blend`) was closer to
reachable than the phonemes. Of the six candidates only *leaf* exists as an
isolated spoken-word recording anywhere on Freesound — tim.kahn 109896 — and it
is **already bundled**, as Aspect 5's `lgroup_leaf`. The others are absent:
tim.kahn's 78-word pack holds none of *sheep, soap, fish, sock* or *bus*, and a
CC0 search for each returns the sound effect of the thing (a sheep bleating, a
bus engine), the same result Aspects 4 and 5 recorded for every word they tried.

Even granting a whole word, the voices would not match: the phonemes would be
the IPA phonetician and the word tim.kahn's speaker. Oral blending asks a child
to hear three sounds *become* a word, so phonemes and word in two different
voices is not a cosmetic mismatch — the sounds could not have composed the word.
That is the same one-voice constraint Aspect 5 records, applied within a single
item rather than across a group.

### Could a synthesiser do it?

Asked on the pull request, and worth measuring rather than waving away: a
synthesiser fixes the two things Freesound could not. It gives the phonemes and
the whole word in **one voice**, which is the constraint that sinks pairing a
phoneme library with tim.kahn's *leaf*; and it has no catalogue gaps, so
*soap*'s /əʊ/ — absent from the CC0 library altogether — is simply available.
eSpeak NG's UK voice transcribes all six candidates correctly: `lˈiːf ʃˈiːp
sˈəʊp fˈɪʃ sˈɒk bˈʌs`.

So all twelve phonemes and all six words were synthesised and put through this
repository's own measurement — `decodeMonoSamples`, `detectSpeechSegments` and
`estimatePitch` from `audio_envelope_test_helper.dart`, the code that guards the
bundled clips — rather than judged by listening, which an agent cannot do.
**eSpeak NG 1.52.0, voice `en-gb`, phoneme-input mode**, one render per
phoneme:

```
espeak-ng -v en-gb -w s.wav "[[s]]"      # isolated phoneme
espeak-ng -v en-gb -w bus.wav "bus"      # whole word
```

| Phoneme | eSpeak | Speech segments | Peak | Voiced frames |
|---|---|---|---|---|
| /l/ | `l` | 1 × 0.050 s | −19.7 dBFS | 50% |
| /ee/ | `i:` | 1 × 0.200 s | −7.8 dBFS | 76% |
| /f/ | `f` | 1 × 0.110 s | −31.1 dBFS | 0% |
| /sh/ | `S` | 1 × 0.110 s | −15.4 dBFS | 0% |
| /p/ | `p` | 1 × 0.095 s | −25.1 dBFS | 0% |
| /s/ | `s` | 1 × 0.110 s | −19.8 dBFS | 0% |
| /oa/ | `oU` | 1 × 0.241 s | −3.3 dBFS | 92% |
| /i/ | `I` | 1 × 0.160 s | −5.8 dBFS | 88% |
| /o/ | `0` | 1 × 0.170 s | −5.6 dBFS | 83% |
| /k/ | `k` | 1 × 0.060 s | −19.4 dBFS | 11% |
| /b/ | `b` | none | **silent** | 0% |
| /u/ | `V` | 1 × 0.170 s | −3.1 dBFS | 94% |

Three things came out of that, and the second one is fatal.

**The 'uh' rule is satisfiable by construction, which is the good news.** The
voiceless consonants /s/, /ʃ/, /f/ and /p/ render with **0%** of their frames
voiced — no vowel is attached, where every CC0 consonant clip on Freesound is a
`[Ca aCa]` syllable. On the p.45 rule alone, a synthesiser beats the library.

**One of the twelve renders as digital silence.** `[[b]]` produces a file whose
every sample is zero — peak −∞, not one speech segment — and so do `[[d]]` and
`[[g]]`, identically under `en-gb`, `en-gb-x-rp`, `en-gb-x-gbclan` and `en-us`.
A voiced stop in isolation is a closure plus a release, and with nothing
following it eSpeak synthesises the closure alone. `[[ba]]` does produce audio:
"buh", the one form p.45 forbids. Plain text `b` is transcribed `bˈiː`, the
letter name — the same defect as the letter-name packs above. /b/ is *bus*, and
/d/ and /g/ are *dig*, *dog* and much of the rest of the phase's three-phoneme
vocabulary, so this is not a quirk of one candidate word. And the two voiceless
stops that *do* render are 0.060 s (/k/) and 0.095 s (/p/) at 16 to 22 dB below
the vowels — a faint burst, which is this record's predicted "unrecognisable
click" for a trimmed plosive, now measured on a synthesiser instead of argued.

**The rest is cosmetic by comparison.** Every vowel is a flat 96–97 Hz
monotone; levels span 28 dB (−3.1 to −31.1 dBFS), so each clip would need its
own gain, which is routine (see *How these clips were modified*). All six whole
words render as a single speech segment of 0.231–0.361 s — the whole word was
never the blocker here either.

**What this does not settle.** A cloud neural engine was not tested: there is no
API key in this repository, and nothing measured here predicts what a neural
voice does with an out-of-distribution single-phoneme request. Google Cloud TTS
documents `<phoneme>` with IPA; Android's on-device engine does not document it,
so that path is unverified in both directions. Synthesising *on the device* at
runtime is a different route again, and it fails a different gate: the bytes a
child hears would be produced by whatever voice is installed on their phone, so
no person can listen to them before they ship, and `CLAUDE.md` makes
"recognisably the named sound" a human gate.

**Two things would have to change before any of this could ship.** `CLAUDE.md`
→ Audio licensing sources all bundled audio from Freesound and makes "not
silent, looped or **synthetic**" part of the structural check — the CC0
`TheEnglishRoom` clips above were rejected partly for being TTS-generated, so a
synthesised Aspect 7 contradicts the rule as written. And eSpeak NG is
GPL-3.0; whether shipping audio it rendered carries any obligation is a licence
question the current policy does not answer. Both are the user's to decide, not
an agent's to assume.

### What would unblock Aspect 7

Not another Freesound search, and — on the evidence above — not an offline
synthesiser either. The four routes, in the order they are likely to be
acceptable:

1. **Record the phonemes.** A single adult UK voice, 20-odd phonemes plus the
   whole words, enunciated to the p.45 rule. This is what the framework's own
   accompanying DVD supplies and what every commercial phonics app does; it is
   a few hours of recording, not a sourcing problem.
2. **Licence `margo_heston`'s set.** It is the right content by the right kind
   of speaker; only the NC term is in the way, and an uploader can relicense
   their own work if asked.
3. **Drop oral-blending audio from Phase 1** and ship Aspect 7 as a
   practitioner-facing screen without clips.
4. **Synthesise them** — the cheap version of route 1, and the one asked about
   on the pull request. *Could a synthesiser do it?* above measures it: the
   engine that can actually be bundled and tested renders /b/, /d/ and /g/ as
   digital silence, and `CLAUDE.md` rejects synthetic clips outright, so this
   needs a rule change and a different engine before it is even a candidate.

All four are decisions for a person, which is why this issue closes with a
report rather than a map.

## Clips requiring in-app attribution (CC-BY)

The eight Aspect 4 spoken words and the sixteen Aspect 5 ones are Creative
Commons **Attribution** 4.0 — twenty-four rows, from two uploaders:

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
| `kgroup_cow` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109870/ |
| `kgroup_key` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109894/ |
| `kgroup_king` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109895/ |
| `kgroup_egg` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109875/ |
| `lgroup_lion` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109898/ |
| `lgroup_leaf` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109896/ |
| `lgroup_lemon` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109897/ |
| `lgroup_fire` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109877/ |
| `bgroup_bear` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109865/ |
| `bgroup_boat` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109866/ |
| `bgroup_butterfly` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109867/ |
| `bgroup_juice` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109892/ |
| `hgroup_horse` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109885/ |
| `hgroup_helicopter` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109884/ |
| `hgroup_hammer` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109883/ |
| `hgroup_mouse` | tim.kahn | Attribution | https://freesound.org/people/tim.kahn/sounds/109900/ |

**This file does not discharge that obligation, and the Aspect 4 and Aspect 5
audio must not ship until the app's own credits screen does.** Creative
Commons requires the credit to reach the people the work is distributed to —
app users, not only whoever reads this repository — so each row above has to
appear on an in-app credits screen listing the sound name, author, licence and
a link (`CLAUDE.md` → Audio licensing). That screen is the next unchecked item
on the Phase 1 epic; until it exists, bundling these clips is preparation, not
shipping.

Every Aspects 1, 2, 3 and 6 clip remains Creative Commons 0, so no attribution
is outstanding for those four aspects and the credits screen does not block
them. Twenty-two of the twenty-four rows above are tim.kahn's and two are
margo_heston's, so the screen can group them by uploader if it wants to, but
each sound still needs its own name and link.

Any future `Attribution` clip must be added to the table above as well as to
the credits screen before it ships.
