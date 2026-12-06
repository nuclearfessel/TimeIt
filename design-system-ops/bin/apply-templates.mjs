#!/usr/bin/env node
/**
 * Apply design-system-ops templates to a target DS root.
 *
 * Usage:
 *   node bin/apply-templates.mjs --mode greenfield|connect|fill-gaps --target <dir> [--profile <json>] [--force]
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const kitRoot = path.resolve(__dirname, '..')

function arg(name, fallback = null) {
  const i = process.argv.indexOf(name)
  if (i === -1) return fallback
  return process.argv[i + 1] ?? fallback
}

function hasFlag(name) {
  return process.argv.includes(name)
}

function copyFile(src, dest, { force }) {
  if (fs.existsSync(dest) && !force) {
    console.log(`○ skip exists ${path.relative(process.cwd(), dest)}`)
    return false
  }
  fs.mkdirSync(path.dirname(dest), { recursive: true })
  fs.copyFileSync(src, dest)
  console.log(`✓ write ${path.relative(process.cwd(), dest)}`)
  return true
}

function copyDirFiles(srcDir, destDir, { force, filter }) {
  if (!fs.existsSync(srcDir)) return
  for (const entry of fs.readdirSync(srcDir, { withFileTypes: true })) {
    const s = path.join(srcDir, entry.name)
    const d = path.join(destDir, entry.name)
    if (entry.isDirectory()) copyDirFiles(s, d, { force, filter })
    else if (!filter || filter(entry.name, s)) copyFile(s, d, { force })
  }
}

const mode = arg('--mode', 'fill-gaps')
const target = arg('--target')
const profilePath = arg('--profile')
const force = hasFlag('--force')

if (!target) {
  console.error('Usage: --mode greenfield|connect|fill-gaps --target <dsRoot> [--profile <file>] [--force]')
  process.exit(1)
}

const targetRoot = path.resolve(target)
if (mode === 'greenfield') {
  fs.mkdirSync(targetRoot, { recursive: true })
} else if (!fs.existsSync(targetRoot)) {
  console.error(`✗ target does not exist: ${targetRoot} (use --mode greenfield to create)`)
  process.exit(1)
}

const scriptsDest =
  mode === 'connect' && profilePath
    ? (() => {
        try {
          const p = JSON.parse(fs.readFileSync(path.resolve(profilePath), 'utf8'))
          return path.join(targetRoot, p.paths?.scriptsDir || 'scripts/check')
        } catch {
          return path.join(targetRoot, 'scripts/check')
        }
      })()
    : path.join(targetRoot, 'scripts/check')

const contractsDest =
  mode === 'connect' && profilePath
    ? (() => {
        try {
          const p = JSON.parse(fs.readFileSync(path.resolve(profilePath), 'utf8'))
          return path.join(targetRoot, p.paths?.contractsDir || 'src/contracts')
        } catch {
          return path.join(targetRoot, 'src/contracts')
        }
      })()
    : path.join(targetRoot, 'src/contracts')

const systemBase =
  mode === 'connect' && profilePath
    ? (() => {
        try {
          const p = JSON.parse(fs.readFileSync(path.resolve(profilePath), 'utf8'))
          const snap = p.paths?.systemStatusSnapshot || 'src/system/system-status.snapshot.json'
          return path.join(targetRoot, path.dirname(snap))
        } catch {
          return path.join(targetRoot, 'src/system')
        }
      })()
    : path.join(targetRoot, 'src/system')

console.log(`Applying mode=${mode} → ${targetRoot}`)

if (mode === 'greenfield') {
  copyFile(
    path.join(kitRoot, 'templates/greenfield/package.json'),
    path.join(targetRoot, 'package.json'),
    { force },
  )
  copyFile(
    path.join(kitRoot, 'templates/greenfield/README.md'),
    path.join(targetRoot, 'README.md'),
    { force },
  )
}

// Profile
const profileDest = path.join(targetRoot, mode === 'connect' ? 'ds.profile.json' : 'ds.profile.json')
if (profilePath) {
  copyFile(path.resolve(profilePath), profileDest, { force })
} else if (mode === 'greenfield') {
  copyFile(
    path.join(kitRoot, 'templates/profiles/figma-only.example.json'),
    profileDest,
    { force },
  )
}

// Contracts schema + stub example
copyFile(
  path.join(kitRoot, 'templates/contracts/schema.json'),
  path.join(contractsDest, 'schema.json'),
  { force },
)
copyFile(
  path.join(kitRoot, 'templates/contracts/stub.contract.json.example'),
  path.join(contractsDest, 'stub.contract.json.example'),
  { force },
)

// Check scripts
copyDirFiles(path.join(kitRoot, 'templates/scripts/check'), scriptsDest, { force })

// Optional IDE rules (Cursor .cursor/rules when templates exist)
copyDirFiles(path.join(kitRoot, 'templates/cursor-rules'), path.join(targetRoot, '.cursor/rules'), {
  force,
})

// System stubs + Check! status pack schema (display/report only)
copyFile(
  path.join(kitRoot, 'templates/system/system-status.snapshot.json'),
  path.join(systemBase, 'system-status.snapshot.json'),
  { force },
)
copyFile(
  path.join(kitRoot, 'templates/system/metrics/latest.json'),
  path.join(systemBase, 'metrics/latest.json'),
  { force },
)
copyFile(
  path.join(kitRoot, 'templates/system/status-pack.schema.json'),
  path.join(systemBase, 'status-pack.schema.json'),
  { force },
)

// Connect: ensure package.json has check scripts without wiping
if (mode === 'connect') {
  const pkgPath = path.join(targetRoot, 'package.json')
  if (fs.existsSync(pkgPath)) {
    const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf8'))
    pkg.scripts = pkg.scripts || {}
    const relScripts = path.relative(targetRoot, scriptsDest).replace(/\\/g, '/')
    const add = {
      'check:contracts': `node ${relScripts}/contracts.mjs`,
      'check:lint-tokens': `node ${relScripts}/lint-tokens.mjs`,
      'check:docs': `node ${relScripts}/docs.mjs`,
      'check:storybook-links': `node ${relScripts}/storybook-links.mjs`,
      'check:interactions': `node ${relScripts}/interactions.mjs`,
      'check:consumer': `node ${relScripts}/consumer.mjs`,
      'check:figma': `node ${relScripts}/figma.mjs`,
      'check:figma-rest': `node ${relScripts}/figma-rest.mjs`,
      'check:system-status': `node ${relScripts}/system-status.mjs`,
      'check:report-monitor': `node ${relScripts}/report-monitor.mjs`,
    }
    let changed = false
    for (const [k, v] of Object.entries(add)) {
      if (!pkg.scripts[k] || force) {
        pkg.scripts[k] = v
        changed = true
      }
    }
    if (!pkg.scripts.check || force) {
      pkg.scripts.check =
        'npm run check:contracts && npm run check:lint-tokens && npm run check:docs && npm run check:storybook-links && npm run check:interactions && npm run check:consumer && npm run check:system-status'
      changed = true
    }
    if (changed) {
      fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + '\n')
      console.log(`✓ updated package.json check scripts`)
    } else {
      console.log(`○ package.json check scripts already present`)
    }
  }
}

console.log('✓ apply-templates done')
