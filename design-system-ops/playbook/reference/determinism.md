# Determinism split

**AI authors contracts; Check! refuses; Monitor only displays.**

That one line is the authority model for this kit.

## Three jobs

| Job | Who | What |
| --- | --- | --- |
| Author once | Human (+ AI assist) | Intent interview, proposed contract stubs, pairing decisions |
| Enforce forever | Check! / offline lanes / live Bridge | Same inputs → same pass/fail; never invent Agree |
| Observe | Figma Console Monitor (shipping or Lab) | Show the last gate receipt; never re-judge or ship either board |

## Intent vs profile

- `ds.intent.json` — audit of human answers (maturity choice, clone URL, pairing bar). **Check! never reads it. Never re-interview during Check!.**
- `ds.profile.json` — compiled runtime policy (paths, keys, lanes). Agents and gates read this.

## Contracts as refuse layer

- Machine-readable pairing records under `paths.contractsDir`.
- `opsStatus: proposed` = draft (from `bin/propose-contracts.mjs` or an agent). **Fails** the contracts lane until a human sets `opsStatus: accepted` and pairs Bridge evidence.
- Unpaired `figma.source: figma` without `nodeId` is a finding — never invent Agree.
- Schema: `templates/contracts/schema.json`.

## Status pack (receipt)

After contracts / system-status lanes, write `.tmp/check-status-pack.json` shaped by `templates/system/status-pack.schema.json`:

- Per lane: `pass` | `fail` | `deferred` | `not-checked` | `skipped`
- Optional `blockers[]` and `findings[]` with codes
- Packs and Monitor sync (shipping **or** Lab) are **display only** — not Agree truth. See [monitor.md](monitor.md).

## Golden fixtures

From the kit root:

```bash
npm run test:fixtures
```

Held-constant cases under `fixtures/check/`:

| Case | Expect |
| --- | --- |
| `infancy` | no contracts → contracts lane skipped / exit 0 |
| `proposed` | proposed stub → fail + `proposed-unaccepted` |
| `paired` | accepted + nodeId → pass |

Same inputs must keep producing the same shape.

## Propose stubs

```bash
node bin/propose-contracts.mjs --target <dsRoot> --name Button
```

Writes proposed contracts for human accept. Does not invent `figma.nodeId`.
