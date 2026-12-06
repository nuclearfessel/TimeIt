#!/usr/bin/env node
import { laneEnabled, ok, skip } from './_shared.mjs'

if (!process.env.FIGMA_ACCESS_TOKEN) {
  skip('FIGMA_ACCESS_TOKEN unset — skipping check:figma-rest')
  process.exit(0)
}

if (!laneEnabled('figmaConsole')) {
  skip('figmaConsole lane disabled')
  process.exit(0)
}

ok('figma-rest stub — wire REST nodeId verification using profile contracts + FIGMA_ACCESS_TOKEN')
process.exit(0)
