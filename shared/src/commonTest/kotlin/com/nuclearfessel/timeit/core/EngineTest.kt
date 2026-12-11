package com.nuclearfessel.timeit.core

import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.test.TestScope
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.currentTime
import kotlinx.coroutines.test.runTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertTrue

/** Records everything the platform would be asked to do, with the virtual time of each call. */
private class RecordingOutput(private val now: () -> Long) : CueOutput {
    val events = mutableListOf<String>()
    val tones: List<String> get() = events.filter { ":tone:" in it }
    override fun playTone(tone: AlertTone, emphasis: Boolean, volume: Double) {
        events += "${now()}:tone:${tone.jsonName}${if (emphasis) "!" else ""}@$volume"
    }
    override fun vibrate(kind: CueKind) { events += "${now()}:vibrate:$kind" }
    override fun setDuckHold(active: Boolean) { events += "${now()}:duck:$active" }
}

@OptIn(ExperimentalCoroutinesApi::class)
class EngineTest {
    private class Rig(val test: TestScope, var settings: Settings) {
        val out = RecordingOutput { test.currentTime }
        val cues = CueController({ settings }, out)
        val engine = TimerEngine(test.backgroundScope, { test.currentTime }, { settings }, cues)
    }

    private fun TestScope.rig(settings: Settings = Settings()) = Rig(this, settings)

    private val twoSteps = listOf(
        IntervalStep(PhaseType.Work, 5),
        IntervalStep(PhaseType.Rest, 4),
    )

    @Test
    fun loadIsIdleAtTheFirstStep() = runTest {
        val r = rig()
        r.engine.load(twoSteps)
        val s = r.engine.state.value
        assertEquals(EngineStatus.Idle, s.status)
        assertEquals(5000, s.remainingMs)
        assertEquals(9000, s.totalRemainingMs)
        assertEquals(2, s.totalSteps)
        assertEquals(PhaseType.Work, s.phase)
    }

    /**
     * Default settings: 1 start beep, 3 end beeps, pip / blip / chirp tones.
     * The end train fires when whole seconds left drop to 3, 2, 1 (first 50 ms
     * tick under each second) and DOOOO on 0, exactly like the Flutter engine.
     */
    @Test
    fun startTrainThenEndTrainThenNextPhase() = runTest {
        val r = rig()
        r.engine.load(twoSteps)
        r.engine.start()
        advanceTimeBy(5001)
        assertEquals(
            listOf(
                "0:tone:pip@0.55",       // start beep ("do")
                "1000:tone:chirp!@1.0",  // confirm one count later ("DOOOO")
                "1050:tone:blip@0.55",   // 3 s left
                "2050:tone:blip@0.55",   // 2 s left
                "3050:tone:blip@0.55",   // 1 s left
                "4050:tone:chirp!@1.0",  // zero beat
                "5000:tone:pip@0.55",    // next phase start train begins as the phase ends
            ),
            r.out.tones,
        )
        assertEquals(PhaseType.Rest, r.engine.state.value.phase)
        assertEquals(1, r.engine.state.value.index)
        advanceTimeBy(1000)
        assertEquals("6000:tone:chirp!@1.0", r.out.tones.last())
    }

    @Test
    fun finishingPlaysCompleteAndReleasesDuck() = runTest {
        val r = rig(Settings(lowerMusicDuringWorkout = true))
        r.engine.load(listOf(IntervalStep(PhaseType.Work, 2)))
        r.engine.start()
        advanceTimeBy(2300)
        assertEquals(EngineStatus.Finished, r.engine.state.value.status)
        assertEquals("0:duck:true", r.out.events.first())
        assertEquals("2000:tone:chime!@1.0", r.out.tones.last())
        assertEquals("2000:duck:false", r.out.events.last())
    }

    @Test
    fun musicIsOnlyLoweredWhenBeepsCanActuallyPlay() = runTest {
        val silent = listOf(
            Settings(lowerMusicDuringWorkout = true, alertSounds = false),
            Settings(lowerMusicDuringWorkout = true, startBeepCount = 0, endBeepCount = 0),
        )
        for (s in silent) {
            val r = rig(s)
            r.engine.load(listOf(IntervalStep(PhaseType.Work, 2)))
            r.engine.start()
            advanceTimeBy(2300)
            assertTrue(r.out.events.none { ":duck:true" in it }, "no ducking for $s")
        }
        // One slider at zero is fine as long as the other still beeps.
        val r = rig(Settings(lowerMusicDuringWorkout = true, startBeepCount = 0, endBeepCount = 2))
        r.engine.load(listOf(IntervalStep(PhaseType.Work, 2)))
        val startedAt = currentTime
        r.engine.start()
        assertEquals("$startedAt:duck:true", r.out.events.first())
    }

    @Test
    fun duckHoldFollowsSettingsChangesWhileRunning() = runTest {
        val r = rig(Settings(lowerMusicDuringWorkout = true))
        r.engine.load(listOf(IntervalStep(PhaseType.Work, 20)))
        r.engine.start()
        advanceTimeBy(1000)
        r.settings = r.settings.copy(alertSounds = false)
        r.cues.onSettingsChanged()
        assertEquals("1000:duck:false", r.out.events.last())
        r.settings = r.settings.copy(alertSounds = true)
        r.cues.onSettingsChanged()
        assertEquals("1000:duck:true", r.out.events.last())
    }

    @Test
    fun pauseHoldsRemainingAndResumeContinues() = runTest {
        val r = rig(Settings(startBeepCount = 0, endBeepCount = 0))
        r.engine.load(twoSteps)
        r.engine.start()
        advanceTimeBy(2000)
        r.engine.pause()
        val held = r.engine.state.value.remainingMs
        assertEquals(EngineStatus.Paused, r.engine.state.value.status)
        advanceTimeBy(10_000)
        assertEquals(held, r.engine.state.value.remainingMs)
        assertEquals(3000, held)
        r.engine.resume()
        advanceTimeBy(3100)
        assertEquals(PhaseType.Rest, r.engine.state.value.phase)
    }

    @Test
    fun skipAdvancesAndStopResets() = runTest {
        val r = rig(Settings(startBeepCount = 0, endBeepCount = 0))
        r.engine.load(twoSteps)
        r.engine.start()
        r.engine.skip()
        assertEquals(1, r.engine.state.value.index)
        r.engine.stop()
        val s = r.engine.state.value
        assertEquals(EngineStatus.Idle, s.status)
        assertEquals(0, s.index)
        assertEquals(5000, s.remainingMs)
    }

    @Test
    fun alertSoundsOffStillVibrates() = runTest {
        val r = rig(Settings(alertSounds = false, vibrateOnAlert = true, startBeepCount = 1, endBeepCount = 0))
        r.engine.load(twoSteps)
        r.engine.start()
        advanceTimeBy(1100)
        assertTrue(r.out.tones.isEmpty())
        assertTrue(r.out.events.any { "vibrate:Phase" in it })
        assertTrue(r.out.events.any { "vibrate:Confirm" in it })
    }

    @Test
    fun cuePolicyMatchesFlutter() {
        assertEquals(0.55, CueController.volumeFor(CueKind.Phase))
        assertEquals(0.55, CueController.volumeFor(CueKind.Countdown))
        assertEquals(1.0, CueController.volumeFor(CueKind.Confirm))
        assertEquals(1.0, CueController.volumeFor(CueKind.Complete))
        assertTrue(CueController.emphasisFor(CueKind.Confirm))
        assertTrue(CueController.emphasisFor(CueKind.Complete))
        assertTrue(!CueController.emphasisFor(CueKind.Phase))
    }
}
