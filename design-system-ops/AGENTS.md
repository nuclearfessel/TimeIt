# Agent instructions

**You are running design-system ops — not building a UI kit.**  
Change the **target design-system repository** (or this ops kit when the task is the kit itself). Simple DS is only one adapter example.

**AI authors contracts; Check! refuses; Monitor only displays.**  
Do not re-interview during Check!. Read `ds.profile.json` for runtime policy — `ds.intent.json` is an audit trail only. See [`playbook/reference/determinism.md`](playbook/reference/determinism.md).

## Load order

1. This file.
2. [`playbook/README.md`](playbook/README.md).
3. Refs under [`playbook/reference/`](playbook/reference/) as needed — do not invent steps that contradict them:
   - `maturity.md` — Infancy / Partial / Disconnected / Wired
   - `setup-wizard.md` — interview / CLI that writes intent + profile
   - `design-only.md` — Figma-only / no product host (ops-home)
   - `profile-adapters.md` — `ds.profile.json` (runtime); intent is optional companion
   - `connect-existing.md` — Disconnected / unpaired Figma+code
   - `check-gate.md` — **Check!**
   - `determinism.md` — AI authors / Check! refuses / Monitor displays
   - `ship-commands.md` — **New!** / **Go!**
   - `monitor.md` — monitor is report-only
4. Work in the **target DS root**. Keep this kit available (sibling clone is fine) for `bin/setup-wizard.mjs` and `bin/apply-templates.mjs`.

## Attach to a session

Put this repository (or at least `AGENTS.md` + `playbook/`) in the agent’s context / project instructions / working tree. Then tell the agent to follow `AGENTS.md`.

No IDE-specific install is required. The playbook is plain Markdown under `playbook/`.

## Prerequisites

- Node.js ≥ 20
- This kit + the target design-system repo
- For Figma gates: Figma Desktop and **Figma Console MCP / Desktop Bridge** (not the official Figma plugin MCP)
- Optional Monitor board (shipping `figma-console-monitor` or Lab `figma-console-monitor-lab`) for status **reporting only** — see [`monitor.md`](playbook/reference/monitor.md); never edit or ship either

## Operating loop

1. **Inventory** — Bridge first when available (reconnect, diagnose, list open files); then the target repo (if any).
2. **Setup** — prefer the setup wizard / interview ([`setup-wizard.md`](playbook/reference/setup-wizard.md)) before hand-copying an example profile:

```bash
node bin/setup-wizard.mjs --target <dsRoot>
```

   It writes `ds.intent.json` (answers) + `ds.profile.json` (runtime). Optional `--clone <git-url>`; optional apply-templates.
3. **Classify / outcomes** — confirm maturity (`playbook/reference/maturity.md`). No usable code → [`design-only.md`](playbook/reference/design-only.md). Figma + code unpaired → [`connect-existing.md`](playbook/reference/connect-existing.md).
4. **Scaffold / connect** if the wizard did not apply templates (do not restyle product UI):

```bash
node bin/apply-templates.mjs --mode greenfield|connect|fill-gaps --target <dsRoot> --profile <profile.json>
```

5. **Pair contracts** under `paths.contractsDir`; attach `figma.nodeId` via Console MCP when unambiguous. Propose stubs with `bin/propose-contracts.mjs` if needed — humans must set `opsStatus: accepted` before Check! treats them as real. Composition allowlist and `_`/`.` unpublished rules: see `playbook/reference/check-gate.md`. Never invent Agree for unpaired gaps.
6. Obey **user commands** only when the human says them:

| Command | Meaning |
| --- | --- |
| **Check!** | Gate in `playbook/reference/check-gate.md`. Do not commit. |
| **New!** | Recreate branch `updates-fixes` from latest default branch; continue there. |
| **Go!** | Ship the **target DS** (or this kit): commit on `updates-fixes`, merge, push, clean other branches. Never ship `figma-console-monitor` or `figma-console-monitor-lab`. |

Day-to-day work uses **`updates-fixes`** even without **New!** — see `templates/cursor-rules/work-on-branches.mdc` and `playbook/reference/ship-commands.md`.

## Check! (summary)

Full text: [`playbook/reference/check-gate.md`](playbook/reference/check-gate.md).

- Offline: enabled `check*` scripts from the **target** root (often `npm run check`). Never re-run the setup interview; never read intent as truth.
- Figma: Console MCP / Desktop Bridge only.
- Live Bridge for pass/fail; refresh caches before Foundations audits; packs/snapshots are not truth.
- Fix every finding you can (critical, warning, info); defer only with a blocker.
- Write `.tmp/check-status-pack.json` (lane receipts) and `.tmp/figma-system-status.json`; refresh system-status when enabled; report packs to the monitor if present (soft-skip if absent — never claim it updated).

## Hard rules

1. Stack-agnostic — follow `ds.profile.json`, not React/Storybook defaults.
2. Do not invent Figma Agree from monitor packs or System Status snapshots.
3. Do not restyle product components to match another design system.
4. Figma Console Monitor (shipping **and** Lab) is **read/report-only** — no edits, commits, merges, pushes, or releases of either app.
5. Only the target design system (or this kit) ships via **Go!** — never `figma-console-monitor` or `figma-console-monitor-lab`.

## Paths

| Path | Role |
| --- | --- |
| `AGENTS.md` | Entrypoint for coding agents |
| `playbook/` | Ops playbook + detailed references |
| `templates/` | Profiles, schema, check scripts, status stubs |
| `bin/apply-templates.mjs` | Apply ops overlay to a target DS |
