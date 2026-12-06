# Design-only / Figma-only (Infancy)

## In plain terms

You mostly have **Figma**, not a product code repo (and maybe nothing on GitHub/GitLab yet). Ops still needs a small folder to live in.

**Easiest path:** run the [setup wizard](setup-wizard.md) and pick “Mostly Figma only”:

```bash
node bin/setup-wizard.mjs --target <opsHome> --preset infancy --yes
```

Or say: “Run the setup wizard for a Figma-only system.”

## Manual ops-home (if you skip the wizard)

Create a thin local folder that is the **target** for this kit (not a UI kit, not product implementation):

1. Make an empty directory (e.g. `my-ds-ops`) beside this kit.
2. `git init` locally. A remote is optional until you are ready to publish.
3. Copy [`templates/profiles/figma-only.example.json`](../../templates/profiles/figma-only.example.json) to `ds.profile.json` in that folder.
4. Set `figma.foundationsFileKey` / `figma.componentsFileKey` from a live Desktop Bridge session (`figma_list_open_files`).
5. From the **kit** root:

```bash
node bin/apply-templates.mjs --mode greenfield --target <opsHome> --profile <opsHome>/ds.profile.json
```

6. Stub contracts under `paths.contractsDir` from published masters; attach `figma.nodeId` via Console MCP when unambiguous.
7. Enable only lanes that apply (`figmaConsole`, usually `contracts` + `systemStatus`; leave code/docs/Storybook lanes off).

## Check!

Use the **Figma-first subset** in [`check-gate.md`](check-gate.md): B0 + Foundations + library inventory + lint known page nodes. Code adherence / consumer / interactions: **Not checked**.

Do not invent Agree from Monitor packs or snapshots. Soft-skip Monitor report if absent.

## Ship with no remote

See [`ship-commands.md`](ship-commands.md): still use `updates-fixes` for day-to-day work. On **Go!**, commit and merge locally; **soft-skip fetch/push** until a remote exists. Say so in the ship report — never pretend a push happened.

## Graduate

- **Infancy → Partial** when a real implementation root appears (new app/package or a discovered repo). Remap `paths.*`, enable matching lanes, use `--mode fill-gaps` as needed.
- Keep contracts as the pairing record; once both sides exist, neither Figma nor code alone wins — see health-truth rules in the Guide / hard rules.

## Related

- [`maturity.md`](maturity.md) — classify Infancy
- [`profile-adapters.md`](profile-adapters.md) — `stack: figma-only`, `exportStrategy: none`
- [`connect-existing.md`](connect-existing.md) — when Figma **and** code already exist but parity is weak (Disconnected)
