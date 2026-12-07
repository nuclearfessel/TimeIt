#!/usr/bin/env node
/**
 * Mirror Foundations DTCG dump into the Monitor discovery path.
 *
 * Canonical (Bridge export): lib/src/tokens/figma/foundations.tokens.json
 * Monitor indexes:           src/tokens/foundations.tokens.json
 *
 * Does not talk to Figma — run figma_export_tokens first (Check! / after publish).
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const canonical = path.join(root, 'lib', 'src', 'tokens', 'figma', 'foundations.tokens.json')
const monitor = path.join(root, 'src', 'tokens', 'foundations.tokens.json')

if (!fs.existsSync(canonical)) {
  console.error(`Missing canonical dump: ${path.relative(root, canonical)}`)
  console.error('Export Foundations first via Figma Console figma_export_tokens (strategy: replace).')
  process.exit(1)
}

fs.mkdirSync(path.dirname(monitor), { recursive: true })
fs.copyFileSync(canonical, monitor)

const raw = fs.readFileSync(monitor, 'utf8')
const hasLinkPrim = raw.includes('"variableId": "VariableID:1010:1594"') || /accent[\s\S]*?"link"/.test(raw)
const hasLinkSem = raw.includes('"variableId": "VariableID:1010:1595"') || /"2-semantic-color"[\s\S]*?"link"/.test(raw)
// Figma-only Product chrome — must stay in dump (Monitor), never Dart.
const hasStageCanvas = raw.includes('"stage-canvas"')
const hasStageSection = raw.includes('"stage-section"')

console.log(`✓ mirrored → ${path.relative(root, monitor)}`)
console.log(`  accent/link present: ${hasLinkPrim ? 'yes' : 'NO'}`)
console.log(`  color/link present:  ${hasLinkSem ? 'yes' : 'NO'}`)
console.log(`  stage-canvas (figma-only): ${hasStageCanvas ? 'yes' : 'NO'}`)
console.log(`  stage-section (figma-only): ${hasStageSection ? 'yes' : 'NO'}`)
if (!hasLinkPrim || !hasLinkSem) {
  console.warn('⚠ Link tokens missing — re-export Foundations from live Bridge, then re-run.')
  process.exit(2)
}
if (!hasStageCanvas || !hasStageSection) {
  console.warn('⚠ Figma-only stage tokens missing from dump — re-export Foundations, then re-run.')
  process.exit(2)
}
