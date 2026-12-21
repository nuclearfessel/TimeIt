# TimeIt connection to Do-It Suite DS

The design system itself lives in [`nuclearfessel/Do-It-Suite-DS`](https://github.com/nuclearfessel/Do-It-Suite-DS)
(`D:\ClaudeLocalExperiments\Do-It-Suite-DS`). This folder is TimeIt’s app-side connection only.

TimeIt is native, so the apps mainly consume **tokens** from that system. The Flutter DS components are not imported. Native components live in Compose and SwiftUI and read the generated tokens.

| File | Role |
| --- | --- |
| `foundations.tokens.json` | Snapshot of the Foundations DTCG dump used to generate native tokens in CI and when the sibling DS repo is absent |
| `figma-only.json` | Tokens that stay in the dump for Figma chrome and must not be generated into Kotlin/Swift |

`tools/tokens/gen_tokens.py` prefers the sibling dump at
`../Do-It-Suite-DS/lib/src/tokens/figma/foundations.tokens.json` when that repo is present, then falls back to this snapshot.

After every Foundations publish, keep CI’s vendored dump hash-matched with the sibling DS dump:

```bash
# from Do-It-Suite-DS, after figma_export_tokens + npm run sync:tokens
copy lib\src\tokens\figma\foundations.tokens.json ..\Timed\design-system\foundations.tokens.json
# from Timed
python tools/tokens/gen_tokens.py
python tools/tokens/gen_tokens.py --check
```

`gen_tokens.py` emits `TimeItDomain` from `4-domain-timeit` and skips ShopIt/MeasureIt domain collections. Keep `tools/tokens/overrides.json` extras empty once Foundations carries those values. Composed type lives only in `tools/tokens/text-styles.json` (not the DTCG dump).

Figma libraries: Foundations `jr4P6fM9lFaP3hBpxiA2sL`, Components `Od2k1UKepsn9MCVPH6nyiu`.
Product user flow stays in TimeIt: `kIMFDhPsFzdv7NhEn4FTWT`.
