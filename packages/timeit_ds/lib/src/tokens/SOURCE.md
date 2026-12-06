# Foundations token source

| | |
| --- | --- |
| Figma | [TimeIt - Design System - Foundations](https://www.figma.com/design/jr4P6fM9lFaP3hBpxiA2sL) |
| File key | `jr4P6fM9lFaP3hBpxiA2sL` |
| Config | `tokens.config.json` (package root) |
| DTCG dump (canonical) | `figma/foundations.tokens.json` |
| Monitor discovery copy | `../../../src/tokens/foundations.tokens.json` (Console Monitor only indexes `src/tokens/*.tokens.json`) |

## Keep dumps current (required)

After **any** Foundations variable change or library publish:

1. Desktop Bridge open on Foundations.
2. `figma_export_tokens` with `strategy: "replace"` → `lib/src/tokens/figma/foundations.tokens.json` (or zero-arg if config resolves).
3. `npm run sync:tokens` from `packages/timeit_ds` — mirrors canonical → Monitor path and sanity-checks link tokens.
4. Diff Dart modules (`color_primitive.dart` / `color_semantic.dart`) against resolved values when colors moved.

**Check!** must do steps 2–3 before finishing Figma lanes. Skipping this is what produced Monitor `untracked-variable` for `color/accent/link` and `color/link`.

```bash
cd packages/timeit_ds
npm run sync:tokens
```
