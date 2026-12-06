# Maturity inventory

## Inventory checklist

**Figma (Bridge)**

- [ ] Desktop Bridge connected (`figma_diagnose` / `figma_list_open_files`)
- [ ] Foundations-like file (variables present)
- [ ] Components-like file (component sets / published library)
- [ ] Optional composition pages (Patterns / Recipes / galleries)

**Repo (optional)**

- [ ] Package manager / workspaces
- [ ] Public component exports (any stack)
- [ ] Token artifacts (CSS vars, JS, DTCG, Style Dictionary, other)
- [ ] Docs host (Storybook, Histoire, custom, none)
- [ ] Existing lint/test/a11y
- [ ] `ds.profile.json`, contracts dir, `check*` scripts, agent/repo rules for Check!/New!/Go!
- [ ] System status / metrics artifacts
- [ ] Monitor sibling (`figma-console-monitor` or `figma-console-monitor-lab`) or `FIGMA_CONSOLE_MONITOR_ROOT` / `FIGMA_CONSOLE_MONITOR_LAB_ROOT`

## Classify

| Stage | Rule of thumb |
| --- | --- |
| Infancy | Bridge yes; no usable implementation root |
| Partial | Some implementation + Figma; ops or product lanes missing |
| Disconnected | Figma + code present; parity/ops not wired (Agree unpaired or weak) |
| Wired | Profile + contracts + enabled checks + Figma gate habit + monitor hook |

## Scaffold per missing lane

| Missing | Apply |
| --- | --- |
| Repo | `--mode greenfield` (ops-first) |
| Ops beside rich repo | `--mode connect` |
| Some ops files only | `--mode fill-gaps` |
| Contracts | schema + stubs from Figma masters and/or export map |
| Checks | `templates/scripts/check` via profile paths |
| Agent / repo rules | Check! / New! / Go! / branches with profile file keys |
| Status | system-status + metrics stubs |
| Monitor | `report-monitor` + env/sibling path |

## Graduation

Infancy → Partial when implementation appears.  
Partial / Disconnected → Wired when contracts + enabled checks + live Figma gate + status/monitor are connected.

**Setup paths**

- No usable code / no product host yet → [`design-only.md`](design-only.md) (ops-home + Figma-first Check!).
- Figma + code exist but unpaired → [`connect-existing.md`](connect-existing.md) (connect overlay + pair gradually; never fake Agree).
