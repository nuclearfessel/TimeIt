#!/usr/bin/env node
/**
 * Deterministic contracts lane.
 * Validates schema-shaped pairing records. Never invents Agree.
 * Proposed stubs (opsStatus: proposed) fail until a human accepts them.
 * Does not read ds.intent.json — profile + contracts only.
 */
import fs from 'node:fs'
import path from 'node:path'
import {
  contractsDir,
  componentsFileKey,
  fail,
  laneEnabled,
  loadContracts,
  ok,
  profile,
  skip,
} from './_shared.mjs'
import { buildStatusPack, writeStatusPack } from './status-pack.mjs'

if (!laneEnabled('contracts')) {
  skip('contracts lane disabled in ds.profile.json')
  writeStatusPack(
    buildStatusPack({
      lanes: [{ id: 'contracts', result: 'skipped', blockers: [], findings: [] }],
      note: 'contracts lane disabled',
    }),
    { quiet: true },
  )
  process.exit(0)
}

const schemaPath = path.join(contractsDir(), 'schema.json')
const findings = []
let failed = 0

function note(severity, message, code) {
  findings.push({ severity, message, ...(code ? { code } : {}) })
  if (severity === 'critical' || severity === 'warning') {
    fail(message)
    failed++
  } else {
    ok(message)
  }
}

const contracts = loadContracts()
const expectedKey = componentsFileKey()
const docKeys = ['summary', 'whenToUse', 'whenNotToUse', 'a11y', 'do', 'dont', 'related']

if (!fs.existsSync(schemaPath)) {
  if (contracts.length === 0) {
    skip(`no contracts schema yet (${profile.maturity || 'unknown'} maturity)`)
  } else {
    note('critical', `missing contracts schema at ${schemaPath}`, 'schema-missing')
  }
} else {
  ok(`schema.json present`)
}

for (const c of contracts) {
  const rel = path.basename(c.file)

  if (c.opsStatus === 'proposed') {
    note(
      'critical',
      `${rel}: opsStatus is proposed — human must accept (set opsStatus to accepted) before Check! treats this as a real pair`,
      'proposed-unaccepted',
    )
  }

  if (!c.name || typeof c.name !== 'string') {
    note('critical', `${rel}: missing name`, 'name-missing')
  }
  if (!c.summary || String(c.summary).length < 8) {
    note('critical', `${rel}: top-level summary required (min 8 chars)`, 'summary-missing')
  }

  if (!c.figma?.source || !['figma', 'code'].includes(c.figma.source)) {
    note('critical', `${rel}: figma.source must be figma|code`, 'figma-source')
  }
  if (!c.figma?.fileKey) {
    note('critical', `${rel}: figma.fileKey required`, 'figma-fileKey')
  }

  if (c.figma?.source === 'figma') {
    if (!c.figma.nodeId || !/^\d+:\d+$/.test(c.figma.nodeId)) {
      note(
        'critical',
        `${rel}: figma.nodeId required for source=figma — unpaired is a finding, never invent Agree`,
        'unpaired-node',
      )
    }
    if (expectedKey && c.figma.fileKey && c.figma.fileKey !== expectedKey) {
      note(
        'critical',
        `${rel}: figma.fileKey ${c.figma.fileKey} != profile ${expectedKey}`,
        'fileKey-mismatch',
      )
    }
  }

  if (!Array.isArray(c.props)) {
    note('critical', `${rel}: props must be an array`, 'props-type')
  }
  if (!Array.isArray(c.behaviors)) {
    note('critical', `${rel}: behaviors must be an array`, 'behaviors-type')
  }

  if (!c.docs || typeof c.docs !== 'object') {
    note('critical', `${rel}: docs object required`, 'docs-missing')
  } else {
    for (const key of docKeys) {
      if (c.docs[key] == null) {
        note('critical', `${rel}: docs.${key} required`, `docs-${key}`)
      }
    }
    if (c.docs.summary && String(c.docs.summary).length < 12) {
      note('critical', `${rel}: docs.summary minLength 12`, 'docs-summary-short')
    }
  }
}

let result = 'pass'
const blockers = []
if (failed) {
  result = 'fail'
} else if (contracts.length === 0) {
  result = 'skipped'
  skip(`no .contract.json files yet (${profile.maturity || 'unknown'} maturity)`)
  blockers.push('no-contracts-yet')
} else {
  ok(`${contracts.length} contracts validated (refuse layer — no invented Agree)`)
}

writeStatusPack(
  buildStatusPack({
    lanes: [
      {
        id: 'contracts',
        result,
        blockers,
        findings: findings.filter((f) => f.severity !== 'info'),
      },
    ],
  }),
)

process.exit(failed ? 1 : 0)
