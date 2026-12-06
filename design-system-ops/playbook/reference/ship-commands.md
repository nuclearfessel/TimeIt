# New! and Go!

These words are commands. Quoting them while defining or explaining is not a command.

**`New!`** and **`Go!`** are case-sensitive and include the exclamation mark.

Default integration branch: profile `defaultBranch` (`main` or `master`) when operating a target DS. When the workspace is this ops kit, use the kit’s default branch.

All day-to-day work uses **`updates-fixes`** — the same branch **New!** creates — even when the user never says **New!**. See `templates/cursor-rules/work-on-branches.mdc`.

**Never** New! / Go! the Figma Console Monitor app. ds-ops may report status packs into it; only the target design system (or this kit when that is the task) ships.

## New!

When the user says **New!**:

1. Fetch and check out the latest default branch **when a remote exists**. If there is no remote (common for Infancy ops-home), use the local default branch and say that fetch was soft-skipped.
2. Create branch `updates-fixes` from that default and switch to it.
3. If `updates-fixes` already exists, delete the local branch and recreate it from the latest default. If that would discard uncommitted work, stop and say so.
4. Confirm you are on `updates-fixes`, then continue the request.

Leave unrelated dirty files unstaged.

## Work on updates-fixes

Before the first edit in a task (unless the user holds off):

1. `git branch --show-current`
2. If not on `updates-fixes`: check out the existing local branch, or create it from the latest default.
3. Do not invent other feature branch names. Do not commit on the default branch.

**New!** still means “start fresh” (recreate from latest default). Everyday work without **New!** reuses `updates-fixes`.

## Go!

When the user says **Go!**, finish the current work (commit, merge, push, optional release, branch cleanup). Scope down only if the user says so (e.g. `docs only`, `no release`).

Applies only to the **target design system** (or this kit when that is the workspace). Do not stage paths from `figma-console-monitor` or `figma-console-monitor-lab`.

1. On `updates-fixes`: build published packages if this session changed them (profile-defined); commit with status/diff/log protocol; no secrets, no `.tmp/`, no empty commit, no unrelated dirty files.
2. Merge into the default branch (PR or local merge). Do not force-push default.
3. Push the default branch **when a remote is configured**. If there is no remote, soft-skip push and say so — do not invent a remote or pretend push succeeded. (Design-only ops-home: see [`design-only.md`](design-only.md).)
4. Release/tag only when consumer package impact (or the user asked).
5. Delete every other local/remote branch **in that repo only** except default (+ keep tags). Skip remote branch deletes when there is no remote.
6. Report SHAs, push (or soft-skip), release status, deleted branches.

If **Check!** + **Go!** together: **Check!** first; stop ship on gate failure unless the user ordered otherwise.
