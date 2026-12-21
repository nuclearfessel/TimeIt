# DS / user-flow drift vs shipping app

Prioritized after the 2026-12-06 Stepper pass. **App** (`app/` + docs screenshots) is source of truth.

## Done this pass

| Item | Status |
|------|--------|
| Integer stepper (Rounds card / Times inline) | `DoItStepper` in Do-It Suite DS; catalog specimen; editor uses it |
| Figma Components `Stepper` (`Layout=Card` / `Inline`) | Inputs page showcase + README |
| Screen library Simple Rounds bar | Rebuilt as card + nested field (was flat chrome pill) |
| Screen library Advanced fake top-level Rounds | Removed |
| Foundations + Components republish (owner, 2026-12-06) | Done |
| Product flow library refresh (surgical) | FAB → 56 via fresh set import/swap; 424 Rounded→Sharp glyph overrides; Empty hero mark 112; New timer sheet Semibold 16 / Medium 13; Simple editor local Stepper twin → library `Stepper / Card` |

## Red — wrong or missing vs app

1. **Advanced editor Screen master** — Still a Simple clone (one phase stack + Add phase). App shows `_RoundCard` list (drag, rename, copy/delete, **Times** inline stepper, per-round phases). Needs a Round-card rebuild, then wire `Stepper / Inline` for Times.
2. **Wheel sheets** — `_RoundsWheelSheet` / `_DurationWheelSheet` live only in the app. Tokens exist; no DS component / Figma set.
3. **Add phase control** — App `_PhaseAddControl` (label + phase chips). Figma has a loose chip row; not a Components composition. PhaseChip atom exists.
4. **Phase pick sheet row** — `_SheetPhaseOption` (dot + label) ≠ `TimeItSheetOption`.
5. **Run composition** — `_TimerPane` / `_UpNext` / `_Controls` are app (+ gallery) privates on top of digits / onChrome progress / OnChromeButton. No run-pane contract.
6. **Editor phase stack theme in Figma** — Screen library phase rows sit on **white** cards with dark labels while the Device chrome is dark; shipping dark screenshots use dark surfaces + light labels. Stepper card was brought onto dark tokens; phase stack still light.
7. **New timer / Empty compositions** — Still local Screen structure (not nested `Bottom Sheet` / `Empty State` instances). Typography/mark metrics aligned surgically; full instance nesting deferred to avoid gut-and-rebuild.

## Yellow — fragile / follow-ups

1. **Accept library updates in Figma UI** — Product flow still held a stale published cache for some keys (`importComponentByKeyAsync` returned old FAB Default / common Icons). Surgical swap + glyph overrides fixed visuals; click **Update** on Foundations + Components in the Libraries panel so the file’s official cache matches.
2. **Phase Row / nested Icons** — Glyphs overridden to Sharp in-file; after library Update they should come from Foundations masters directly.
3. **Progress on-chrome / Dialog** — Confirm run + delete-confirm pages after library Update.
4. **Settings Appearance segmented** — Still a local Light/Dark control, not nested `Segmented Control` instance.
5. **FAB height** — Library + Product Home now **56** (matches Flutter). Prior 52 hug drift closed.

## Green / covered by DS atoms (code exists)

Contracts + Flutter widgets exist for: App Bar, Button (+ On Chrome), Card, Dialog, Dropdown, Empty State, FAB, Icon Button, List Row, Phase Band, Phase Chip, Phase Row, Progress, Segmented, Sheet Option, Slider, Snackbar, Switch, Text Field, Text Link, Timer Digits, **Stepper**.

Atom-level library status: `docs/ds-components-drift.md` (rebuild list done; Product flow consuming publish).

## Appearance / theme switching (2026-12-06)

Full write-up: **`docs/ds-theming.md`**.

- **App** — `TimeItSegmented` + `TimeItColorSemantic.of(brightness)`.
- **System switch in Figma** — Foundations `2 · Semantic / Color` Light/Dark **modes** (not a Theme axis on every atom). Components masters bound to those semantics; Product `Device` frames set explicit mode.
- **Segmented** — also has Theme × Selected for the Appearance control specimen.
- **Product** — `20 · Settings · Appearance` (Dark mode) + `23 · Settings · Appearance · Light` (Light mode); Appearance flows rewired.
- **Republish Components** (then Update in Product) so nested instances pick up bound paints + Theme=Dark Segmented keys.

## Suggested next order

1. **Republish Components** (Segmented Theme axis) → Product can instance `Theme=Dark` without fill overrides.  
2. Bind core Components (App Bar, Card, List Row, Switch, Sheet, Dialog, Button) to Foundations semantic Light/Dark variables so Product Device frames can set mode.  
3. Advanced Screen master → Round cards + Times `Stepper` inline.  
4. Add phase composition; nest Bottom Sheet / Empty State where still hand-built.  
5. Wheel sheets → DS + Components.
