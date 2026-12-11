package com.nuclearfessel.timeit.core

import kotlinx.coroutines.delay

// Port of the *policy* in app/lib/services/cue_audio.dart: which tone plays for
// which cue, at what volume, and how the start-of-phase train is paced. The
// platform only supplies the primitives in CueOutput (play a wav, vibrate,
// hold the "duck other audio" session), so both apps cue identically.

enum class CueKind { Phase, Countdown, Confirm, Complete }

/** Platform primitives. Implemented with MediaPlayer/AudioFocus on Android and AVAudioSession on iOS. */
interface CueOutput {
    /** Stops any beep still playing, then plays the asset at [volume] (0.0-1.0). Must not block. */
    fun playTone(tone: AlertTone, emphasis: Boolean, volume: Double)

    /** Haptic pulse matching [kind]: light for countdown, medium for phase/confirm, heavy for complete. */
    fun vibrate(kind: CueKind)

    /**
     * Start (true) or stop (false) holding a near-silent looping stream that
     * ducks other apps' audio for the whole running workout.
     */
    fun setDuckHold(active: Boolean)

    /**
     * True while a workout is running (not paused/finished). Platforms use it to keep the
     * timer and its cues alive with the screen locked or another app in front
     * (Android foreground service, iOS background audio).
     */
    fun setWorkoutRunning(active: Boolean) {}
}

class CueController(
    private val settings: () -> Settings,
    private val output: CueOutput,
) {
    private var workoutActive = false
    private var duckHoldOn = false
    private var playGeneration = 0

    fun toneFor(kind: CueKind): AlertTone {
        val s = settings()
        return when (kind) {
            CueKind.Phase -> s.startTone
            CueKind.Countdown -> s.endTone
            CueKind.Confirm -> s.confirmTone
            CueKind.Complete -> s.finishTone
        }
    }

    /** Soft short "do" for start/end trains; full "DOOOO" for confirm/finish. */
    fun play(kind: CueKind) {
        val s = settings()
        // Haptics are independent of alert sounds (vibrate-only workouts).
        if (s.vibrateOnAlert) output.vibrate(kind)
        if (!s.alertSounds) return
        output.playTone(toneFor(kind), emphasisFor(kind), volumeFor(kind))
    }

    /** Preview a tone from Settings (ignores the alert-sounds master switch). */
    fun previewTone(tone: AlertTone, emphasis: Boolean = false, volume: Double = 1.0) {
        output.playTone(tone, emphasis, volume.coerceIn(0.0, 1.0))
    }

    /** Call when the run is running (start/resume) or not (pause/stop/finished). */
    fun setWorkoutActive(active: Boolean) {
        workoutActive = active
        output.setWorkoutRunning(active)
        syncDuckHold()
    }

    /** Re-evaluate the duck hold after Lower music, Alert sounds or a beep slider changes. */
    fun onSettingsChanged() = syncDuckHold()

    private fun syncDuckHold() {
        val s = settings()
        val want = workoutActive && s.lowerMusicDuringWorkout && s.hasAudibleBeeps
        if (want != duckHoldOn) {
            duckHoldOn = want
            output.setDuckHold(want)
        }
    }

    /**
     * Start-of-phase train: N start beeps (1/s), then confirm on the next count.
     * When N is 0, only the confirm plays.
     */
    suspend fun playStartTrain() {
        val n = settings().startBeepCount.coerceIn(0, MAX_BEEP_COUNT)
        val generation = ++playGeneration
        repeat(n) {
            if (generation != playGeneration) return
            play(CueKind.Phase)
            // Always wait one count after each beep so confirm lands on the next beat.
            delay(1000)
            if (generation != playGeneration) return
        }
        play(CueKind.Confirm)
    }

    /** Stops an in-flight one-per-second start-beep / confirm sequence. */
    fun cancelRepeats() {
        playGeneration++
    }

    fun dispose() {
        cancelRepeats()
        workoutActive = false
        syncDuckHold()
    }

    companion object {
        fun volumeFor(kind: CueKind): Double = when (kind) {
            CueKind.Phase, CueKind.Countdown -> 0.55
            CueKind.Confirm, CueKind.Complete -> 1.0
        }

        fun emphasisFor(kind: CueKind): Boolean =
            kind == CueKind.Confirm || kind == CueKind.Complete
    }
}
