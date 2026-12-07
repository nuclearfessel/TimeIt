# System-wide Light / Dark theming

**App SoT:** Flutter `TimeItColorSemantic.of(brightness)` — every chrome color flips with Appearance.

**Figma SoT:** Foundations collection `2 · Semantic / Color` with modes **Light** and **Dark**. That collection *is* the theme switch for the whole system — not a Theme variant on every atom.

## How it works

1. **Foundations** defines semantic tokens (`color/bg`, `color/surface`, `color/fg`, `color/line`, `color/mute`, `color/accent`, `color/on-accent`, …) with Light and Dark values.
2. **Components** bind fills/strokes/text to those semantic variables (not raw hex). Job-state variants only — e.g. Segmented `Selected=Light|Dark`, Switch `State=On|Off`. No Theme×State matrices.
3. **Product user flow** uses the **page-level** Foundations `2 · Semantic / Color` mode (Properties panel when nothing is selected — Figma’s theme switcher). Devices do **not** lock their own modes; they inherit the page.
   - Most pages → **Dark** (default app)
   - `Setting · Appearance Light - UI` → **Light**
   Flip the page switcher to restyle every bound screen on that page.

## What to do when publishing

1. After binding or token changes: **publish Foundations**, then **publish Components**.
2. In Product: Libraries → **Update** Foundations + Components (so instances pick up Selected-only Segmented + bound paints).
3. Appearance Light / Dark flow pages live on separate pages so the page theme switcher can be Light vs Dark.

## Do / Don’t

- **Do** bind new Components to semantic Light/Dark variables.
- **Do** keep only the control’s job states (Selected, On/Off, Phase, …).
- **Do** drive theme from the **page** variable mode (Properties when nothing selected). Avoid locking modes on every Device.
- **Don’t** invent a Theme= axis on every atom — modes scale; axes don’t.
- **Don’t** hardcode cream/white/black fills on chrome that should follow Appearance.

## Status (2026-12-06)

- Semantic vars imported into Components + Product.
- Segmented Control collapsed to **Selected=Light | Selected=Dark** only; chrome bound on the masters to semantic tokens.
- Switch stays **State=On | State=Off** only; track/thumb bound on the masters.
- No separate Appearance demo frames — theming is on the masters; Product **page** Light/Dark mode restyles instances.
- Components republished; Product instances use Selected-only Segmented with equal half-width cells.
- **Product Appearance wiring:** cleared Device-level mode locks (188). Each **page** sets `2 · Semantic / Color` — Dark everywhere except `Setting · Appearance Light - UI` (Light). Page Properties theme switcher drives bound chrome.
- Bound previously hardcoded Screen master chrome (~138 fills/strokes on Editors, sheets, Run labels, Home/Settings leftovers) to semantic `bg` / `surface` / `fg` / `mute` / `line` / `on-chrome` so page Light/Dark actually flips them.
- Follow-up: rebound leftover sheet Field strokes; remapped Run `color/neutral/white` → `color/on-chrome` and unbound Run Device fills → `color/phase/*`. In Components: Stepper fields, Outlined button fills, Phase Chip Inactive fills/text, Text Field stroke, Bottom Sheet handle → semantic (republish Components, then Update in Product). Run phase UIs stay phase-colored by design — they will not cream-flip with Appearance.
- Run chrome that must **not** follow Appearance: Progress uses Components `Progress / Type=On chrome` (white track/indicator). Up-next strip uses fixed black @ 0.18 (same as app) — not `color/surface`. Both stay stable when the page theme flips.
