#!/usr/bin/env node
import fs from 'node:fs'
import path from 'node:path'
import { abs, fail, laneEnabled, ok, profile, skip, walkFiles } from './_shared.mjs'

if (!laneEnabled('lintTokens')) {
  skip('lintTokens lane disabled')
  process.exit(0)
}

const HEX_RE = /#[0-9A-Fa-f]{3,8}\b/
const globs = profile.paths?.tokensGlobs || []
const dirs = (profile.paths?.componentsDirs || []).map(abs)

let files = []
for (const dir of dirs) {
  files = files.concat(walkFiles(dir, (_f, name) => name.endsWith('.css')))
}
// Also expand simple **/*.css globs under ROOT via walk of parent
for (const g of globs) {
  const cleaned = g.replace(/^\.\//, '').replace(/\/\*\*\/\*\.css$/, '').replace(/\*\*\/\*\.css$/, '')
  const base = abs(cleaned.split('*')[0].replace(/\/$/, '') || '.')
  if (fs.existsSync(base)) {
    files = files.concat(walkFiles(base, (_f, name) => name.endsWith('.css')))
  }
}
files = [...new Set(files)]

if (files.length === 0) {
  skip('lint-tokens: no CSS files found for profile paths')
  process.exit(0)
}

let failed = 0
for (const file of files) {
  const rel = path.relative(abs('.'), file)
  const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/)
  lines.forEach((line, i) => {
    const trimmed = line.trim()
    if (!trimmed || trimmed.startsWith('/*') || trimmed.startsWith('*')) return
    if (HEX_RE.test(line) && !line.includes('var(')) {
      fail(`${rel}:${i + 1} hardcoded hex (prefer tokens)`)
      failed++
    }
  })
}

if (failed) process.exit(1)
ok(`token lint clean across ${files.length} CSS file(s)`)
process.exit(0)
