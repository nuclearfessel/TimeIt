#!/usr/bin/env node
/**
 * Profile-aware shared helpers for design-system-ops check scripts.
 * Reads ds.profile.json from the target DS root (or DS_PROFILE path).
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))

/** When copied into a DS repo, scripts live at <root>/<scriptsDir>/ — ROOT is two levels up from check/ by default… */
export function resolveRoot() {
  if (process.env.DS_ROOT) return path.resolve(process.env.DS_ROOT)
  // scripts/check → repo root
  return path.resolve(__dirname, '../..')
}

export const ROOT = resolveRoot()

export function loadProfile() {
  const explicit = process.env.DS_PROFILE
  const candidates = [
    explicit,
    path.join(ROOT, 'ds.profile.json'),
    path.join(ROOT, 'ops/ds.profile.json'),
  ].filter(Boolean)
  for (const p of candidates) {
    if (fs.existsSync(p)) return { path: p, ...JSON.parse(fs.readFileSync(p, 'utf8')) }
  }
  return {
    path: null,
    name: 'unprofiled',
    maturity: 'partial',
    stack: 'unknown',
    defaultBranch: 'main',
    figma: { foundationsFileKey: '', componentsFileKey: '', compositionAllowlistPrefixes: [] },
    paths: {
      contractsDir: 'src/contracts',
      componentsDirs: ['src/components'],
      tokensGlobs: [],
      scriptsDir: 'scripts/check',
      systemStatusSnapshot: 'src/system/system-status.snapshot.json',
      metricsJson: 'src/system/metrics/latest.json',
      metricsTs: 'src/system/metrics/latest.ts',
    },
    exportStrategy: 'none',
    lanes: {
      contracts: true,
      lintTokens: false,
      docs: false,
      storybookLinks: false,
      interactions: false,
      consumer: false,
      systemStatus: true,
      figmaConsole: true,
      monitor: true,
    },
    monitor: {
      rootEnv: 'FIGMA_CONSOLE_MONITOR_ROOT',
      labRootEnv: 'FIGMA_CONSOLE_MONITOR_LAB_ROOT',
      siblingName: 'figma-console-monitor',
      siblingNames: ['figma-console-monitor', 'figma-console-monitor-lab'],
    },
  }
}

export const profile = loadProfile()

export function abs(rel) {
  return path.isAbsolute(rel) ? rel : path.join(ROOT, rel)
}

export function fail(message) {
  console.error(`✗ ${message}`)
}

export function ok(message) {
  console.log(`✓ ${message}`)
}

export function skip(message) {
  console.log(`○ ${message}`)
}

export function laneEnabled(name) {
  return profile.lanes?.[name] !== false
}

export function readJson(filePath) {
  return JSON.parse(fs.readFileSync(filePath, 'utf8'))
}

export function walkFiles(dir, predicate, out = []) {
  if (!fs.existsSync(dir)) return out
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name)
    if (entry.isDirectory()) {
      if (entry.name === 'node_modules' || entry.name === 'dist' || entry.name === '.git') continue
      walkFiles(full, predicate, out)
    } else if (predicate(full, entry.name)) out.push(full)
  }
  return out
}

export function contractsDir() {
  return abs(profile.paths?.contractsDir || 'src/contracts')
}

export function listContractFiles() {
  const dir = contractsDir()
  if (!fs.existsSync(dir)) return []
  return fs
    .readdirSync(dir)
    .filter((f) => f.endsWith('.contract.json'))
    .map((f) => path.join(dir, f))
    .sort()
}

export function loadContracts() {
  return listContractFiles().map((file) => ({ file, ...readJson(file) }))
}

export function componentsFileKey() {
  return profile.figma?.componentsFileKey || ''
}

export function foundationsFileKey() {
  return profile.figma?.foundationsFileKey || ''
}
