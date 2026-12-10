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
