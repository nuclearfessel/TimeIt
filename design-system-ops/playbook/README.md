# design-system-ops playbook

Ops layer for design systems. **Not** a UI framework. Simple DS is one adapter example.

**AI authors contracts; Check! refuses; Monitor only displays.** Details: [determinism.md](reference/determinism.md).

Start from the kit root [`AGENTS.md`](../AGENTS.md), then use this folder.

## When operating

1. Read [`AGENTS.md`](../AGENTS.md), then this file, then only the refs you need under [`reference/`](reference/).
2. Inventory **Figma Console MCP / Desktop Bridge** first when available; then the target repo.
3. Prefer the [setup wizard](reference/setup-wizard.md) (`npm run setup`) to write `ds.intent.json` + `ds.profile.json`; otherwise draft the profile by hand.
4. Classify stage → scaffold/connect (if needed) → run **enabled** gate lanes only.
5. Never invent Figma Agree from packs/snapshots. Never rewrite product components to “look like Simple DS.”
6. **Figma Console Monitor (shipping + Lab) is read/report-only.** Soft-sync status packs when present (`figma-console-monitor` or `figma-console-monitor-lab`). Never edit, scaffold into, commit, merge, push, release, or otherwise ship either monitor. Only the target design system ships. See [monitor.md](reference/monitor.md).

## Stages

| Stage | Signal | Action |
| --- | --- | --- |
| Infancy | Bridge libraries; no usable code / no product host | Setup wizard → ops-home; [design-only.md](reference/design-only.md); Figma-first gate |
| Partial | Some code + Figma; gaps | Setup wizard or `fill-gaps`; enabled lanes only |
| Disconnected | Figma + code present; parity/ops unpaired or weak | Setup wizard (optional clone); [connect-existing.md](reference/connect-existing.md); never fake Agree |
| Wired | Profile + contracts + checks + monitor hook | Operate Check! for enabled lanes |

Details: [setup-wizard.md](reference/setup-wizard.md), [maturity.md](reference/maturity.md), [design-only.md](reference/design-only.md), [connect-existing.md](reference/connect-existing.md), [profile-adapters.md](reference/profile-adapters.md).

## Commands (when the human says them)

Quoting these words while explaining is not a command.

- **Check!** → [check-gate.md](reference/check-gate.md) (Figma-first subset if infancy)
- **New!** / **Go!** → [ship-commands.md](reference/ship-commands.md)
- Determinism split → [determinism.md](reference/determinism.md)
- Monitor report → [monitor.md](reference/monitor.md)

## Kit CLIs

From the kit root:

```bash
node bin/setup-wizard.mjs --target <dsRoot>
node bin/apply-templates.mjs --mode greenfield|connect|fill-gaps --target <dsRoot> --profile <profile.json>
node bin/propose-contracts.mjs --target <dsRoot> --name Button
npm run test:fixtures
```

## Hard rules

- Stack-agnostic: no required React, Storybook, or CSS-vars; capabilities follow the profile.
- Live Bridge only for Figma pass/fail; reconnect + `refreshCache` before Foundations audit.
- Burn findings you can fix; defer with blockers (tokens-only Foundations false positives, product API mismatches on disconnected systems).
- Soft-skip monitor if absent; do not pretend monitor updated.
- Never change the Figma Console Monitor codebase or ship it via New!/Go!/Check!; report packs only.
