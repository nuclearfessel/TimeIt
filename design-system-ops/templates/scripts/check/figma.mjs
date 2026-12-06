#!/usr/bin/env node
import {
  componentsFileKey,
  foundationsFileKey,
  loadContracts,
  ok,
  profile,
} from './_shared.mjs'

const contracts = loadContracts()
const componentsKey = componentsFileKey()
const foundationsKey = foundationsFileKey()

console.log(`# check:figma — local Figma Console MCP checklist
#
# Profile: ${profile.name} (${profile.maturity} / ${profile.stack})
# Foundations: ${foundationsKey || '(unset)'}
# Components: ${componentsKey || '(unset)'}
# Recipes page: ${profile.figma?.recipesPageNodeId || '(unset)'}
# Patterns page: ${profile.figma?.patternsPageNodeId || '(unset)'}
#
# Use Figma Console MCP only. Reconnect + refreshCache before Foundations audit.
#

fileKey: ${componentsKey}

components:`)

for (const c of contracts) {
  if (c.figma?.source === 'code') {
    console.log(`  - ${c.name}: code-only`)
  } else {
    console.log(`  - ${c.name}: ${c.figma?.nodeId || '?'} `)
  }
}

ok(`${contracts.length} contract nodeIds listed for local Figma lint`)
process.exit(0)
