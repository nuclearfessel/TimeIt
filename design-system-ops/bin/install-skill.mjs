#!/usr/bin/env node
/**
 * Optional Cursor adapter: copy the host-neutral playbook into ~/.cursor/skills/ds-ops.
 * Canonical docs remain AGENTS.md + playbook/ in this kit.
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const kitRoot = path.resolve(__dirname, '..')
const playbook = path.join(kitRoot, 'playbook')
const wrapper = path.join(kitRoot, 'skill', 'ds-ops', 'SKILL.md')
const dest = path.join(
  process.env.USERPROFILE || process.env.HOME || '',
  '.cursor',
  'skills',
  'ds-ops',
)

function copyDir(from, to) {
  fs.mkdirSync(to, { recursive: true })
  for (const entry of fs.readdirSync(from, { withFileTypes: true })) {
    const s = path.join(from, entry.name)
    const d = path.join(to, entry.name)
    if (entry.isDirectory()) copyDir(s, d)
    else fs.copyFileSync(s, d)
  }
}

if (!fs.existsSync(playbook)) {
  console.error(`✗ missing playbook at ${playbook}`)
  process.exit(1)
}
if (!fs.existsSync(wrapper)) {
  console.error(`✗ missing Cursor wrapper at ${wrapper}`)
  process.exit(1)
}

if (fs.existsSync(dest)) fs.rmSync(dest, { recursive: true, force: true })
fs.mkdirSync(dest, { recursive: true })

// Installed layout: SKILL.md + reference/ (+ playbook README as PLAYBOOK.md)
fs.copyFileSync(wrapper, path.join(dest, 'SKILL.md'))
fs.copyFileSync(path.join(playbook, 'README.md'), path.join(dest, 'PLAYBOOK.md'))
copyDir(path.join(playbook, 'reference'), path.join(dest, 'reference'))

// Rewrite wrapper links so an installed skill is self-contained
const installedSkill = `---
name: ds-ops
description: >-
  Stack-agnostic design-system ops playbook (from design-system-ops).
  Follow PLAYBOOK.md and reference/. Monitor is report-only.
disable-model-invocation: true
---

# ds-ops

Follow **[PLAYBOOK.md](PLAYBOOK.md)** and **[reference/](reference/)**.

Kit entrypoint when the full repo is available: \`AGENTS.md\`.
`
fs.writeFileSync(path.join(dest, 'SKILL.md'), installedSkill, 'utf8')

console.log(`✓ installed ds-ops playbook → ${dest}`)
