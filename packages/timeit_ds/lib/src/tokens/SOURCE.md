# Foundations token source

| | |
| --- | --- |
| Figma | [TimeIt - Design System - Foundations](https://www.figma.com/design/jr4P6fM9lFaP3hBpxiA2sL) |
| File key | `jr4P6fM9lFaP3hBpxiA2sL` |
| DTCG dump (canonical) | `figma/foundations.tokens.json` |
| Monitor discovery copy | `../../../src/tokens/foundations.tokens.json` (Console Monitor only indexes `src/tokens/*.tokens.json`) |
| Export | 2026-12-06 via Figma Console `figma_export_tokens` + Bridge resolve |

Re-export after Foundations publishes:

```text
# Desktop Bridge on Foundations, then:
figma_export_tokens → replace figma/foundations.tokens.json
# Copy into src/tokens/ for Monitor live token audit
# Diff Dart modules against resolved values
```

Check! 2026-12-06: `3 · Component / Color` Dark mode aliases → Semantic chrome. Foundations republished + Components rebound. Monitor profile: `figma-console-monitor/shared/profiles/timeit-ds.check.json` (active).
