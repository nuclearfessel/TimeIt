#!/usr/bin/env node
/**
 * Report-only: push a status pack into Figma Console Monitor (shipping or Lab) when present.
 * Never edit, commit, or ship the monitor apps from design-system ops.
 *
 * Compatible with:
 * - figma-console-monitor (sync aliases: dsRoot / sdsRoot; spawn sync-simple-ds-status.mjs)
 * - figma-console-monitor-lab (sync aliases: dsRoot / dsRootLegacy; spawn sync-fixture-status.mjs)
 */
import fs from 'node:fs'
import path from 'node:path'
import { createRequire } from 'node:module'
import { pathToFileURL } from 'node:url'
import { spawnSync } from 'node:child_process'
import { ROOT, fail, laneEnabled, ok, profile, skip } from './_shared.mjs'

const require = createRequire(import.meta.url)

const DEFAULT_SIBLINGS = ['figma-console-monitor', 'figma-console-monitor-lab']

function hasSyncApi(root) {
  return Boolean(root && fs.existsSync(path.join(root, 'lib', 'sync-system-status.js')))
}

function siblingCandidates() {
  const names = []
  const primary = profile.monitor?.siblingName
  if (primary) names.push(primary)
  const extras = profile.monitor?.siblingNames
  if (Array.isArray(extras)) names.push(...extras)
  names.push(...DEFAULT_SIBLINGS)
  return [...new Set(names.filter(Boolean))]
}

/**
 * Prefer an explicit env root, then Lab env, then shipping sibling, then Lab sibling.
 * Never invent a path — soft-skip when none resolve.
 */
export function resolveMonitorRoot() {
  const envName = profile.monitor?.rootEnv || 'FIGMA_CONSOLE_MONITOR_ROOT'
  const labEnvName = profile.monitor?.labRootEnv || 'FIGMA_CONSOLE_MONITOR_LAB_ROOT'

  const fromEnv = process.env[envName]
  if (fromEnv && hasSyncApi(fromEnv)) return path.resolve(fromEnv)

  const fromLabEnv = process.env[labEnvName]
  if (fromLabEnv && hasSyncApi(fromLabEnv)) return path.resolve(fromLabEnv)

  for (const name of siblingCandidates()) {
    const sibling = path.resolve(ROOT, '..', name)
    if (hasSyncApi(sibling)) return sibling
  }
  return null
}

function detectVariant(monitorRoot) {
  const base = path.basename(monitorRoot).toLowerCase()
  if (base.includes('lab')) return 'lab'
  if (fs.existsSync(path.join(monitorRoot, 'scripts', 'sync-fixture-status.mjs'))) return 'lab'
  if (fs.existsSync(path.join(monitorRoot, 'scripts', 'sync-simple-ds-status.mjs'))) return 'shipping'
  return 'unknown'
}

function spawnSyncScripts(monitorRoot) {
  const scripts = [
    'scripts/sync-simple-ds-status.mjs',
    'scripts/sync-fixture-status.mjs',
  ]
  return scripts.filter((rel) => fs.existsSync(path.join(monitorRoot, rel)))
}

function syncEnv() {
  return {
    ...process.env,
    DS_ROOT: ROOT,
    // Shipping Monitor fixture alias
    SIMPLE_DS_ROOT: ROOT,
    // Lab fixture alias
    QA_FIXTURE_ROOT: ROOT,
  }
}

/**
 * Call the monitor sync API with every known dsRoot alias so shipping + Lab both work.
 */
function callSync(monitorRoot) {
  const { sync } = require(path.join(monitorRoot, 'lib', 'sync-system-status.js'))
  return sync({
    dsRoot: ROOT,
    sdsRoot: ROOT,
    dsRootLegacy: ROOT,
  })
}

function spawnFallback(monitorRoot) {
  for (const rel of spawnSyncScripts(monitorRoot)) {
    const result = spawnSync(process.execPath, [rel], {
      cwd: monitorRoot,
      encoding: 'utf8',
      env: syncEnv(),
    })
    if (result.status === 0) {
      return { ok: true, spawned: true, script: rel, monitorRoot }
    }
  }
  // Last resort: npm script if package defines it
  const npm = spawnSync(
    process.platform === 'win32' ? 'npm.cmd' : 'npm',
    ['run', 'sync-system-status', '--silent'],
    {
      cwd: monitorRoot,
      encoding: 'utf8',
      env: syncEnv(),
      shell: process.platform === 'win32',
    },
  )
  if (npm.status === 0) {
    return { ok: true, spawned: true, script: 'npm run sync-system-status', monitorRoot }
  }
  return null
}

export function reportMonitorStatus({ quiet = false } = {}) {
  if (!laneEnabled('monitor')) {
    if (!quiet) skip('monitor lane disabled')
    return { ok: true, skipped: true, reason: 'lane-disabled' }
  }
  const monitorRoot = resolveMonitorRoot()
  if (!monitorRoot) {
    if (!quiet) {
      skip(
        'Figma Console Monitor not found — soft-skip (set FIGMA_CONSOLE_MONITOR_ROOT, FIGMA_CONSOLE_MONITOR_LAB_ROOT, or sibling figma-console-monitor / figma-console-monitor-lab). Do not claim monitor updated.',
      )
    }
    return { ok: true, skipped: true, reason: 'monitor-missing' }
  }

  const variant = detectVariant(monitorRoot)
  const label =
    variant === 'lab'
      ? 'Figma Console Monitor Lab'
      : 'Figma Console Monitor'

  try {
    const { summary, outs } = callSync(monitorRoot)
    if (!quiet) {
      const agree = summary?.agreeCount ?? '?'
      const total = summary?.total ?? '?'
      const drift = summary?.driftCount ?? '?'
      ok(`reported System Status to ${label} (${agree}/${total} agree · ${drift} drift)`)
    }
    return { ok: true, summary, outs, monitorRoot, variant }
  } catch (err) {
    const spawned = spawnFallback(monitorRoot)
    if (spawned) {
      if (!quiet) ok(`reported System Status to ${label} (spawn sync)`)
      return { ...spawned, variant }
    }
    if (!quiet) {
      fail(`Could not report to ${label}: ${String(err?.message || err).slice(0, 200)}`)
    }
    return { ok: false, error: String(err?.message || err), monitorRoot, variant }
  }
}

const isDirectRun =
  process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href

if (isDirectRun) {
  const result = reportMonitorStatus()
  process.exit(result.ok || result.skipped ? 0 : 1)
}
