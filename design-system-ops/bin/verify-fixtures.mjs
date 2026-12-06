#!/usr/bin/env node
/**
 * Golden Check! fixtures — same inputs must yield the same refuse-layer shape.
 * Run from kit root: npm run test:fixtures
 */
import fs from 'node:fs'
import path from 'node:path'
import { spawnSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const __dirname = path.dirname(fileURLToPath(import.meta.url))
const kitRoot = path.resolve(__dirname, '..')
const fixturesRoot = path.join(kitRoot, 'fixtures/check')
const contractsScript = path.join(kitRoot, 'templates/scripts/check/contracts.mjs')

const cases = fs
  .readdirSync(fixturesRoot, { withFileTypes: true })
  .filter((d) => d.isDirectory())
  .map((d) => d.name)
  .sort()

let failed = 0

for (const name of cases) {
  const dir = path.join(fixturesRoot, name)
  const expectedPath = path.join(dir, 'expected.json')
  if (!fs.existsSync(expectedPath)) {
    console.error(`✗ ${name}: missing expected.json`)
    failed++
    continue
  }
  const expected = JSON.parse(fs.readFileSync(expectedPath, 'utf8'))
  const packPath = path.join(dir, '.tmp/check-status-pack.json')
  if (fs.existsSync(packPath)) fs.unlinkSync(packPath)

  const result = spawnSync(process.execPath, [contractsScript], {
    cwd: dir,
    encoding: 'utf8',
    env: { ...process.env, DS_ROOT: dir },
  })

  const exitCode = result.status ?? 1
  if (exitCode !== expected.contractsExitCode) {
    console.error(
      `✗ ${name}: exit ${exitCode} expected ${expected.contractsExitCode}\n${result.stdout || ''}${result.stderr || ''}`,
    )
    failed++
    continue
  }

  if (!fs.existsSync(packPath)) {
    console.error(`✗ ${name}: missing status pack at ${packPath}`)
    failed++
    continue
  }

  const pack = JSON.parse(fs.readFileSync(packPath, 'utf8'))
  const contractsLane = pack.lanes?.find((l) => l.id === 'contracts')
  if (!contractsLane || contractsLane.result !== expected.contractsResult) {
    console.error(
      `✗ ${name}: contracts result ${contractsLane?.result} expected ${expected.contractsResult}`,
    )
    failed++
    continue
  }

  if (expected.mustIncludeFindingCode) {
    const codes = (contractsLane.findings || []).map((f) => f.code)
    if (!codes.includes(expected.mustIncludeFindingCode)) {
      console.error(
        `✗ ${name}: missing finding code ${expected.mustIncludeFindingCode} in ${JSON.stringify(codes)}`,
      )
      failed++
      continue
    }
  }

  if (
    pack.split !== 'AI authors contracts; Check! refuses; Monitor only displays'
  ) {
    console.error(`✗ ${name}: status pack split one-liner mismatch`)
    failed++
    continue
  }

  console.log(`✓ ${name}`)
}

if (failed) {
  console.error(`\n${failed} fixture(s) failed`)
  process.exit(1)
}

console.log(`\n${cases.length} golden fixture(s) passed`)
