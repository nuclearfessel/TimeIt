#!/usr/bin/env node
/**
 * Interactive setup wizard for design-system-ops.
 *
 * Writes ds.intent.json (your answers) and ds.profile.json (what the agent uses),
 * optionally clones a git remote, optionally runs apply-templates.
 *
 * Usage:
 *   node bin/setup-wizard.mjs --target <dir>
 *   node bin/setup-wizard.mjs --target <dir> --preset infancy|partial|disconnected [--name <n>] [--clone <url>] [--yes] [--force] [--dry-run]
 */
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { spawnSync } from 'node:child_process'
import readline from 'node:readline/promises'
import { stdin as input, stdout as output } from 'node:process'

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

function readJson(file) {
  return JSON.parse(fs.readFileSync(file, 'utf8'))
}

function writeJson(file, data) {
  fs.mkdirSync(path.dirname(file), { recursive: true })
  fs.writeFileSync(file, `${JSON.stringify(data, null, 2)}\n`, 'utf8')
}

function dirEmptyOrMissing(dir) {
  if (!fs.existsSync(dir)) return true
  return fs.readdirSync(dir).length === 0
}

function maturityFromChoice(choice) {
  if (choice === '1' || choice === 'infancy') {
    return { maturity: 'infancy', mode: 'greenfield', stack: 'figma-only', seed: 'figma-only.example.json' }
  }
  if (choice === '2' || choice === 'partial') {
    return { maturity: 'partial', mode: 'fill-gaps', stack: 'unknown', seed: 'ds.profile.example.json' }
  }
  return { maturity: 'disconnected', mode: 'connect', stack: 'mixed', seed: 'disconnected.example.json' }
}

function defaultLanes(maturity) {
  if (maturity === 'infancy') {
    return {
      contracts: true,
      lintTokens: false,
      docs: false,
      storybookLinks: false,
      interactions: false,
      consumer: false,
      systemStatus: true,
      figmaConsole: true,
      monitor: true,
    }
  }
  if (maturity === 'partial') {
    return {
      contracts: true,
      lintTokens: true,
      docs: false,
      storybookLinks: false,
      interactions: false,
      consumer: false,
      systemStatus: true,
      figmaConsole: true,
      monitor: true,
    }
  }
  return {
    contracts: true,
    lintTokens: true,
    docs: false,
    storybookLinks: false,
    interactions: false,
    consumer: false,
    systemStatus: true,
    figmaConsole: true,
    monitor: true,
  }
}

function buildProfile(seed, intent) {
  const profile = structuredClone(seed)
  profile.name = intent.name
  profile.maturity = intent.maturityChoice
  profile.stack = intent.stackHint
  profile.figma = profile.figma || {}
  profile.figma.foundationsFileKey =
    intent.figma.foundationsFileKey || 'REPLACE_FOUNDATIONS_FILE_KEY'
  profile.figma.componentsFileKey =
    intent.figma.componentsFileKey || 'REPLACE_COMPONENTS_FILE_KEY'
  if (Array.isArray(intent.compositionAllowlistPrefixes)) {
    profile.figma.compositionAllowlistPrefixes = intent.compositionAllowlistPrefixes
  }
  profile.lanes = { ...profile.lanes, ...intent.lanesDesired }
  profile.lanes.monitor = Boolean(intent.monitor)
  if (intent.maturityChoice === 'infancy') {
    profile.exportStrategy = 'none'
    profile.docs = { system: 'none', titlePrefix: null }
    profile.paths = {
      ...profile.paths,
      componentsDirs: [],
      tokensGlobs: [],
      docsConfig: null,
      consumerDirs: [],
    }
  }
  if (intent.maturityChoice === 'disconnected' && !profile.paths?.contractsDir?.startsWith('ops')) {
    profile.paths = {
      ...profile.paths,
      contractsDir: profile.paths?.contractsDir || 'ops/contracts',
      scriptsDir: profile.paths?.scriptsDir || 'ops/scripts/check',
    }
  }
  return profile
}

async function ask(rl, question, fallback = '') {
  const hint = fallback === '' || fallback === null || fallback === undefined ? '' : ` [${fallback}]`
  const answer = (await rl.question(`${question}${hint}: `)).trim()
  return answer === '' ? fallback : answer
}

async function askYesNo(rl, question, defaultYes = true) {
  const def = defaultYes ? 'Y/n' : 'y/N'
  const answer = (await rl.question(`${question} (${def}): `)).trim().toLowerCase()
  if (answer === '') return defaultYes
  return answer === 'y' || answer === 'yes'
}

function cloneRepo(url, targetRoot) {
  if (!dirEmptyOrMissing(targetRoot)) {
    console.error(`✗ Target folder is not empty — cannot clone into: ${targetRoot}`)
    process.exit(1)
  }
  fs.mkdirSync(path.dirname(targetRoot), { recursive: true })
  if (fs.existsSync(targetRoot) && dirEmptyOrMissing(targetRoot)) {
    fs.rmSync(targetRoot, { recursive: true, force: true })
  }
  console.log(`Cloning ${url} → ${targetRoot}`)
  const result = spawnSync('git', ['clone', url, targetRoot], { stdio: 'inherit', shell: false })
  if (result.status !== 0) {
    console.error('✗ git clone failed. Fix the URL or clone manually, then re-run the wizard.')
    process.exit(1)
  }
}

function runApply(mode, targetRoot, profilePath, force) {
  const args = [
    path.join(kitRoot, 'bin/apply-templates.mjs'),
    '--mode',
    mode,
    '--target',
    targetRoot,
    '--profile',
    profilePath,
  ]
  if (force) args.push('--force')
  console.log(`\nApplying templates (mode=${mode})…`)
  const result = spawnSync(process.execPath, args, { stdio: 'inherit' })
  if (result.status !== 0) {
    console.error('✗ apply-templates failed.')
    process.exit(result.status || 1)
  }
}

async function collectInteractive(rl, defaults) {
  console.log(`
design-system-ops setup
-----------------------
This short interview writes two files in your target folder:
  • ds.intent.json  — a record of your answers
  • ds.profile.json — settings the agent uses for checks

You stay in charge of Check!, New!, and Go! afterward.
`)

  const name = await ask(rl, 'What should we call this design system', defaults.name || 'my-ds')

  console.log(`
Where is the system today?
  1) Mostly Figma only (little or no product code / no code host yet)
  2) Some code and Figma, with gaps
  3) Figma and code both exist, but they are not paired yet
`)
  const choice = await ask(rl, 'Pick 1, 2, or 3', defaults.choice || '1')
  const mapped = maturityFromChoice(choice)

  let target =
    defaults.target ||
    (await ask(
      rl,
      mapped.maturity === 'infancy'
        ? 'Folder for ops (we can create it)'
        : 'Path to your design-system folder',
      mapped.maturity === 'infancy' ? path.resolve(process.cwd(), '../my-ds-ops') : process.cwd(),
    ))
  target = path.resolve(target)

  const cloneUrl =
    defaults.clone ||
    (await ask(
      rl,
      'Optional: paste a GitHub/GitLab git URL to clone into that folder (leave blank if local/empty)',
      '',
    )) ||
    null

  const remoteReady = await askYesNo(
    rl,
    'Is a git remote ready for Go! push later',
    Boolean(cloneUrl) || mapped.maturity !== 'infancy',
  )

  const foundations = await ask(
    rl,
    'Figma Foundations file key (or blank to fill from Desktop Bridge later)',
    '',
  )
  const components = await ask(
    rl,
    'Figma Components file key (or blank to fill from Desktop Bridge later)',
    '',
  )

  const stack = await ask(
    rl,
    'Stack hint (figma-only|react|web-components|vue|svelte|mixed|unknown)',
    mapped.stack,
  )

  console.log(`
Emphasis — what should setup lean on first?
  1) Foundations (tokens / variables)
  2) Components
  3) Both
`)
  const emphasisPick = await ask(rl, 'Pick 1, 2, or 3', '3')
  const emphasis =
    emphasisPick === '1' || emphasisPick === 'foundations'
      ? 'foundations'
      : emphasisPick === '2' || emphasisPick === 'components'
        ? 'components'
        : 'both'

  const allowDefault = 'Form, Card Grid, Hero, Panel, Page'
  const allowRaw = await ask(
    rl,
    'Composition allowlist prefixes (comma-separated)',
    allowDefault,
  )
  const compositionAllowlistPrefixes = allowRaw
    .split(',')
    .map((s) => s.trim())
    .filter(Boolean)

  const unpublishedPrefixAck = await askYesNo(
    rl,
    'Confirm: Figma names starting with _ or . stay unpublished / untracked',
    true,
  )

  console.log(`
Pairing bar — after setup, how far should we aim first?
  1) Stub contracts for published masters
  2) Pair a short named list first (you will name them later)
`)
  const pairingPick = await ask(rl, 'Pick 1 or 2', '1')
  const pairingBar =
    pairingPick === '2' ? 'named-list-first' : 'stub-published-masters'

  const monitor = await askYesNo(rl, 'Report status into Figma Console Monitor when present', true)
  const lanes = defaultLanes(mapped.maturity)
  lanes.monitor = monitor

  const applyNow =
    defaults.yes ||
    (await askYesNo(rl, 'Apply ops templates now (recommended)', true))

  return {
    name,
    mapped,
    target,
    cloneUrl: cloneUrl || null,
    remoteReady,
    foundations: foundations || null,
    components: components || null,
    stack,
    emphasis,
    compositionAllowlistPrefixes,
    unpublishedPrefixAck,
    pairingBar,
    monitor,
    lanes,
    applyNow,
  }
}

function collectPreset(preset, defaults) {
  const mapped = maturityFromChoice(preset)
  const target = path.resolve(defaults.target || path.resolve(process.cwd(), '../my-ds-ops'))
  const lanes = defaultLanes(mapped.maturity)
  const monitor = defaults.monitor !== false
  lanes.monitor = monitor
  return {
    name: defaults.name || 'my-ds',
    mapped,
    target,
    cloneUrl: defaults.clone || null,
    remoteReady: Boolean(defaults.clone) || mapped.maturity !== 'infancy',
    foundations: null,
    components: null,
    stack: mapped.stack,
    emphasis: 'both',
    compositionAllowlistPrefixes: ['Form', 'Card Grid', 'Hero', 'Panel', 'Page'],
    unpublishedPrefixAck: true,
    pairingBar: 'stub-published-masters',
    monitor,
    lanes,
    applyNow: Boolean(defaults.yes),
  }
}

async function main() {
  const force = hasFlag('--force')
  const dryRun = hasFlag('--dry-run')
  const yes = hasFlag('--yes')
  const preset = arg('--preset')
  const defaults = {
    target: arg('--target'),
    clone: arg('--clone'),
    name: arg('--name'),
    yes,
  }

  let answers
  if (preset) {
    if (!defaults.target) {
      console.error('✗ --preset requires --target')
      process.exit(1)
    }
    answers = collectPreset(preset, defaults)
  } else {
    const rl = readline.createInterface({ input, output })
    try {
      answers = await collectInteractive(rl, defaults)
    } finally {
      rl.close()
    }
  }

  const { mapped, target: targetRoot } = answers

  if (answers.cloneUrl) {
    if (dryRun) {
      console.log(`[dry-run] would clone ${answers.cloneUrl} → ${targetRoot}`)
    } else {
      cloneRepo(answers.cloneUrl, targetRoot)
    }
  } else if (mapped.mode === 'greenfield') {
    if (!dryRun) fs.mkdirSync(targetRoot, { recursive: true })
  } else if (!fs.existsSync(targetRoot) && !dryRun) {
    console.error(`✗ Target folder does not exist: ${targetRoot}`)
    console.error('  Create it, clone it, or pick Figma-only (greenfield) setup.')
    process.exit(1)
  }

  const intentPath = path.join(targetRoot, 'ds.intent.json')
  const profilePath = path.join(targetRoot, 'ds.profile.json')

  if (!dryRun && !force) {
    for (const p of [intentPath, profilePath]) {
      if (fs.existsSync(p)) {
        console.error(`✗ Refusing to overwrite ${p} (pass --force to replace)`)
        process.exit(1)
      }
    }
  }

  const intent = {
    version: 1,
    createdAt: new Date().toISOString(),
    name: answers.name,
    maturityChoice: mapped.maturity,
    mode: mapped.mode,
    targetPath: targetRoot,
    cloneUrl: answers.cloneUrl,
    remoteReady: answers.remoteReady,
    stackHint: answers.stack,
    emphasis: answers.emphasis,
    compositionAllowlistPrefixes: answers.compositionAllowlistPrefixes,
    unpublishedPrefixAck: answers.unpublishedPrefixAck,
    pairingBar: answers.pairingBar,
    figma: {
      foundationsFileKey: answers.foundations,
      componentsFileKey: answers.components,
      fillFromBridgeLater: !answers.foundations || !answers.components,
    },
    lanesDesired: answers.lanes,
    monitor: answers.monitor,
    notes:
      'Answers from the setup wizard. Runtime checks use ds.profile.json, not this file.',
  }

  const seedPath = path.join(kitRoot, 'templates/profiles', mapped.seed)
  if (!fs.existsSync(seedPath)) {
    console.error(`✗ Missing seed profile: ${seedPath}`)
    process.exit(1)
  }
  const seed = readJson(seedPath)
  const profile = buildProfile(seed, intent)

  if (dryRun) {
    console.log('\n[dry-run] ds.intent.json\n', JSON.stringify(intent, null, 2))
    console.log('\n[dry-run] ds.profile.json\n', JSON.stringify(profile, null, 2))
  } else {
    writeJson(intentPath, intent)
    writeJson(profilePath, profile)
    if (mapped.mode === 'greenfield' && !answers.cloneUrl) {
      const gitDir = path.join(targetRoot, '.git')
      if (!fs.existsSync(gitDir)) {
        spawnSync('git', ['init'], { cwd: targetRoot, stdio: 'ignore' })
      }
    }
  }

  if (answers.applyNow && !dryRun) {
    runApply(mapped.mode, targetRoot, profilePath, force)
  } else if (answers.applyNow && dryRun) {
    console.log(`[dry-run] would apply-templates --mode ${mapped.mode}`)
  }

  console.log(`
✓ Setup ${dryRun ? 'previewed' : 'complete'}
  Target:   ${targetRoot}
  Mode:     ${mapped.mode} (${mapped.maturity})
  Intent:   ${intentPath}
  Profile:  ${profilePath}
  Clone:    ${answers.cloneUrl || '(none)'}
  Apply:    ${answers.applyNow ? (dryRun ? 'would run' : 'ran') : 'skipped'}

Next (when you are ready — say these only when you mean them):
  1. Pair contracts for the pieces you care about first (${answers.pairingBar}).
  2. Say Check! for a health pass (Figma-first if infancy).
  3. Say Go! to ship — ${
    answers.remoteReady
      ? 'remote is marked ready.'
      : 'no remote yet; push will be soft-skipped until you add one.'
  }

Plain-language guides:
  playbook/reference/setup-wizard.md
  playbook/reference/design-only.md   (Figma-only)
  playbook/reference/connect-existing.md (Figma + code, unpaired)
`)
}

main().catch((err) => {
  console.error(err)
  process.exit(1)
})
