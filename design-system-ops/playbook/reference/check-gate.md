# Check! gate

Quoting “Check!” while explaining is not a command. When the user runs **Check!**:

**AI authors contracts; Check! refuses; Monitor only displays.**  
Do **not** re-run the setup interview. Do **not** read `ds.intent.json` as truth — only `ds.profile.json` + contracts + live Bridge. See [determinism.md](determinism.md).

## Always

1. Use **Figma Console MCP** (`user-figma-console`), never official Figma MCP for these gates.
2. **Live Bridge only** — `figma_reconnect`, diagnose, list open files; `figma_get_variables` with `refreshCache: true` before Foundations audit. No packs/snapshots as truth.
3. Enable toolsets: inspect, components, parity, docs, extraction, variables, assets (+ debug if needed).
4. Fix findings you can (all severities). Defer only with blockers. Proposed contracts (`opsStatus: proposed`) fail until a human accepts them — never invent Agree.
5. Write `.tmp/check-status-pack.json` (lane receipts) and `.tmp/figma-system-status.json`; refresh system-status/metrics when those lanes are enabled; **report** status into the shipping Monitor or Lab when present (soft-skip if missing). Reporting must not edit or ship either monitor app — see `monitor.md`.

## A. Offline (enabled lanes only)

From target DS root, run profile-enabled scripts (typically `npm run check` after connect/greenfield):

- contracts → lint-tokens → docs → storybook-links → interactions → consumer → system-status

Skip disabled lanes with an explicit Not checked note.

## B. Figma Console MCP

### B0

Reconnect, versions, toolsets, catalog refresh. Both Foundations + Components when profile lists them.

### Figma-first subset (infancy)

B0 + Foundations audit/report (`forceRefresh`) + library inventory + lint known page node ids from profile when present. Code adherence / consumer / interactions: Not checked.

### Full breadth (partial / disconnected / wired)

- B1 lint WCAG+design-system+layout on contract nodes + composition pages from profile  
- B2 Foundations token architecture (tokens-only false positives allowed as sole Foundations deferrals)  
- B3 design↔code adherence via adapters; audit **consumer** dirs only, never library sources as “reimplements”  
- B4 composition adherence on **instance** galleries only (never pattern master page roots)  
- B5 docs controls sanity when applicable  
- B6 no layout shift across variants/states when UI exists  

Library parity: fail on published `figmaOnly` masters that are not composition allowlist and not `_`/`.` prefixed.

## C. Status + monitor

Record live outcomes into `.tmp/check-status-pack.json` (schema: `templates/system/status-pack.schema.json`); `check:system-status`; **report** packs into the shipping Monitor or Lab when present (soft-skip if absent). Packs are display-only. Do not edit or ship either monitor — see `monitor.md`.

## Burn report

List every finding (critical/warning/info): fixed, deferred+blocker, or still open.
