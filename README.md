# TimeIt

A workout interval timer with simple rounds, or advanced rounds each with their own phase stack.

<a href="https://nuclearfessel.github.io/TimeIt/">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/Graphics/readme-banner-dark.svg">
    <img src="branding/Graphics/readme-banner-light.svg" alt="TimeIt: make every interval yours. A workout interval timer for iOS and Android." width="1600">
  </picture>
</a>

**Site:** [nuclearfessel.github.io/TimeIt](https://nuclearfessel.github.io/TimeIt/) · **Guide:** [Using TimeIt](https://nuclearfessel.github.io/TimeIt/guide.html) · **Releases:** [GitHub Releases](https://github.com/nuclearfessel/TimeIt/releases)

TimeIt is free. **iOS and Android only** — no web, desktop, Apple Watch, or Wear OS. No Pomodoro. No pre-built exercises.

## Screenshots

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/timeit/Screenshots/01-home-dark.svg">
    <img src="docs/assets/timeit/Screenshots/01-home-light.svg" alt="TimeIt home screen with simple and advanced timers." width="210">
  </picture>
  &nbsp;
  <img src="docs/assets/timeit/Screenshots/02-run-portrait.svg" alt="Run screen in portrait: phase color, large digits, up next and controls." width="210">
  &nbsp;
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/timeit/Screenshots/05-editor-simple-dark.svg">
    <img src="docs/assets/timeit/Screenshots/05-editor-simple-light.svg" alt="Simple timer editor with a grouped phase stack, Add phase chips, and rounds stepper." width="210">
  </picture>
</p>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/timeit/Screenshots/06-editor-advanced-dark.svg">
    <img src="docs/assets/timeit/Screenshots/06-editor-advanced-light.svg" alt="Advanced editor with rounds, Times per round, and Add phase chips." width="210">
  </picture>
  &nbsp;
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/timeit/Screenshots/04-settings-dark.svg">
    <img src="docs/assets/timeit/Screenshots/04-settings-light.svg" alt="Settings with theme, alert tone dropdowns, vibrate, and timer preferences." width="210">
  </picture>
  &nbsp;
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/assets/timeit/Screenshots/09-home-menu-dark.svg">
    <img src="docs/assets/timeit/Screenshots/09-home-menu-light.svg" alt="Timer menu open over a timer: Edit, Rename, Duplicate and Delete." width="210">
  </picture>
</p>

<p align="center">
  <img src="docs/assets/timeit/Screenshots/08-run-landscape.svg" alt="Run screen in landscape with the timer on top and controls underneath." width="900">
</p>

## Your session at a glance

Clear phase labels and countdown digits help you follow the session. The illustrated durations are examples, not preset workouts.

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/Graphics/session-overview-dark.svg">
    <img src="branding/Graphics/session-overview-light.svg" alt="Illustrated standby, work and rest phases with a conceptual timer screen, not a screenshot." width="1600">
  </picture>
</p>

## Features

Create your own timers and sets. Choose simple rounds or build a custom sequence, then edit or delete routines as needed.

- Simple timers: standby, work, rest, rounds (−/+, scroll wheel, or typed value)
- Advanced timers: rounds with their own phase stacks and Times (1–99) per round
- Add phase chips and a grouped phase list in both editors; new phases default to standby 10 s, work 30 s, rest 30 s
- Home: drag the handle to rearrange timers (order is kept); the More (⋮) button or a long-press opens a menu — Edit, Rename, Duplicate (placed under the original) or Delete
- Advanced editor: an extended Add round button floats bottom right, positioned like Home’s New timer
- Phase durations: minutes + seconds wheels (or type total seconds)
- Full-screen phase colors and alert sounds (six tones for start, end, and finish)
- Settings: Light / Dark (not system), beep counts, sound dropdowns, vibrate on alert, skip last rest, delete without confirmation
- Portrait and landscape for the whole app; drag-to-reorder scrolls at the editor edges

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/Graphics/features-dark.svg">
    <img src="branding/Graphics/features-light.svg" alt="Simple timers, advanced stacks and user-created routines." width="1600">
  </picture>
</p>

## Getting started

Choose Simple or Advanced, configure the timer and start. See the [guide](https://nuclearfessel.github.io/TimeIt/guide.html) for full instructions.

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/Graphics/workflow-dark.svg">
    <img src="branding/Graphics/workflow-light.svg" alt="Choose a format, build your routine, then start the session." width="1600">
  </picture>
</p>

## Two timer formats

Simple timers run standby once, followed by work/rest rounds, with no rest after the final work interval. Advanced timers are a list of rounds; each round has its own phase stack and can run up to 99 times before the next round, so later rounds can differ from earlier ones.

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/Graphics/timer-types-dark.svg">
    <img src="branding/Graphics/timer-types-light.svg" alt="Simple rounds compared with flexible advanced phase stacks." width="1600">
  </picture>
</p>

## Phase cues

Phase labels and sounds accompany the color cues; meaning does not depend on color alone. Standby is green, work is orange, rest is blue.

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/Graphics/phases-dark.svg">
    <img src="branding/Graphics/phases-light.svg" alt="Green standby, orange work and blue rest, each identified with text." width="1600">
  </picture>
</p>

## Run controls

Start a session, pause and resume it, skip to the next phase or reset to the first phase.

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/Graphics/run-controls-dark.svg">
    <img src="branding/Graphics/run-controls-light.svg" alt="Start, Pause/Resume, Skip and Reset explained through an illustrated control diagram." width="1600">
  </picture>
</p>

## Mobile platforms

TimeIt targets iOS and Android. Check [GitHub Releases](https://github.com/nuclearfessel/TimeIt/releases) and the [installation guide](https://nuclearfessel.github.io/TimeIt/guide.html#install) for current packages. iOS builds ship to TestFlight via GitHub Actions and App Store Connect (no personal Mac required for the CI path).

<p>
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="branding/Graphics/mobile-platforms-dark.svg">
    <img src="branding/Graphics/mobile-platforms-light.svg" alt="Conceptual iOS and Android devices, not app screenshots or store badges." width="1600">
  </picture>
</p>

## Stack
- Native: Kotlin + Jetpack Compose (Android), Swift + SwiftUI (iOS), one shared Kotlin core (iOS + Android only)
- Fonts: **Hepta Slab** (digits / headers), **Plus Jakarta Sans** (UI)
- Brand mark: Interlocking Lanes

## Run
```bash
# Android (Windows/macOS/Linux)
.\gradlew.bat :shared:jvmTest :android:app:assembleDebug
```

The iOS app builds on macOS or in CI (`.github/workflows/native-ci.yml`).

## Repo layout
- `android/`, `ios/`, `shared/` — native apps and shared Kotlin core
- `design-system/` — TimeIt’s token connection to Do-It Suite DS (tokens, not Flutter components)
- `tools/tokens/` — generate native tokens from the Foundations dump
- `ios/TimeItDS/` — SwiftUI token package used by the TimeIt app
- `docs/` — GitHub Pages site and guide
- `docs/assets/timeit/` — public brand assets for Pages
- `branding/` — full brand package (icons sources, store art, guidelines)
- `docs/research.md`, `docs/reference-apps.md` — research notes
- `reference/index.html` — private screen reference board
- `AGENTS.md` — instructions for AI assistants continuing the work
