# Ops-first design system (greenfield)

Scaffolded by **design-system-ops**. No UI framework is assumed.

1. Edit `ds.profile.json` (Figma file keys, stack, enabled lanes).
2. Add implementation in any stack when ready; point `paths` + `exportStrategy` at it.
3. Run `npm run check` for offline ops lanes.
4. For the full gate (including Figma Console MCP), have an agent follow the kit’s `AGENTS.md` and run **Check!**.
