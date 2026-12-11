# Instructions for any AI assistant working on TimeIt

Read this first. It carries everything the project owner has told the previous assistant, so you can continue without the earlier conversation. Then read `README.md`, `docs/reference-apps.md` and `docs/research.md`.

The owner will continue this work in **Cursor**. Cursor reads this `AGENTS.md` and the rule in `.cursor/rules/timeit.mdc`, which points back here.

## Who and what
- The owner is a **designer** who wants to create a **new interval timer app for iOS and Android**.
- **Building has started** (owner asked 2026-11-13). App code is native (`android/`, `ios/`, `shared/`); the retired Flutter app lives only at tag `flutter-final`. Keep research docs; do not invent scope beyond what the owner decided.
- Local folder: `D:\ClaudeLocalExperiments\TimeIt` (Windows). GitHub: public repo `nuclearfessel/TimeIt`, branch `main`.

## Owner's instructions (verbatim intent)
1. **Research before building.** The owner explicitly said nothing should be built yet and wanted research first, then asked for deep research on interval timers on both Android and iOS.
2. **Collect screens from both app stores and the web**, covering free, shareware, open-source and paid apps. **No Pomodoro** apps or capabilities.
3. **Organize reference screens by pattern** (run screen, editor, presets, history, themes, widgets/Watch, marketing).
4. **Shortlist three apps** that have basic and advanced timers, including stacking work and rest timers. Result: **Seconds, Intervals Pro, Allez**.
5. **Do not add pre-built exercises.** The app must let users **create and delete their own default timers and timer sets**.
6. **Reduce the reference board to only the shortlisted apps.**
7. **Typefaces (Google Fonts):** **Hepta Slab** for large numbers (timer digits) and headers; **Plus Jakarta Sans** for everything else.
8. **GitHub repo named `TimeIt`** (created as private).
9. **Save the info locally** so the work can continue in a non-Claude AI app. That is why this file exists.
10. **Shipping targets only:** **iOS and Android only.** No web, desktop, Apple Watch, Wear OS, or other platforms — ever.
11. **GitHub repo visibility:** **public** (`nuclearfessel/TimeIt`).
12. **Product intent (owner, 2026-11-13):** workout interval timer with **simple and advanced** timers. Advanced stacks **standby, work, and rest** timers. **Alert sounds.** **One tech stack**, deployable to both iOS and Android (not separate native codebases).
12b. **Rounds model (owner, 2026-11-14):** both modes use the word **rounds** (not cycles). Advanced: each round has its **own** phase stack; rounds run in order and may differ from one another.
13. **Monetization (2026-11-14):** none — **completely free**.
14. **Apple Watch / Wear OS:** **never** (covered by iOS + Android only).
15. **Orientation (2026-11-14, superseded 2026-12-10 for the native apps):** was "landscape and portrait for all functions". **Now (owner, 2026-12-10): only the Run screen rotates** (portrait and landscape); Home, Settings, Guide and the editors stay portrait. The retired Flutter app rotated everywhere.
16. **Reference board fonts:** Hepta Slab + Plus Jakarta Sans (owner: done / required).

## Decisions so far
- Lead use case: working out (interval training).
- Simple timers and advanced timers. Simple uses standby/work/rest plus **rounds**. Advanced uses **rounds**, and each round has its own phase stack (standby/work/rest/…); rounds run in order and may differ. Call them rounds in both modes (not cycles). Alert sounds. User-created timers and sets only. No Pomodoro. No pre-built exercises.
- Fonts as above. Hepta Slab and Plus Jakarta Sans are already installed on the owner's Windows machine (user fonts).
- Reference apps: Seconds (iOS and Android), Intervals Pro (iOS), Allez (Android).
- Platforms: **iOS and Android only.** No web, desktop, Watch, Wear, or anything else.
- Tech: **native** — Kotlin/Compose (Android), Swift/SwiftUI (iOS), shared Kotlin Multiplatform core (`shared/`). Replaced Flutter at the 2026-12 cutover (owner decision 2026-12-09).
- Repo visibility: **public**. Site/guide via GitHub Pages from `docs/`.
- Monetization: free — no Pro, lifetime, or subscription.
- Orientation (native apps, owner 2026-12-10): only the Run screen rotates; every other screen is locked to portrait.
- README is the public app readme (no open-questions list). Keep undecided items in `AGENTS.md` only.

## Open questions for the owner
_(none — confirm tone after start/end beep trains shipped; spoken phase names / custom sound files will never be used — closed 2026-12-05)_

## How the owner likes to work (observed)
- Confirm before outward-facing or hard-to-undo actions: they approved each of these explicitly before it happened (downloading files, creating the repo, committing and pushing). Keep doing that — **except** for the trigger phrases below.
- Do research and planning first; show findings; ask before moving to the next phase.
- Be honest about evidence: separate what was verified, what is secondary or inferred, and what is unknown. Say when something was not tested hands-on.
- Pronouns: the owner's are not stated; use they/them.
- Keep answers concise and plain.
- **Emulator (owner, 2026-12-06):** Android emulator is for **smoke-testing the TimeIt app only** (`android/`). Never run the DS gallery on the emulator — gallery previews stay on Windows (or other desktop).

## Workflow trigger phrases (owner, 2026-11-14)
Full detail: `.cursor/rules/workflow-triggers.mdc`.
1. **`implement` / `implement it`** (case-insensitive) or **`New!`** (case-sensitive): create and check out `feature-update-fixes` (reuse that branch if it already exists), then continue the request.
2. **`Go!`** (case-sensitive): commit, push, merge to `main`, GitHub Release, then **TestFlight via GitHub Actions** (App Store Connect API secrets + `.github/workflows/ios-testflight.yml`), then clean/delete merged feature branches (never delete `main`). Release builds + Release + TestFlight run unless scoped (e.g. docs only / no release builds / no TestFlight). See `.cursor/rules/workflow-triggers.mdc`.
3. **Versioning (same as Shopped):** each release bumps via `python scripts/bump_release_version.py --write`. Patch `0..9` then minor +1 (`1.0.9` → `1.1.0`); minor `0..9` then major +1 (`9.9.9` → `10.0.0`). `+build` +1 every release. No free-form patches like `1.0.10`. Prefer keeping only the three newest GitHub Releases.

## Native rewrite (owner, 2026-12-09) — in progress on `feature-update-fixes`
- **Decision:** leave Flutter. Build a native **Kotlin (Jetpack Compose)** Android app and a native **Swift (SwiftUI)** iOS app that share one **Kotlin Multiplatform core** (`shared/`: models, JSON v1, timer engine, cue policy, settings, timer list logic). Both apps must **look and behave identically** — no functionality drift, no platform-default controls where TimeIt has its own component.
- **This supersedes** instruction 12 ("one tech stack, not separate native codebases"). **Cutover prepared (2026-12-10):** `app/` (Flutter) is removed from the branch; it is recoverable at tag `flutter-final`. It ships as soon as the owner says `Go!`.
- Plan: `.cursor/plans/native_rewrite_plan_*.plan.md` (phases 0–7, parity mechanisms, rollback). Safety anchors: tag `flutter-final` and branch `flutter-legacy` (both = v1.2.3). Cutover (removing Flutter, shipping native under `com.nuclearfessel.timeit`) is the only hard-to-undo step and comes last.
- Parity rules: one token source (`foundations.tokens.json` → generated Kotlin + Swift), a written spec per component/screen, Flutter reference screenshots, shared behavior vectors from the Dart models (`tools/parity/gen_vectors.dart` → `ParityVectors.kt`), and no feature merges unless both apps have it.
- Keep the saved-data format at **v1** (same keys and JSON shape) so installs upgrade in place and a rollback still reads user data.
- Windows can build/test the Kotlin core (`gradlew :shared:jvmTest`) and Android; the iOS framework and SwiftUI app only build on the GitHub Mac runner.
- **Figma over Flutter accidents (owner, 2026-12-10):** where the shipping Flutter app deviates from Figma by accident, the native apps follow Figma and the case is listed for the owner. First case: switch track is **52x32** (Flutter renders ~45x28 because a 60x40 Material Switch is scaled into a 52x32 box). Text uses Flutter's inherited Material defaults (0.25 tracking, 1.43 line height) because the Flutter app relies on them everywhere; see tools/parity/compare_android.py for the side-by-side parity sheets.
- **Native TestFlight (owner, 2026-12-10):** `.github/workflows/ios-testflight.yml` (the only iOS workflow now) + `ios/TimeItApp/fastlane` sign and upload the native app under the real id `com.nuclearfessel.timeit` (same secrets as the Flutter workflow). It runs for tag `native-beta-<x.y.z>-<build>`, for release tags `v<versionName>` (version read from `version.properties`) and manually. First upload: `native-beta-1.2.3-37` (run 48666118616, succeeded after one retry for an Apple 500). Native is universal (iPhone+iPad, `UIRequiresFullScreen`) to match the Flutter app; deployment target iOS 16 / Android minSdk 26 and iPad support are **decided (owner, 2026-12-10): keep**. Android release stays signed with the debug keystore (owner decision) so it upgrades Flutter installs in place (verified on emulator: 1.2.3 Flutter → native, data kept).
- **Device feedback (owner, 2026-12-10, OnePlus 15 / Android 17 and iPad A16 / iOS 27.2.1, native build 38):** (1) vibration must work (Android now uses the real `Vibrator` + `VIBRATE`; iPad has no Taptic Engine so vibration cannot be tested there, only on iPhone); (2) the workout keeps running with the screen locked or another app in front (Android foreground service `WorkoutService` + wake lock + notification; iOS `UIBackgroundModes: audio` with the silent loop playing for the whole run); (3) run-only rotation; (4) the alert-sound sliders show the value bubble above the thumb while pressed; (5) **Lower music during workout** only ducks when beeps can actually play (`Settings.hasAudibleBeeps`: Alert sounds on and Start or End beeps above 0). Not yet verified on a device after these changes.
- Out of scope until the owner says: Live Activity, widgets, AlarmKit, foreground service (parity only).
- **Status (2026-12-10):** all screens (Home, Run, Settings, Editor simple/advanced, Guide) are written on both platforms. Android is smoke-tested on the emulator; the iOS app compiles in CI and has been launched on the CI simulator (screens, menu, sheets, dialog, snackbar captured via debug flags `-timeit-theme/-seed/-route/-open`; artifact `ios-simulator-screenshots`) but has **never been run on a physical device**. An XCUITest suite (`ios/TimeItApp/UITests`, 17 tests, runs in CI on the simulator, all green as of d0f74f9) covers Home (new/rename/duplicate/delete/reorder), Run (start/pause/reset), Editor (stepper, typed duration, phases, rounds), Settings and Guide; it found and fixed a real bug (delete-confirm did nothing). Audio, haptics and wheel scrolling are still untested on iOS. SwiftUI gotcha: PreferenceKey-based size measuring inside hidden/opacity-0 views did not report; measure with `GeometryReader` + `onAppear`/`onChange`. Shared Guide text lives in shared/.../GuideContent.kt. Kotlin/Native gotchas: Objective-C reserves the 
ew… prefix (use make… in IosBridge.kt); Swift matches Kotlin enums by .name where member names are unreliable. Not yet done: Phase 5 device checks, Phase 6 parity, Phase 7 cutover.

## Design system ops (owner, 2026-12-05)
- **Ops kit (vendored):** `design-system-ops/` — snapshot of [`nuclearfessel/design-system-ops`](https://github.com/nuclearfessel/design-system-ops). Site: https://nuclearfessel.github.io/design-system-ops/. For DS work, follow `design-system-ops/AGENTS.md` + `design-system-ops/playbook/`.
- **Coded DS home:** `packages/timeit_ds/` — Flutter Foundations + Components (kept as-is, owner 2026-12-10; the native apps use the same tokens via `foundations.tokens.json`; no consumer lane since `app/` is gone) (target for setup / contracts / Check!). Not a separate GitHub repo.
- **Figma:** Foundations `jr4P6fM9lFaP3hBpxiA2sL`; Components `Od2k1UKepsn9MCVPH6nyiu`.
- **Figma Components layout (owner):** Showcase ↔ Documentation packing must **mirror** on every page (same row×column layout). Cards = 1-column both sides. Showcase + README frames use **16px** corner radius. No local token/style ownership in Components — Foundations only. New components need showcase + component description + README card. Full detail: `.cursor/rules/design-system-ops.mdc`.
- **Command precedence:** Product **`New!` / `Go!` / `implement`** still mean TimeIt app ship/branch (`.cursor/rules/workflow-triggers.mdc`). DSO’s Check! / New! / Go! apply only when the owner is clearly operating the **design system** (`packages/timeit_ds` or the ops kit itself). If ambiguous, ask — do not run DSO ship on the app, or app TestFlight on the DS package alone.
- **Hard rule from DSO:** ops wires profile/contracts/checks; it does not restyle product UI to another system. AI authors contracts; Check! refuses; Monitor only displays.
- **Hard rule — Figma must not break (owner, 2026-12-06):** Any adoption / wiring / “use the Components library” work **must not** destroy or regress how screens look. **No gut-and-rebuild** of Product user flow (`kIMFDhPsFzdv7NhEn4FTWT`) Screen library masters or flow frames. Do not clear Device frames, replace screenshot/image fills with crude assemblies, or restyle comps so they no longer match the app. Prefer leave-as-is, surgical nested swaps that preserve layout and look, or ask first. If a change would look wrong next to the shipping app, do not make it.
- **Check! won’t-fix (owner, 2026-12-05):** do **not** resurface — Focus state variants; semantic warning/success/info/danger; Foundations “no components” *(except intentional Foundations **Icon / …** components — see Iconography; those map to `TimeItIcons`, not one Flutter widget per glyph)*; Components-file “no variables” (tokens live in Foundations). Treat as closed noise, not open work.
- **Foundations icons (owner, 2026-12-06):** Iconography publishes `Icon / {name}` components. Components + Product user flow nest those instances. Code uses `TimeItIcons` (Material Symbols) as the name map — **not** a separate Flutter component per icon (that would be false drift).
- **Figma-only stage tokens (owner, 2026-12-06):** Foundations Semantic `color/stage-canvas` + `color/stage-section` exist so Product pages share **one** Light/Dark switcher. Flagged `[figma-only]` — keep in token dump for Monitor, **never** add to Dart. Profile list: `packages/timeit_ds/ds.profile.json` → `tokens.figmaOnly`. See `packages/timeit_ds/lib/src/tokens/SOURCE.md`.
- **Icons (owner, 2026-12-09):** every icon must be a **Google Material Symbols** glyph via `TimeItIcons` — never classic `Icons.*`, Cupertino, custom or text glyphs (mixed sets break the visual language). Icon containers are always **40×40** (the container is "the icon"); gaps between icon containers are specified container-to-container (16px in the advanced editor round header and phase rows). Flutter's implicit AppBar back arrow and DropdownMenu arrow are classic Material Icons, so `TimeItAppBar` / `TimeItDropdown` supply Symbols versions.
- **Foundations token dump (owner, 2026-12-05):** every **Check!** (and after Foundations publish) must `figma_export_tokens` → `packages/timeit_ds/lib/src/tokens/figma/foundations.tokens.json`, then `npm run sync:tokens` to mirror Monitor’s `src/tokens/foundations.tokens.json`. Details: `packages/timeit_ds/lib/src/tokens/SOURCE.md`.
- Refresh the kit by re-copying from `nuclearfessel/design-system-ops` (this tree is not a git submodule).

## Project contents
- `README.md`: public app overview (no open-questions list).
- `android/`, `ios/`, `shared/`: native apps and the Kotlin core. `version.properties`: single version source. `tools/parity/`: parity tools (see its README).
- `packages/timeit_ds/`: coded design system (Flutter) — Foundations + Components for the app to consume.
- `design-system-ops/`: vendored ops kit (AGENTS + playbook + setup/Check! CLIs).
- `docs/index.html` + `docs/guide.html` + `docs/site.css`: site + guide (phase-band layout, distinct from Shopped/EncodeIt). Publish like the other apps: `main` → `/docs`.
- `docs/reference-apps.md`: shortlist details, why others were dropped, hands-on test checklist.
- `docs/research.md`: market, design, accessibility and technical research with evidence tags and gaps.
- `reference/index.html`: single-file screen reference board. Two views (By app, By pattern), platform and model filters. Open directly in a browser; it needs internet because store screenshots are hotlinked from Apple and Google Play (nothing was stored in the repo). Each screenshot has a pattern tag in the `TAGS` object in the file.

## Technical notes for the reference board
- Plain HTML, CSS and JavaScript; no build step. App data lives in the `apps` array, pattern tags in `TAGS`, pattern definitions in `PATTERNS`.
- iOS image URLs are built from `https://is1-ssl.mzstatic.com/image/thumb/<path>/392x696bb.<ext>`; Google Play images from `https://play-lh.googleusercontent.com/<id>=h560`.
- If you build DOM in a browser tool with Trusted Types enabled (Google Play, F-Droid pages), use `createElement` and `replaceChildren`, not `innerHTML`.

## Known gaps and cautions
- Everything about the apps comes from store pages, screenshots, reviews and web searches. Nothing is from hands-on use, so create, edit and delete flows are unverified.
- Not accessed: Google Play ratings and installs (only tracker sites), Reddit, Mobbin, Dribbble. Apple HIG pages did not load, so HIG points are from memory.
- Not collected yet: Live Activity and widget screens (Watch/Wear are out of scope permanently).
- Third-party revenue and install figures are unreliable estimates.
- Store screenshots belong to their owners; keep the board for private reference.

## Guide screenshots (owner, 2026-12-09)
- Every screenshot that changes with the app theme ships in **both** themes: `<name>-dark` and `<name>-light` (`docs/assets/timeit/Screenshots/`, `branding/Screenshots/`, `app/assets/guide/`). Pages and README use `<picture>` with `prefers-color-scheme: dark`; the in-app guide (`_Shot(themed: true)`) follows the app theme.
- Only the **run** screens (`02-run-portrait`, `03-run-active`, `08-run-landscape`) are theme-independent and stay single files.
- Capture from the emulator at `wm size 1272x2888`, crop 68px top and bottom → 1272×2752, then `scripts/png_to_screenshot_svg.py` for the SVG shells. Reset `wm size` afterwards.

## Brand package
- Desktop handoff: `C:\Users\bitte\Desktop\Apps\TimeIt` (Interlocking Lanes, corrected weave).
- Wired into `branding/`, `docs/assets/timeit/`, Android `mipmap` / adaptive icons, iOS `AppIcon.appiconset`, and `app/assets/brand/`.
- **OS launcher / store icons:** always the mark on light `#F7F6F3` — never a dark background. Dark masters stay marketing-only.

## Naming (2026-11-14)
- Product name: **TimeIt** (formerly Timed).
- Bundle / application id: `com.nuclearfessel.timeit`.
- GitHub: `nuclearfessel/TimeIt`. Pages: `https://nuclearfessel.github.io/TimeIt/`.
- App Store Connect must use the **TimeIt** app record + `com.nuclearfessel.timeit` App ID (not the old Timed id).
- Brand package (Interlocking Lanes + TimeIt wordmarks) wired from `C:\Users\bitte\Desktop\Apps\TimeIt` into `branding/`, `docs/assets/timeit/`, Android/iOS icons, and `app/assets/brand/`.

## Device install / update
- Package id: `com.nuclearfessel.timeit` (Android and iOS).
- Installing over an existing copy **updates** in place; otherwise it installs fresh.
- Helper: `scripts/install-device.ps1` (Windows) / `scripts/install-device.sh` (macOS/Linux). Detects an existing install and uses update vs install accordingly (`adb install -r` on Android; `ideviceinstaller` on iOS when available).

## TestFlight / App Store Connect (2026-11-14)
- Bundle id: `com.nuclearfessel.timeit`. Fastlane: `ios/TimeItApp/fastlane` (`native_testflight`). Workflow: `.github/workflows/ios-testflight.yml` on `macos-latest`.
- Repo secrets (already set on `nuclearfessel/TimeIt`): `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_PRIVATE_KEY` (`.p8` contents — same Apple account key pattern as Shopped).
- Fastlane `produce` creates the Developer Portal App ID + Connect app record if missing, then signs, builds IPA, uploads to TestFlight.
- **`Go!`** publishes a GitHub Release tag → workflow runs → build appears in App Store Connect → TestFlight after Apple processing. No personal Mac required.
- **Version bump** before tagging: `python scripts/bump_release_version.py --write` (Shopped scheme — see Workflow trigger phrases).
- GitHub Release Android assets must be named `TimeIt-IntervalTimer-<version>.apk` / `.aab` (e.g. `TimeIt-IntervalTimer-1.1.0.apk`), s’s `app-release.*`.
- Skip with owner scope: `docs only` / `no release builds` / `no TestFlight`.
- **Apple account details never on GitHub (owner, 2026-12-10):** team id, developer name, certificate/profile ids and IPAs must not appear in public logs, artifacts, releases or files. The workflow masks `APPLE_TEAM_ID` and `APPLE_DEVELOPER_NAME` (repo secrets) and uploads no IPA artifact. Never commit, print or paste these values; after any TestFlight run, check the log before sharing links.

## Suggested next steps
_Say `Go!` to ship the native cutover as 1.2.4+41 (merge, release, TestFlight). iPhone-only checks (iOS vibration, iOS background run) are still untested._
