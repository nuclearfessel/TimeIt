# Components library ↔ code drift

Audit date: **2026-12-06** (phased rebuild pass). Scope: Figma Components `Od2k1UKepsn9MCVPH6nyiu` masters vs `packages/timeit_ds` + shipping `app/` usage. **App/code is SoT.**

Companion: `docs/ds-userflow-drift.md` (product Screen library).

## Snapshot

| Bucket | Count | Meaning |
| --- | --- | --- |
| Figma masters (sets + standalone) | ~28 | Including Outlined/Text buttons, Card/Grouped, Phase Chip/Inactive |
| Contracts | 24 | One contract can cover multiple Figma masters (Button, Card, PhaseChip) |
| Visually aligned (library atoms) | ~22 | Sheet Option → FAB pass complete; pending **publish** into Product flow |
| Residual / publish-gated | ~4 | Flow still on old instances; Foundations Icon publish; Outlined font unavailable in Figma |
| Known intentional / won’t-fix | focus variants; semantic warning/success colors; Foundations “no components” except Icon / … | See AGENTS.md Check! won’t-fix |

**Verdict:** Library atom rebuild list from the 2026-12-06 audit is **done**. Foundations + Components were **republished** (owner). Product user flow got a surgical refresh (FAB 56, Sharp glyphs, Empty mark 112, sheet type, Simple Stepper instance) — see `docs/ds-userflow-drift.md`. Still accept **Update library** in the Product file so the official cache matches.

## Mapping (contract → live Figma node)

| Figma master | Id | Covered by |
| --- | --- | --- |
| Button / Outlined | `3:41` | `Button.contract.json` |
| Button / Text | `3:42` | `Button.contract.json` |
| Card / Grouped | `1:152` | `Card.contract.json` |
| Phase Chip / Inactive | `27:427` | `PhaseChip.contract.json` (active set `1:172`) |
| Segmented Control | `27:406` | `SegmentedControl.contract.json` |
| FAB / Extended | `27:311` | `FabExtended.contract.json` |

## Fixed this pass (was Red → Green)

| Component | Id | Fix |
| --- | --- | --- |
| Sheet Option | `14:243` | Semibold 16 title + Medium 13 subtitle |
| Bottom Sheet | `14:261` | pad `8/12/8/20`; nests Sheet Option rows |
| Phase Chip active | `1:172` | Semibold 14 |
| Phase Chip / Inactive | `27:427` | phase-colored border + Semibold 14 |
| Empty State mark | `23:25` / `14:352` | 112×112 brand PNG |
| Phase Band | `1:173` | digits **40** |
| Stepper | `25:185` | Material Symbols **Sharp** −/+ |
| Phase Row | `14:373` | Sharp drag/close |
| FAB / Extended | `27:311` | height **56**, Sharp add, padX 22 |

Also earlier: Buttons state overlays (`TimeItOverlays`), Segmented pill set `27:406`, section 4×2 grids.

## Yellow — still watch (same idea, publish or spot-check)

| Component | Notes |
| --- | --- |
| **Icon Button / Icon instances** | Sharp in Components; Foundations publish → re-instance in flow. Outlined weight unavailable in Figma → Sharp is the library stand-in. |
| **Segmented / Buttons / FAB** in Product flow | Masters fixed; Screen library may still hold pre-publish instances until Components publish + nested swap. |
| **Text Link / Text Field / App Bar** | Structurally OK; spot-check padding vs tokens after publish. |
| **Dialog / Dropdown** | Pattern match; density / custom menu vs Material — OK for v1. |

## Green — treat as aligned (library)

Sheet Option, Bottom Sheet, Phase Chip (+ Inactive), Empty State, Phase Band, Stepper icons, Phase Row icons, FAB Extended (56), Segmented `27:406`, Button overlays, Switch, List Row, Slider, Snackbar, Timer Digits, Card metrics, Progress structure.

## Working order — next (not library atom rebuild)

1. In Product user flow: **Update** Foundations + Components in the Libraries panel (clears stale key cache).
2. Advanced Screen master / add-phase / wheels — see `docs/ds-userflow-drift.md`.
3. Spot-check Run phase band + delete Dialog after library Update.

## Out of scope here

Product Screen library / Advanced editor / wheels / add-phase composition — `docs/ds-userflow-drift.md`.
