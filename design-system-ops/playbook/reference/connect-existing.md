# Connect existing (Disconnected / Carbon-class)

## In plain terms

You already have **Figma and code**, but they are not wired together for health checks yet. This kit overlays ops (profile, contracts, checks) without rewriting your UI.

**Easiest path:** run the [setup wizard](setup-wizard.md) and pick “Figma and code both exist, but they are not paired yet.” You can paste a GitHub/GitLab URL to clone into an empty folder, or point at a local clone.

```bash
node bin/setup-wizard.mjs --target <dsRoot> --preset disconnected --yes
# or: --clone <git-url> into an empty target
```

If there is **no usable code** yet, use [`design-only.md`](design-only.md) instead.

## Unpaired parity

Disconnected here means: product Figma and product code are real; contracts/ops/Check! habit are not wiring them together yet.

1. Inventory **Desktop Bridge** and the **code tree** (GitHub, GitLab, or local).
2. Classify **Disconnected** (not Infancy).
3. Draft `ds.profile.json` from [`templates/profiles/disconnected.example.json`](../../templates/profiles/disconnected.example.json) (or use the wizard): map `componentsDirs`, tokens, docs, Figma keys. Prefer an `ops/` (or similar) `contractsDir` so product sources stay untouched.
4. Apply `--mode connect` from the kit root — overlay only.
5. Pair contracts **identity-by-identity**; attach `figma.nodeId` via Console MCP when unambiguous.
6. Enable Agree/adherence lanes only where pairing exists. Unpaired published masters are real findings or explicit deferrals with blockers — **never invent Agree**.
7. Run enabled **Check!** lanes (full breadth as applicable). Burn overlay-fixable findings.
8. Move toward **Wired** as pairing coverage, check habit, and monitor hook land.

At Disconnected/Wired, neither Figma nor code alone wins: the **contract** is the shared definition; Bridge and code are how each side is sampled.

## Do

1. Map trees into `ds.profile.json` (`stack`, paths, export strategy, docs, tokens, Figma keys).
2. Apply `--mode connect` overlay: profile, contracts schema, check scripts, agent/repo rules, system-status stubs, monitor reporter.
3. Add/pair contracts for each public component identity; attach `figma.nodeId` via Console MCP when unambiguous.
4. Wire `npm`/`pnpm`/`yarn` `check` scripts without removing their lint/test.
5. Run enabled Check! lanes; burn overlay-fixable findings; defer product API mismatches with blockers.

## Do not

- Rewrite or restyle their components into another DS
- Force React, Storybook, or CSS custom properties
- Overwrite product sources or docs stories
- Fake Agree for unpaired Figma/code gaps
- Change or ship the Figma Console Monitor app (report packs only — see `monitor.md`)

## Success

Ops connected: profile present, contracts pairing started, Check! runnable, monitor soft-sync available, product code and monitor app untouched.
