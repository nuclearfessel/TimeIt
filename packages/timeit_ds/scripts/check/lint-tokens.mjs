#!/usr/bin/env node
/**
 * Token lint lane — stack-aware via ds.profile.json.
 * CSS profiles: flag hardcoded hex outside var().
 * Flutter / other: require token sources under tokensGlobs; hex inside those
 * files is the Foundations mirror (allowed). Flag hex in componentsDirs.
 */
import fs from 'node:fs'
import path from 'node:path'
import { abs, fail, laneEnabled, ok, profile, skip, walkFiles } from './_shared.mjs'

if (!laneEnabled('lintTokens')) {
  skip('lintTokens lane disabled')
  process.exit(0)
}

const HEX_RE = /#[0-9A-Fa-f]{3,8}\b/
const format = profile.tokens?.format || 'css-vars'
const globs = profile.paths?.tokensGlobs || []
const componentDirs = (profile.paths?.componentsDirs || []).map(abs)

function collectByExt(baseHint, ext) {
  const out = []
  const cleaned = String(baseHint || '')
    .replace(/^\.\//, '')
    .replace(/\/\*\*\/\*\.[a-z]+$/i, '')
    .replace(/\*\*\/\*\.[a-z]+$/i, '')
  const base = abs(cleaned.split('*')[0].replace(/\/$/, '') || '.')
  if (fs.existsSync(base)) {
    out.push(...walkFiles(base, (_f, name) => name.endsWith(ext)))
  }
  return out
}

function lintCss(files) {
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
  return failed
}

function lintDartComponents(files) {
  let failed = 0
  for (const file of files) {
    const rel = path.relative(abs('.'), file)
    const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/)
    lines.forEach((line, i) => {
      const trimmed = line.trim()
      if (!trimmed || trimmed.startsWith('//')) return
      // Allow Color(0x…) only if clearly documenting; flag raw # hex in widgets.
      if (HEX_RE.test(line)) {
        fail(`${rel}:${i + 1} hardcoded hex in component (prefer Foundations tokens)`)
        failed++
      }
    })
  }
  return failed
}

if (format === 'css-vars') {
  let files = []
  for (const dir of componentDirs) {
    files = files.concat(walkFiles(dir, (_f, name) => name.endsWith('.css')))
  }
  for (const g of globs) files = files.concat(collectByExt(g, '.css'))
  files = [...new Set(files)]
  if (files.length === 0) {
    skip('lint-tokens: no CSS files found for profile paths')
    process.exit(0)
  }
  const failed = lintCss(files)
  if (failed) process.exit(1)
  ok(`token lint clean across ${files.length} CSS file(s)`)
  process.exit(0)
}

// Flutter / DTCG / other — expect Dart (or JSON) token sources
let tokenFiles = []
for (const g of globs) {
  if (g.includes('.dart')) tokenFiles = tokenFiles.concat(collectByExt(g, '.dart'))
  if (g.includes('.json')) tokenFiles = tokenFiles.concat(collectByExt(g, '.json'))
}
tokenFiles = [...new Set(tokenFiles)].filter((f) => !f.includes(`${path.sep}figma${path.sep}`))

if (tokenFiles.length === 0) {
  fail('lint-tokens: no token source files matched tokensGlobs')
  process.exit(1)
}

ok(`token sources present (${tokenFiles.length} file(s), format=${format})`)

let componentDart = []
for (const dir of componentDirs) {
  if (fs.existsSync(dir)) {
    componentDart = componentDart.concat(
      walkFiles(dir, (_f, name) => name.endsWith('.dart') && name !== '.gitkeep'),
    )
  }
}
const failed = lintDartComponents(componentDart)
if (failed) process.exit(1)
ok(`component sources clean of raw #hex (${componentDart.length} file(s))`)
process.exit(0)
