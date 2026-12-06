# Figma Console Monitor (shipping + Lab)

**AI authors contracts; Check! refuses; Monitor only displays.**

After **Check!**, this kit may **report** a status pack so a running Monitor board shows the receipt. Packs are display-only — never Agree truth. See [determinism.md](determinism.md).

## Plain English

| You want… | Do this |
| --- | --- |
| See Check! on a board | Keep a Monitor sibling (or set an env) next to the design system |
| Use Lab instead of shipping | Set `FIGMA_CONSOLE_MONITOR_LAB_ROOT` (or point the shipping env / `siblingName` at Lab) |
| No Monitor installed | Nothing — Check! soft-skips and still finishes |
| Change Monitor itself | Separate task — not part of DS ops / **Go!** |

Never edit, commit, merge, push, release, or **Go!** either Monitor from a design-system-ops session.

## Two boards

| Board | Put this folder next to your DS | Or set this env |
| --- | --- | --- |
| Shipping (default) | `figma-console-monitor` | `FIGMA_CONSOLE_MONITOR_ROOT` |
| Lab (experiments) | `figma-console-monitor-lab` | `FIGMA_CONSOLE_MONITOR_LAB_ROOT` |

Same report rules for both. If both folders exist, shipping wins unless a Lab env (or profile) points at Lab.

## What Check! does

1. Writes `.tmp/check-status-pack.json` (lane receipt).
2. Merges lane results into the system-status snapshot the board already reads.
3. Calls the Monitor sync API when a board is found.
4. If no board is found → soft-skip. Do **not** claim “monitor updated.”

## Profile (optional)

Defaults are fine for most setups:

```json
"monitor": {
  "rootEnv": "FIGMA_CONSOLE_MONITOR_ROOT",
  "labRootEnv": "FIGMA_CONSOLE_MONITOR_LAB_ROOT",
  "siblingName": "figma-console-monitor",
  "siblingNames": ["figma-console-monitor", "figma-console-monitor-lab"]
}
```

## Agent / implementer notes

Resolve order (`templates/scripts/check/report-monitor.mjs`):

1. `FIGMA_CONSOLE_MONITOR_ROOT` (or `monitor.rootEnv`)
2. `FIGMA_CONSOLE_MONITOR_LAB_ROOT` (or `monitor.labRootEnv`)
3. Sibling `figma-console-monitor`, then `figma-console-monitor-lab`

Chosen root must contain `lib/sync-system-status.js`.

Sync call (all aliases, so shipping + Lab both work):

```js
sync({ dsRoot, sdsRoot, dsRootLegacy })
```

Spawn fallbacks: `scripts/sync-simple-ds-status.mjs` (shipping) → `scripts/sync-fixture-status.mjs` (Lab) → `npm run sync-system-status`. Spawn env sets `DS_ROOT`, `SIMPLE_DS_ROOT`, and `QA_FIXTURE_ROOT` to the target DS.
