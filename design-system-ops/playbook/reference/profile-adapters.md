# Profile adapters (`ds.profile.json`)

The profile is the **only** place stack-specific paths and capabilities live for runtime checks.

**Intent companion:** the setup wizard may also write `ds.intent.json` — a record of interview answers (maturity choice, clone URL, pairing bar, and so on). Agents and Check! lanes read **`ds.profile.json`**, not intent. Check! must never re-interview. See [`setup-wizard.md`](setup-wizard.md) and [`determinism.md`](determinism.md).

## Required-ish fields

```json
{
  "name": "my-ds",
  "maturity": "infancy|partial|disconnected|wired",
  "stack": "figma-only|react|web-components|vue|svelte|mixed|unknown",
  "defaultBranch": "main",
  "figma": {
    "foundationsFileKey": "",
    "componentsFileKey": "",
    "recipesPageNodeId": null,
    "patternsPageNodeId": null,
    "compositionAllowlistPrefixes": ["Form", "Card Grid", "Hero", "Panel", "Page"]
  },
  "paths": {
    "contractsDir": "src/contracts",
    "componentsDirs": [],
    "tokensGlobs": [],
    "docsConfig": null,
    "consumerDirs": [],
    "scriptsDir": "scripts/check",
    "systemStatusSnapshot": "src/system/system-status.snapshot.json",
    "metricsJson": "src/system/metrics/latest.json",
    "metricsTs": "src/system/metrics/latest.ts"
  },
  "exportStrategy": "index-exports|custom-elements-manifest|package-exports|manual|none",
  "docs": { "system": "storybook|histoire|custom|none", "titlePrefix": null },
  "tokens": { "format": "css-vars|js|dtcg|style-dictionary|other" },
  "lanes": {
    "contracts": true,
    "lintTokens": true,
    "docs": false,
    "storybookLinks": false,
    "interactions": false,
    "consumer": false,
    "systemStatus": true,
    "figmaConsole": true,
    "monitor": true
  },
  "monitor": {
    "rootEnv": "FIGMA_CONSOLE_MONITOR_ROOT",
    "labRootEnv": "FIGMA_CONSOLE_MONITOR_LAB_ROOT",
    "siblingName": "figma-console-monitor",
    "siblingNames": ["figma-console-monitor", "figma-console-monitor-lab"]
  },
  "classPrefixes": []
}
```

## Lane enablement

Run offline lanes only when `lanes.<name>` is true **and** required paths exist. Otherwise report `Not checked` with reason — do not fail infancy for missing Storybook.

## Export discovery

| `exportStrategy` | How checks list public components |
| --- | --- |
| `index-exports` | Parse `export { Name }` from entry files under `componentsDirs` |
| `custom-elements-manifest` | Read CEM JSON path from profile |
| `package-exports` | Package `exports` / entrypoints |
| `manual` | Explicit list in profile |
| `none` | Figma stubs only |

## Simple DS

See `templates/profiles/simple-ds.example.json` — React + Storybook + CSS vars adapter. Do not copy those assumptions into other profiles.
