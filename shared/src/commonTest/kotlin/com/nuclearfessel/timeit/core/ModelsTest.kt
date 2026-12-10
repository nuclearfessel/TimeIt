package com.nuclearfessel.timeit.core

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.int
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals
import kotlin.test.assertTrue

class ModelsTest {
    private fun flat(steps: List<IntervalStep>): List<List<Any>> =
        steps.map { listOf(it.type.jsonName, it.seconds) }

    private fun flat(json: kotlinx.serialization.json.JsonElement): List<List<Any>> =
        json.jsonArray.map { listOf(it.jsonArray[0].jsonPrimitive.content, it.jsonArray[1].jsonPrimitive.int) }

    /** Every vector was produced by the shipping Flutter models; Kotlin must match exactly. */
    @Test
    fun expandsLikeTheFlutterApp() {
        val vectors = Json.parseToJsonElement(parityVectorsJson).jsonArray
        assertTrue(vectors.size >= 15)
        for (vector in vectors) {
            val v = vector.jsonObject
            val timer = WorkoutTimer.fromJson(v.getValue("input").jsonObject)
            val label = timer.id
            assertEquals(flat(v.getValue("expandSkipLastRest")), flat(timer.expand(true)), "$label skip")
            assertEquals(flat(v.getValue("expandKeepLastRest")), flat(timer.expand(false)), "$label keep")
            assertEquals(v.getValue("totalSkipLastRest").jsonPrimitive.int, timer.totalSeconds(true), "$label total skip")
            assertEquals(v.getValue("totalKeepLastRest").jsonPrimitive.int, timer.totalSeconds(false), "$label total keep")
            assertEquals(v.getValue("kind").jsonPrimitive.content, timer.kind.jsonName, "$label kind")
            assertEquals(v.getValue("advancedRoundCount").jsonPrimitive.int, timer.advancedRoundCount, "$label rounds")
            assertEquals(v.getValue("advancedPhaseCount").jsonPrimitive.int, timer.advancedPhaseCount, "$label phases")
        }
    }

    @Test
    fun jsonRoundTripPreservesIdentityAndSchedule() {
        val original = WorkoutTimer(
            name = "Roundtrip",
            kind = TimerKind.Simple,
            rounds = 4,
            simpleSteps = listOf(
                IntervalStep(PhaseType.Standby, 7),
                IntervalStep(PhaseType.Work, 25),
                IntervalStep(PhaseType.Rest, 12),
            ),
        )
        val restored = WorkoutTimer.fromJson(original.toJson())
        assertEquals(original.id, restored.id)
        assertEquals(original.name, restored.name)
        assertEquals(original.kind, restored.kind)
        assertEquals(original.rounds, restored.rounds)
        assertEquals(original.updatedAt, restored.updatedAt)
        assertEquals(original.expand(true), restored.expand(true))
    }

    @Test
    fun advancedRoundTripKeepsDistinctRoundIds() {
        val original = WorkoutTimer.newAdvanced()
        val restored = WorkoutTimer.fromJson(original.toJson())
        assertEquals(original.advancedRounds.size, restored.advancedRounds.size)
        assertEquals(original.advancedRounds.size, restored.advancedRounds.map { it.id }.toSet().size)
    }

    @Test
    fun newTimersHaveUniqueIdsAndValidPhases() {
        val a = WorkoutTimer.newSimple()
        val b = WorkoutTimer.newSimple()
        val c = WorkoutTimer.newAdvanced()
        assertNotEquals(a.id, b.id)
        assertNotEquals(a.id, c.id)
        assertTrue(a.simpleSteps.any { it.type == PhaseType.Work })
        assertEquals(c.advancedRounds.size, c.advancedRounds.map { it.id }.toSet().size)
        assertTrue(c.advancedRounds.all { it.steps.isNotEmpty() })
    }

    @Test
    fun emptyActiveStepsFallBackToAWorkPhase() {
        val empty = WorkoutTimer(
            name = "Empty",
            kind = TimerKind.Advanced,
            advancedRounds = listOf(TimerRound(steps = listOf(IntervalStep(PhaseType.Rest, 0)))),
        )
        assertEquals(PhaseType.Work, empty.expand().first().type)
    }

    @Test
    fun defaultsAreTenThirtyThirty() {
        assertEquals(10, PhaseType.Standby.defaultSeconds)
        assertEquals(30, PhaseType.Work.defaultSeconds)
        assertEquals(30, PhaseType.Rest.defaultSeconds)
    }

    @Test
    fun jsonKeysMatchTheFlutterV1Shape() {
        val json: JsonObject = WorkoutTimer.newSimple().toJson()
        assertEquals(
            listOf(
                "id", "name", "kind", "standbySeconds", "workSeconds", "restSeconds",
                "rounds", "simpleSteps", "advancedRounds", "updatedAt",
            ),
            json.keys.toList(),
        )
        assertTrue(json.getValue("simpleSteps") is JsonArray)
    }

    @Test
    fun repeatsAreClampedToOneToNinetyNine() {
        assertEquals(1, TimerRound(repeats = 0).repeats)
        assertEquals(99, TimerRound(repeats = 500).repeats)
    }

    @Test
    fun alertTonePaletteHasSixUniqueAssetsAndLabels() {
        assertEquals(6, AlertTone.entries.size)
        assertEquals(6, AlertTone.entries.map { it.assetPath }.toSet().size)
        assertEquals(6, AlertTone.entries.map { it.label }.toSet().size)
        for (tone in AlertTone.entries) {
            assertTrue(tone.assetPath.startsWith("sounds/tone_"))
            assertTrue(tone.assetPath.endsWith(".wav"))
            assertTrue(tone.emphasisAssetPath.endsWith("_emphasis.wav"))
        }
    }
}
