#!/usr/bin/env node
/**
 * Deterministic Check! receipt helpers.
 * Writes .tmp/check-status-pack.json — display/report only, never Agree truth.
 */
import fs from 'node:fs'
import path from 'node:path'
import { ROOT, abs, ok, profile } from './_shared.mjs'

export const STATUS_PACK_SPLIT =
  'AI authors contracts; Check! refuses; Monitor only displays'

export const LANE_RESULTS = ['pass', 'fail', 'deferred', 'not-checked', 'skipped']

export function emptySummary() {
  return { pass: 0, fail: 0, deferred: 0, notChecked: 0, skipped: 0 }
}

export function summarizeLanes(lanes) {
  const summary = emptySummary()
  for (const lane of lanes) {
    if (lane.result === 'pass') summary.pass++
    else if (lane.result === 'fail') summary.fail++
    else if (lane.result === 'deferred') summary.deferred++
    else if (lane.result === 'not-checked') summary.notChecked++
    else if (lane.result === 'skipped') summary.skipped++
  }
  return summary
}

export function buildStatusPack({ lanes = [], note } = {}) {
  const pack = {
    schemaVersion: 1,
    generatedAt: new Date().toISOString(),
    profile: {
      name: profile.name || 'unprofiled',
      maturity: profile.maturity || 'unknown',
      stack: profile.stack || 'unknown',
    },
    split: STATUS_PACK_SPLIT,
    lanes,
    summary: summarizeLanes(lanes),
  }
  if (note) pack.note = note
  return pack
}

export function statusPackPath() {
  return abs('.tmp/check-status-pack.json')
}

export function writeStatusPack(pack, { quiet = false } = {}) {
  const out = statusPackPath()
  fs.mkdirSync(path.dirname(out), { recursive: true })
  fs.writeFileSync(out, JSON.stringify(pack, null, 2) + '\n')
  if (!quiet) ok(`status pack → ${path.relative(ROOT, out)}`)
  return out
}

/** Minimal structural validate (no ajv dependency). */
export function validateStatusPackShape(pack) {
  const errors = []
  if (!pack || typeof pack !== 'object') return ['pack must be an object']
  if (pack.schemaVersion !== 1) errors.push('schemaVersion must be 1')
  if (!pack.generatedAt) errors.push('generatedAt required')
  if (!pack.profile?.name || !pack.profile?.maturity) errors.push('profile.name/maturity required')
  if (pack.split !== STATUS_PACK_SPLIT) errors.push('split one-liner mismatch')
  if (!Array.isArray(pack.lanes)) errors.push('lanes must be an array')
  else {
    for (const lane of pack.lanes) {
      if (!lane?.id) errors.push('lane.id required')
      if (!LANE_RESULTS.includes(lane?.result)) {
        errors.push(`lane ${lane?.id || '?'}: invalid result`)
      }
    }
  }
  if (!pack.summary || typeof pack.summary.pass !== 'number') {
    errors.push('summary counts required')
  }
  return errors
}
