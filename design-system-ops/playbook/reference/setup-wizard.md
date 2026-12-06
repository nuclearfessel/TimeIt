# Setup wizard

## In plain terms

The setup wizard is a short interview that prepares a folder for design-system-ops.

It asks where your system is today (Figma-only, partial, or Figma + code unpaired), where files should live, and a few preferences. Then it writes:

1. **`ds.intent.json`** — a record of your answers (audit trail). **Check! never reads it** and must not re-interview.
2. **`ds.profile.json`** — the settings file the agent and gates actually use for paths, Figma keys, and which checks are on.

Authority split: **AI authors contracts; Check! refuses; Monitor only displays** — [determinism.md](determinism.md).

Optionally it can copy a repo from GitHub/GitLab into that folder, and optionally lay down ops templates (`apply-templates`).

You still say **Check!**, **New!**, and **Go!** yourself when you mean them.

## How to launch

From the **kit** root:

```bash
node bin/setup-wizard.mjs --target <folder>
npm run setup -- --target <folder>
```

Useful flags:

| Flag | Meaning |
| --- | --- |
| `--target <dir>` | Folder to set up (ops-home or existing DS) |
| `--clone <git-url>` | Clone into target if it is empty/missing |
| `--yes` | Apply templates after writing files |
| `--force` | Allow overwriting existing intent/profile |
| `--dry-run` | Print what would be written; change nothing |
| `--preset infancy\|partial\|disconnected` | Non-interactive defaults (needs `--target`) |

### Agent interview

If there is no terminal UI, say:

> Run the setup wizard. Interview me and write `ds.intent.json` and `ds.profile.json`.

Follow this file’s question list; write the same artifacts; do not run Check!/New!/Go! unless the human says those commands.

## Questions (map to files)

| Ask (plain language) | Intent field | Profile effect |
| --- | --- | --- |
| Name of the system | `name` | `name` |
| Figma-only / partial / unpaired both sides | `maturityChoice`, `mode` | `maturity`; seed + `--mode` |
| Target folder | `targetPath` | write location |
| Optional git URL | `cloneUrl` | clone then write |
| Remote ready for push? | `remoteReady` | ship soft-skip guidance |
| Figma Foundations / Components keys | `figma.*` | `figma.*` (or placeholders) |
| Stack hint | `stackHint` | `stack` |
| Foundations / Components / both | `emphasis` | guidance only |
| Composition allowlist prefixes | `compositionAllowlistPrefixes` | `figma.compositionAllowlistPrefixes` |
| Confirm `_` / `.` unpublished | `unpublishedPrefixAck` | reminder; gate rules unchanged |
| Pairing bar | `pairingBar` | post-setup guidance |
| Monitor reporting | `monitor`, `lanesDesired` | `lanes.monitor` (+ other lanes) |

Runtime checks read **`ds.profile.json` only**.

## Conflicts

- User picks Figma-only but the target already looks like a full code repo → stop and confirm before greenfield.
- Clone into a non-empty folder → refuse; use the existing tree or pick another path.
- Missing Figma keys → write placeholders; fill from Desktop Bridge later.

## After setup

1. Pair contracts for what you care about first (`pairingBar`).
2. Human says **Check!** when ready (Figma-first if infancy — see `check-gate.md`).
3. Human says **Go!** to ship; if `remoteReady` is false, soft-skip push (`ship-commands.md`).

Outcome guides: [`design-only.md`](design-only.md), [`connect-existing.md`](connect-existing.md).
