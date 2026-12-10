package com.nuclearfessel.timeit.core

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertIs
import kotlin.test.assertTrue

class EditorDraftTest {
    @Test
    fun simpleEditsKeepScalarsInSync() {
        val d = EditorDraft(WorkoutTimer.newSimple(), isNew = true)
        d.addSimplePhase(PhaseType.Rest)
        assertEquals(listOf(PhaseType.Standby, PhaseType.Work, PhaseType.Rest, PhaseType.Rest), d.current.simpleSteps.map { it.type })
        d.setSimpleSeconds(1, 0) // work can't go below 1
        assertEquals(1, d.current.simpleSteps[1].seconds)
        d.setSimpleSeconds(2, 0) // rest may be 0
        assertEquals(0, d.current.simpleSteps[2].seconds)
        d.setSimpleSeconds(2, 999999)
        assertEquals(MAX_PHASE_SECONDS, d.current.simpleSteps[2].seconds)
        d.setRounds(500)
        assertEquals(99, d.current.rounds)
    }

    @Test
    fun reorderUsesFinalIndex() {
        val d = EditorDraft(WorkoutTimer.newSimple(), isNew = true)
        d.reorderSimple(0, 2)
        assertEquals(listOf(PhaseType.Work, PhaseType.Rest, PhaseType.Standby), d.current.simpleSteps.map { it.type })
    }

    @Test
    fun advancedRoundOperations() {
        val d = EditorDraft(WorkoutTimer.newAdvanced(), isNew = true)
        assertEquals(3, d.current.advancedRounds.size)
        d.addRound()
        assertEquals(4, d.current.advancedRounds.size)
        d.duplicateRound(0)
        assertEquals(5, d.current.advancedRounds.size)
        assertTrue(d.current.advancedRounds[0].id != d.current.advancedRounds[1].id)
        d.setRepeats(1, 200)
        assertEquals(99, d.current.advancedRounds[1].repeats)
        d.renameRound(1, "  Burn  ")
        assertEquals("Burn", d.current.advancedRounds[1].name)
        d.deletePhase(1, 0)
        d.setPhaseSeconds(1, 0, 0) // advanced phases are at least 1 s
        assertEquals(1, d.current.advancedRounds[1].steps[0].seconds)
    }

    @Test
    fun validateRules() {
        val simple = EditorDraft(WorkoutTimer.newSimple().copy(name = "  "), isNew = true)
        val ok = assertIs<SaveResult.Ok>(simple.validate())
        assertEquals("Untitled timer", ok.timer.name)
        simple.deleteSimple(0); simple.deleteSimple(0); simple.deleteSimple(0)
        assertEquals("Add at least one phase.", assertIs<SaveResult.Invalid>(simple.validate()).message)

        val adv = EditorDraft(WorkoutTimer.newAdvanced(), isNew = true)
        repeat(3) { adv.deleteRound(0) }
        assertEquals("Add at least one phase in a round.", assertIs<SaveResult.Invalid>(adv.validate()).message)
    }
}
