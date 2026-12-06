#!/usr/bin/env node
/**
 * Propose contract stubs for human accept.
 * AI/agents may draft; Check! refuses until opsStatus is accepted.
 *
 * Usage:
 *   node bin/propose-contracts.mjs --target <dsRoot> --name Button [--name Card ...]
 *   node bin/propose-contracts.mjs --target <dsRoot> --from-list names.txt
 *
 * Never invents figma.nodeId Agree. Stubs use source=code until a human pairs Bridge node ids.
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))

function arg(name, fallback = null) {
  const i = process.argv.indexOf(name)
  if (i === -1) return fallback
  return process.argv[i + 1] ?? fallback
}

function argsAll(name) {
  const out = []
  for (let i = 0; i < process.argv.length; i++) {
    if (process.argv[i] === name && process.argv[i + 1]) out.push(process.argv[i + 1])
  }
  return out
}

function hasFlag(name) {
  return process.argv.includes(name)
}

function loadProfile(root) {
  const p = path.join(root, 'ds.profile.json')
  if (!fs.existsSync(p)) {
    console.error(`✗ missing ds.profile.json in ${root}`)
    process.exit(1)
  }
  return JSON.parse(fs.readFileSync(p, 'utf8'))
}

function stubFor(name, profile) {
  const fileKey =
    profile.figma?.componentsFileKey || profile.figma?.foundationsFileKey || 'REPLACE_FILE_KEY'
  return {
    name,
    opsStatus: 'proposed',
    taxonomy: 'atom',
    summary: `Proposed stub for ${name} — human must accept and pair before Check! Agree.`,
    figma: {
      source: 'code',
      fileKey,
    },
    props: [],
    behaviors: ['hover', 'focus-visible', 'disabled'],
    docs: {
      summary: `Draft docs for ${name}. Replace after human review.`,
      whenToUse: [`When ${name} is the right control for the job.`],
      whenNotToUse: ['When another system component fits better.'],
      a11y: ['Document name, role, and keyboard behavior before accepting.'],
      do: ['Pair a live Figma nodeId via Desktop Bridge when unambiguous.'],
      dont: ['Invent Agree or nodeIds without Bridge evidence.'],
      related: [],
    },
  }
}

const target = arg('--target')
if (!target) {
  console.error(
    'Usage: node bin/propose-contracts.mjs --target <dsRoot> --name Button [--name Card] [--force]',
  )
  process.exit(1)
}

const root = path.resolve(target)
const profile = loadProfile(root)
const contractsDir = path.join(root, profile.paths?.contractsDir || 'src/contracts')
fs.mkdirSync(contractsDir, { recursive: true })

const names = [...argsAll('--name')]
const listPath = arg('--from-list')
if (listPath) {
  const text = fs.readFileSync(path.resolve(listPath), 'utf8')
  for (const line of text.split(/\r?\n/)) {
    const n = line.trim()
    if (n && !n.startsWith('#')) names.push(n)
  }
}

if (names.length === 0) {
  console.error('✗ provide at least one --name or --from-list')
  process.exit(1)
}

const force = hasFlag('--force')
let wrote = 0
for (const name of names) {
  const safe = name.replace(/[^\w.-]+/g, '')
  const dest = path.join(contractsDir, `${safe}.contract.json`)
  if (fs.existsSync(dest) && !force) {
    console.log(`○ skip exists ${path.relative(process.cwd(), dest)}`)
    continue
  }
  fs.writeFileSync(dest, JSON.stringify(stubFor(name, profile), null, 2) + '\n')
  console.log(`✓ proposed ${path.relative(process.cwd(), dest)} (opsStatus: proposed)`)
  wrote++
}

console.log(`
${wrote} stub(s) written under ${contractsDir}
Human next: review → set opsStatus to "accepted" → attach figma.nodeId via Bridge when pairing.
Check! will refuse proposed stubs until accepted.
`)
