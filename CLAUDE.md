# Phonix — Development Guide

## Architecture

Layered MVVM, following the official Flutter app architecture guide.

### Layers

**View** (`view/`)
StatelessWidget or StatefulWidget. UI rendering only: layout, sizing, conditional display based on state. No business logic. Listens to ViewModel via `ListenableBuilder`.

**ViewModel** (`viewmodel/`)
Extends `ViewModel<S>`. Owns and emits UI state as a `ChangeNotifier` with a cached last value. Triggers use cases or repository calls in response to user actions. No Flutter widget imports.

**Use Case** (`domain/usecase/`)
Single `call()` method. Only add one when the repository response requires transformation before reaching the ViewModel. Omit if repo data maps directly to UI state.

**Repository** (`data/repository/`)
Fetches from one or more services, converts responses to domain models. Abstracts the data source from the rest of the app.

**Service** (`data/service/`)
Raw data access — network, local storage, or static data. No domain knowledge.

**Domain Models** (`domain/model/`)
Plain Dart classes. No Flutter imports.

### ViewModel base class

Lives at `lib/core/viewmodel/view_model.dart`.

```dart
import 'package:flutter/foundation.dart';

abstract class ViewModel<S> extends ChangeNotifier {
  ViewModel(S initialState) : _state = initialState;

  S _state;
  S get state => _state;

  void emit(S newState) {
    _state = newState;
    notifyListeners();
  }
}
```

### ListenableBuilder pattern in views

`viewModel.state` is always typed — no force-unwrap needed:

```dart
ListenableBuilder(
  listenable: viewModel,
  builder: (context, _) {
    final state = viewModel.state;
    // build UI from state
  },
)
```

### Feature folder structure

```
lib/features/<feature>/
  view/             — screens and widgets
  viewmodel/        — ViewModel subclasses
  domain/
    model/          — domain model classes
    usecase/        — use cases (add only when needed)
  data/
    repository/     — repository classes
    service/        — raw data source classes
```

### Dependency rules

- View → ViewModel only. Never import repos or services directly in a view.
- ViewModel → use cases or repositories. Never import Flutter widgets.
- Repository → services only. Returns domain models, never raw responses.
- Domain models → no Flutter dependencies.

## State management

`ChangeNotifier`-based ViewModel (see above). No Riverpod, Provider, or Bloc.

## Design system

Material 3 with an Apple-inspired skin. Always use `AppColors.*` constants — never hardcode colours. Cupertino icons throughout. Theme defined in `lib/theme/`.

## File structure

One public class per file. Private helper classes (`_ClassName`) may live in the same file as their parent. Never place two independently navigable screens or two exported classes in one file.

## Accessibility

Every interactive element must have:
- A `Semantics` widget or `semanticLabel` describing its action
- Support for keyboard/switch navigation (never use bare `GestureDetector` without `Semantics`)
- Sufficient colour contrast — WCAG AA minimum (4.5:1 for normal text, 3:1 for large text)

## Testing

Target 100% test coverage on all new and modified code. Every PR must include:
- Unit tests for any new or changed ViewModel (test all state transitions via `addListener`)
- Unit tests for any new or changed Repository
- Widget tests for any new or changed widget
- Integration tests for any new or changed Service

Run `flutter test --coverage` before opening a PR.

The implementer and pr-reviewer CI jobs install the Flutter toolchain, pinned to the version in
`pubspec.yaml`, so agents can and must run both of these before opening or updating a PR:

```
flutter analyze --fatal-infos
flutter test --coverage
```

`analyze-and-test` is a required status check on `main` with `enforce_admins`, so a PR that fails
either command cannot be merged by anyone. Do not open a PR without running them.

## Flutter version

`pubspec.yaml` declares an exact `flutter:` version under `environment:`, and both workflows read it
via flutter-action's `flutter-version-file`. It is the single source of truth — never add a second
version anywhere, and never change `channel`/`flutter-version` in a workflow to work around a
mismatch. Because the constraint is exact, `flutter pub get` hard-fails on any other SDK; that is
intentional. Local development must match the pinned version.

Note: for `pull_request`-triggered jobs, GitHub reads the workflow definition from the PR's own
branch. After a workflow fix lands on `main`, existing PR branches must be updated before they pick
it up.

## Reference documents

These live in `docs/` and must be read before writing any Phase 1 issue or touching Phase 1 content:
- `docs/Letters_and_Sounds_-_DFES-00281-2007.pdf` — the UK Letters and Sounds framework this app is based on
- `docs/phonics-app-information-architecture.html` — full feature specification and screen-by-screen breakdown

## Agent rules

These rules apply to all automated agents working on this repository.

**Branching**
- Always branch from `main`: `feat/issue-N-short-title` for features, `fix/issue-N-short-title` for bug fixes
- Never push directly to `main`
- Never force-push

**Pull requests**
- Every PR must link its sub-issue and the Phase 1 epic in the body
- Open PRs as drafts; only the `phonix-pr-reviewer` routine marks them ready for review
- Write a clear test plan in the PR body
- Keep the PR body ≤ 200 words, using the template in `.claude/routines/implementer.md`. Put anything the user must decide or check by hand in its "Needs your attention" section

**Issues**
- `phonix-issue-creator` creates one sub-issue at a time from the **Phase 1 epic, GitHub issue #1**, only after the previous sub-issue is closed. Exception: when one epic item is decomposed (`.claude/routines/issue-creator.md` → Mode A step 5), its 2–3 sub-issues are created together and may be open at the same time; the next epic item waits until all of them are closed. The epic checklist lives on that issue and nowhere else — `EPIC_PHASE1.md` is gitignored, is not in the repo, and the stale copy on some machines must not be used as the source of truth.
- Every sub-issue must have: context, acceptance criteria, and a definition of done
- Keep the issue body ≤ 350 words and limited to the current spec: no revision history, no restated `CLAUDE.md` rules. History goes in comments (see `.claude/routines/issue-creator.md` → Length limits)
- Read the reference documents before writing any Phase 1 issue

**Colour palette tasks**
- When a task says "propose 2–3 alternatives as separate branches", create each branch from `main` independently — do not build branches on top of each other
- Name them: `palette/option-a-<approach>`, `palette/option-b-<approach>`, `palette/option-c-<approach>`

**Loop behaviour (issue-creator ↔ issue-validator, implementer ↔ pr-reviewer)**
- If the other agent raises concerns, address every point before re-requesting review
- After 3 rounds of unresolved disagreement, label the item `escalated` and post a summary for the user

**Never**
- Skip tests
- Hardcode colours (use `AppColors.*`)
- Import Flutter widgets in a ViewModel
- Import repositories or services directly in a View

## Audio licensing

All bundled audio is sourced from the Freesound API (`https://freesound.org/apiv2/`), authenticated
with the `FREESOUND_API_KEY` secret. Pixabay must not be used — it returns HTTP 403 to every
non-browser client, so no agent can source or verify a clip there.

**Lead with CC0; accept CC-BY where CC0 falls short.** The licence has two spellings, and they are
not interchangeable:

- **Search filter value** — the bare name used in `filter=license:"..."` (e.g. `"Creative Commons 0"`).
- **API response value** — what the `license` field of `/search/text/` and `/sounds/<id>/` actually
  returns: the canonical Creative Commons **URL**, not the bare name.

Check a clip's licence against the response URL, never the filter name:

| Filter value | API `license` response | Decision |
|---|---|---|
| `"Creative Commons 0"` | `http://creativecommons.org/publicdomain/zero/1.0/` | **Preferred** — always search this first |
| `"Attribution"` | `creativecommons.org/licenses/by/4.0/` or `creativecommons.org/licenses/by/3.0/` | Acceptable fallback, but **only** with a credits entry and in-app attribution |
| `"Attribution NonCommercial"` | `creativecommons.org/licenses/by-nc/…` | **Rejected** |
| — | any other URL | **Rejected** — this also excludes legacy Sampling+ without special-casing it |

The CC0 URL is verified from a real API response (it is embedded in the bundled Aspect 1 MP3 tags).
The Attribution URLs are taken from Freesound's sound pages, which link to `https://`. So compare
with the scheme (`http://` / `https://`) stripped, and nothing else loosened: an exact match on host
and path against the URLs in this table. Any other URL, including an unknown CC version, is a hard
failure — report it rather than extending the list yourself. `AUDIO_CREDITS.md` records the readable
name (`Creative Commons 0` / `Attribution`) that this table maps each URL to.

Search CC0 first for every sound. Only widen to `"Attribution"` when CC0 returns nothing
recognisably the named sound. Never widen to it for convenience — each CC-BY clip adds a permanent
attribution obligation, so the CC0 pool is always the cheaper option.

`Attribution NonCommercial` stays rejected because Phonix may become paid or ad-supported, and NC
audio would force re-sourcing and re-testing every activity that used it.

**CC-BY carries an obligation that `AUDIO_CREDITS.md` alone does not discharge.** Creative Commons
requires the credit to reach the people the work is distributed to — app users, not just whoever
reads the repository. So any CC-BY clip must be credited in the app's own credits screen, listing
the sound name, author, licence and a link. A CC-BY clip must not ship before that screen exists.

Search with `filter=license:"Creative Commons 0" avg_rating:[3 TO *]`, then if needed the same
query with `license:"Attribution"`. Use two sequential searches rather than one combined filter,
so the CC0-first preference is structural rather than a matter of result ordering. Freesound hosts
user-uploaded content and disclaims responsibility for infringing uploads, so prefer established
sounds with a real uploader over unrated ones with no provenance.

**Record every bundled clip in `AUDIO_CREDITS.md`** — sound name, Freesound `id`, `username`, sound
URL, licence and ear-check status — including CC0 ones, which need no attribution. It is how we
prove provenance later. A test must assert that every entry in a sound-paths map has a matching
credits row, so the two cannot drift apart as Aspects 2–7 land. CC0 still forbids claiming
authorship of a sound.

**"Recognisably the named sound" is a human gate. Agents cannot discharge it.** An agent cannot
listen to audio. It must still run the structural checks: the Freesound name, description and tags;
uploader rating counts; and an energy-envelope check that the clip has the expected shape and is not
silent, looped or synthetic. But it must never claim the clip is recognisable. New rows go into
`AUDIO_CREDITS.md` with ear-check `pending`, and the PR body lists every clip as "pending human
ear-check". Before a clip ships, a person listens to it and replaces `pending` with the date
(`YYYY-MM-DD`). A clip that fails the listen is re-sourced, not kept.

Normalising or trimming a clip is a modification, and modification never removes a licence
obligation or makes the clip ours.

Freesound's generative-AI uploader preferences and the `gen_ai_preference` API field are irrelevant
here: Phonix plays sounds in an app and trains no models. Do not filter on that field.

## Image licensing

Milestone 3 activities need a picture for each sound. Pictures come from these three sources, in
this order, and from nowhere else:

| Order | Source | Licence | Canonical licence URL |
|---|---|---|---|
| 1 | [Microsoft Fluent Emoji](https://github.com/microsoft/fluentui-emoji) — **Flat** style only | MIT | `github.com/microsoft/fluentui-emoji/blob/main/LICENSE` |
| 2 | [Twemoji](https://github.com/jdecked/twemoji) — the **graphics** (`LICENSE-GRAPHICS`), not the library code (`LICENSE`) | CC BY 4.0 | `creativecommons.org/licenses/by/4.0/` |
| 3 | [Openclipart](https://openclipart.org/share) | CC0 1.0 | `creativecommons.org/publicdomain/zero/1.0/` |

Twemoji's *code* is MIT (`LICENSE`) and its *graphics* are CC BY 4.0 (`LICENSE-GRAPHICS`). Only the
graphics are bundled, so CC BY 4.0 is the licence that applies — never cite Twemoji's MIT code
licence for an image.

**Work down the list, never sideways.** Search Fluent Flat for every word first. Only widen to
Twemoji when Fluent has no clear match for that word, and only to Openclipart when neither of the
first two does. "No clear match" means the source has nothing depicting the word — not that another
source's drawing is prettier. The order is deliberately the reverse of Audio licensing's CC0-first
rule: Fluent's MIT notice is one fixed block of text that covers the whole set however many images
we take, whereas every CC-BY image adds its own permanent per-image credit, so Fluent is the
cheapest source and Openclipart's CC0 only helps where the first two have nothing.

Fluent Emoji ships 3D, Color, High Contrast and Flat styles. Only **Flat** may be used, so the
picture set stays visually consistent with the Apple-inspired skin (see Design system). A Fluent
image from any other style directory is a hard failure, not a near miss.

**Rejected, with no exceptions:** any NonCommercial (`-nc`), NoDerivatives (`-nd`) or ShareAlike
(`-sa`) licence, and any source or licence not named in the table above.

- NC — Phonix may become paid or ad-supported, and NC art would force re-sourcing and re-testing
  every activity that used it (the same reason NC audio is rejected).
- ND — images get resized, padded and re-encoded to ship, and ND forbids distributing a modified
  work.
- SA — would push Phonix's own assets, and arguably its code, under a copyleft licence.

An unlisted source is a hard failure even when its licence reads as acceptable: report it and stop,
do not extend the table yourself. This mirrors Audio licensing's "any other URL" rule, and it also
rules out stock-image sites, search-engine results and anything whose provenance is a page rather
than a licence file.

**Record every bundled image in `IMAGE_CREDITS.md`** — item key, source image name, author, source
URL, licence, changes made, and picture-check status — including the CC0 and MIT ones, which need
no in-app credit but are listed anyway so provenance is provable rather than assumed. A test must
assert that images and rows match **in both directions**: every image in an image-paths map has a
row, and no row names an image that is not bundled. Mirror
`test/features/learn/data/repository/audio_credits_test.dart`, which already does this for audio,
so the bundle and the credits file cannot drift apart as Milestone 3 content lands.

**The notices the app itself must show.** `IMAGE_CREDITS.md` does not discharge a licence
obligation on its own: the notice has to reach the people the app is distributed to — app users,
not just whoever reads the repository. Extend the existing credits screen
(`lib/features/learn/view/screens/credits_screen.dart`).

- **Fluent Emoji (MIT)** — MIT requires both the copyright notice and the full permission text in
  all copies or substantial portions. Show `Copyright (c) Microsoft Corporation.` and the verbatim
  MIT licence body from the repo's `LICENSE`, permission paragraph and warranty disclaimer
  included. Do not paraphrase or abridge it.
- **Twemoji (CC BY 4.0)** — show the credit, a link to the source, a link to
  `https://creativecommons.org/licenses/by/4.0/`, and a statement that the graphics were changed.
  `LICENSE-GRAPHICS` is the unmodified CC BY 4.0 legal text and names nobody, so the names to credit
  come from the project's `LICENSE`. That file is the MIT *code* licence: take the copyright
  holders' names from it, never its licence terms, which do not apply to an image. Re-read it when
  sourcing in case the names have moved on; today they read
  `Copyright (c) 2022–present Jason Sofonia & Justine De Caires` and
  `Copyright (c) 2014–2021 Twitter`. Twemoji's own README accepts an About or Settings mention in
  a mobile app, which the credits screen is.
- **Openclipart (CC0)** — no in-app notice required; the `IMAGE_CREDITS.md` row is enough. CC0
  still forbids claiming we drew it.

**No image ships before its notice does.** An MIT or CC-BY image must not reach a build until the
credits screen carries the text above, exactly as a CC-BY clip must not (see Audio licensing).

**"Recognisable as the word" is a human gate. Agents cannot discharge it.** The question is not
whether a file depicts something — it is whether a four- or five-year-old looks at it and says the
target word rather than a synonym, and no agent can settle that. An agent must still run the
structural checks: the source's own name, keywords and metadata for the file match the target word;
the file exists, parses and is not blank; and, for Fluent, that it came from the Flat style. But it
must never claim an image is recognisable. New rows go into `IMAGE_CREDITS.md` with picture-check
`pending`, and the PR body lists every image as "pending human picture-check". Before an image
ships, a person looks at it and replaces `pending` with the date (`YYYY-MM-DD`). An image that
fails the look is re-sourced, not kept.

Resizing, recolouring, padding, cropping or converting an image is a modification, and modification
never removes a licence obligation or makes the image ours. Record what was done in the row's
"changes made" column, and keep CC-BY's "state the changes" notice in step with it.

**The bundled file format is not settled here.** Fluent Flat files are SVG and the app has no SVG
renderer, so whether images ship as SVG behind a new renderer dependency or as rasterised PNG is
for the image-sourcing issue to decide, not for this policy.
