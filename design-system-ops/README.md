<p align="center">
  <img src="docs/brand/directions/B-gatehouse-hero-light.svg" alt="The ops layer for design systems" width="100%">
</p>

**Docs:** [Site](https://nuclearfessel.github.io/design-system-ops/) · [Guide](https://nuclearfessel.github.io/design-system-ops/guide.html) · [Command cheat sheet](https://nuclearfessel.github.io/design-system-ops/cheatsheet.html)

---

## What this is

This isn’t a component library. It’s a small kit of instructions you give an AI agent so it can *operate* your design system the same way every time — look around, figure out how mature things are, connect Figma and code, check health, and ship — without rebuilding your UI or assuming you’re on React, Storybook, or any particular stack.

Drop `AGENTS.md` and the `playbook/` into the agent’s context and tell it to follow along. A short `ds.profile.json` on *your* system tells it where things live. You’re still in charge of the big verbs: say **Check!** for a health pass, **New!** for a fresh work branch, **Go!** when you’re ready to ship. Figma answers come from a live Desktop Bridge session; anything in the Monitor is just a report.

---

## How the skills work

1. **Plain Markdown, any agent.** Put `AGENTS.md` + `playbook/` in the agent’s context (any IDE or host). Tell it to follow `AGENTS.md`. No product-specific install is required for the skills to run.
2. **The profile is the adapter.** `ds.profile.json` on the **target** design system names that system’s paths, Figma keys, token format, docs host, and which check lanes are on. React, Web Components, Vue, mixed monorepos, or Figma-only — same skills, different profile.
3. **Same loop on every system.** Inventory → classify maturity → profile → scaffold/connect → pair contracts → gate with **Check!** → ship with **New!** / **Go!** when you say so. The agent works in the target DS root; this kit stays available for `bin/apply-templates.mjs`.
4. **Commands are human-gated.** Quoting Check!/New!/Go! while explaining is not a command. The skills only run those gates when you say them.
5. **Health truth is live.** AI authors contracts; Check! refuses; Monitor only displays. Offline checks follow enabled lanes in the profile. Figma pass/fail comes from Figma Console / Desktop Bridge. Monitor packs and snapshots are reports, not truth. The monitor app itself is never edited or shipped.

### Who decides (skills core)

This split is **not** site-only copy. Agents follow it because it lives in the kit itself:

| Role | Where it lives |
| --- | --- |
| **Author** | Setup / propose stubs / pair nodes — soft answers in `ds.intent.json` |
| **Refuse** | [`AGENTS.md`](AGENTS.md), [`check-gate.md`](playbook/reference/check-gate.md), Check! scripts — profile + accepted contracts + live Bridge only |
| **Display** | Shipping Monitor or Lab status packs — reports only ([`monitor.md`](playbook/reference/monitor.md)) |

Full write-up: [`determinism.md`](playbook/reference/determinism.md).

Canonical load order: [`AGENTS.md`](AGENTS.md) → [`playbook/`](playbook/README.md) → the reference you need for the current step.

---

## Install & use

### 1. Prerequisites

- Node.js **≥ 20**
- This kit next to (or reachable from) the **target** design-system repo
- For Figma gates: **Figma Desktop** + **[Figma Console MCP](https://docs.figma-console-mcp.southleft.com/) / Desktop Bridge** — not the official Figma plugin MCP
- Optional Monitor board (shipping or Lab) next to the DS for status **reporting only** — see [monitor.md](playbook/reference/monitor.md); never edit or ship either

### 2. Attach an agent

Add this repo (or at least `AGENTS.md` + `playbook/`) to the agent’s context and tell it to follow [`AGENTS.md`](AGENTS.md).

### 3. Run setup (recommended)

From this kit root, interview (or use a preset) to write `ds.intent.json` + `ds.profile.json`, optionally clone a git URL, and optionally apply templates:

```bash
npm run setup -- --target ../my-ds-ops
# non-interactive example:
node bin/setup-wizard.mjs --target ../my-ds-ops --preset infancy --yes
```

Details: [setup-wizard.md](playbook/reference/setup-wizard.md).

### 4. Or connect manually

From this kit root, pick a mode for the target design system:

```bash
# Figma-first / little or no code
node bin/apply-templates.mjs --mode greenfield --target ../my-ds --profile templates/profiles/figma-only.example.json

# Existing product DS — do not restyle components
node bin/apply-templates.mjs --mode connect --target ../carbon-or-other --profile templates/profiles/disconnected.example.json

# Some ops already present
node bin/apply-templates.mjs --mode fill-gaps --target ../simple-ds --profile templates/profiles/simple-ds.example.json
```

Draft or load `ds.profile.json` at the target root. Enable only applicable lanes. Pair contracts under `paths.contractsDir`; attach `figma.nodeId` via Console MCP when unambiguous.

| Stage | Rule of thumb | Mode |
| --- | --- | --- |
| **Infancy** | Bridge libraries; little or no code | `greenfield` |
| **Partial** | Some code + Figma; gaps | `fill-gaps` |
| **Disconnected** | Rich product DS; weak ops | `connect` |
| **Wired** | Profile + contracts + checks + monitor hook | Operate |

Details: [maturity.md](playbook/reference/maturity.md) · [profile-adapters.md](playbook/reference/profile-adapters.md)

### 4. Check health and ship

Quoting these words while explaining is not a command.

| Command | Meaning |
| --- | --- |
| **Check!** | Gate the design system: offline checks + live Figma Console. Fix findings. Do not commit. |
| **New!** | Recreate branch `updates-fixes` from the latest default branch; continue there. |
| **Go!** | Ship the **target design system**. Never ship `figma-console-monitor` or `figma-console-monitor-lab`. |

```text
Follow design-system-ops AGENTS.md. Connect this existing design system — do not change product components.
```

```text
Classify maturity and draft ds.profile.json.
```

```text
Check!
```

```text
New! then wire contracts for Button and Input.
```

```text
Go!
```

Full gate: [check-gate.md](playbook/reference/check-gate.md) · ship: [ship-commands.md](playbook/reference/ship-commands.md)

---

## Rules for the design system

1. Follow `ds.profile.json` — do not invent React/Storybook defaults the system does not use.
2. Desktop Bridge is live Figma evidence for a check — not a forever single source of truth. Do not invent Agree from monitor packs or System Status snapshots. Once contracts are paired (Disconnected / Wired), neither Figma nor code alone wins; Check! judges both against the contract.
3. Do not restyle product components to match another design system.
4. Figma Console Monitor (shipping **and** Lab) is **read/report-only** — report status packs when present; never edit or ship either app.

---

## License

[MIT](LICENSE.md)
