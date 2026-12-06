# design-system-ops logo

**Gauge** (wedge needle): a four-segment status dial for the four maturity stages (Infancy, Partial, Disconnected, Wired), with the needle pointing at Wired.

## Colour treatments
- **colour**: each stage has its own colour: Infancy #F2553D, Partial #F59E0B, Disconnected #9BC53D, Wired #14B86A.
- **accent**: inactive stages grey (#C9C9C2 light / #3A3A3A dark), Wired green #14B86A.

| | Light | Dark |
|---|---|---|
| Needle, hub, wordmark | #111111 | #F4F4F1 |
| Background (tiles, social) | #F4F4F1 | #111111 |

Wordmark: JetBrains Mono ExtraBold (800), outlined, so no font install is needed.

## Files
- `SVG/`, `EPS/`: vector masters, transparent unless named `tile`.
  - `dso-mark-*`: symbol only. `dso-lockup-*`: symbol + name. `dso-wordmark-*`: name only.
  - `colour-light` / `colour-dark` and `accent-light` / `accent-dark`: `-light` files are for light backgrounds, `-dark` for dark ones.
  - `mono-black` / `mono-white` (brand #111111 / #F4F4F1) and `pure-black` / `pure-white` (#000000 / #FFFFFF): one colour; the inactive dial segments are a 32% tint. In the EPS files that tint is pre-mixed for white (black versions) or #111111 (white versions) backgrounds.
  - `dso-mark-tile-{colour|accent}-{light|dark}`: symbol on a solid square, for avatars and app-style icons.
- `PNG/`: transparent exports (mark 512/256/128 px tall; lockup and wordmark 240/120/60 px tall) and solid tiles (1024/512/460/256).
- `Favicon/`: favicon.ico (16/32/48), favicon.svg, PNG sizes, apple-touch-icon.
- `Social/`: 1280x640 GitHub social previews in both treatments (Settings > General > Social preview).
- `Font/`: JetBrains Mono and its SIL Open Font License.

## README header (switches with GitHub light/dark mode)
```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/SVG/dso-lockup-colour-dark.svg">
  <img alt="design-system-ops" src="docs/brand/SVG/dso-lockup-colour-light.svg" height="56">
</picture>
```
