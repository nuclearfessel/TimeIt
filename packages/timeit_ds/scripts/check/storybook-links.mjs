#!/usr/bin/env node
import { laneEnabled, ok, skip } from './_shared.mjs'

if (!laneEnabled('storybookLinks')) {
  skip('storybookLinks lane disabled')
  process.exit(0)
}

ok('storybookLinks lane enabled — replace stub with docs-host link/axis checks')
process.exit(0)
