package com.nuclearfessel.timeit.core

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

// Port of app/lib/services/timer_engine.dart. Behavior (tick rate, cue timing,
// pause/resume, skip, finish) is meant to match the Flutter engine exactly.

enum class EngineStatus { Idle, Running, Paused, Finished }

/** Source of monotonic milliseconds. Injected so tests can run on virtual time. */
fun interface MonotonicClock {
    fun nowMs(): Long
}

/** Immutable snapshot the UI renders. A new one is emitted on every tick. */
data class EngineState(
    val status: EngineStatus = EngineStatus.Idle,
    val index: Int = 0,
    val totalSteps: Int = 0,
    val step: IntervalStep? = null,
    val remainingMs: Long = 0,
    val totalRemainingMs: Long = 0,
    val phaseProgress: Double = 0.0,
) {
    val phase: PhaseType? get() = step?.type
}

class TimerEngine(
    private val scope: CoroutineScope,
    private val clock: MonotonicClock,
    private val settings: () -> Settings,
    private val cues: CueController,
) {
    private var schedule: List<IntervalStep> = emptyList()
    private var index = 0
    private var status = EngineStatus.Idle

    /** Absolute end of the current phase (monotonic ms) while running. */
    private var phaseEndsAtMs: Long? = null
    private var remainingWhenPausedMs = 0L
    private var ticker: Job? = null
    private var lastSecond = -1

    /** End-train DOOOO already fired on the zero beat (not at phase expiry). */
    private var endConfirmPlayed = false

    private val _state = MutableStateFlow(EngineState())
    val state: StateFlow<EngineState> = _state.asStateFlow()

    private val currentStep: IntervalStep? get() = schedule.getOrNull(index)

    /** Step at [i] in the loaded schedule (for the "Up next" strip). */
    fun stepAt(i: Int): IntervalStep? = schedule.getOrNull(i)

    private fun remainingMs(): Long = when {
        status == EngineStatus.Paused || status == EngineStatus.Idle -> remainingWhenPausedMs
        status == EngineStatus.Finished -> 0
        phaseEndsAtMs == null -> (currentStep?.seconds ?: 0) * 1000L
        else -> (phaseEndsAtMs!! - clock.nowMs()).coerceAtLeast(0)
    }

    private fun publish() {
        val left = remainingMs()
        var total = left
        for (i in index + 1 until schedule.size) total += schedule[i].seconds * 1000L
        val stepSeconds = currentStep?.seconds ?: 0
        val progress = if (stepSeconds <= 0) 1.0 else (1 - (left / 1000.0) / stepSeconds).coerceIn(0.0, 1.0)
        _state.value = EngineState(
            status = status,
            index = index,
            totalSteps = schedule.size,
            step = currentStep,
            remainingMs = left,
            totalRemainingMs = total,
            phaseProgress = progress,
        )
    }

    fun load(steps: List<IntervalStep>) {
        ticker?.cancel()
        schedule = steps.toList()
        index = 0
        status = EngineStatus.Idle
        phaseEndsAtMs = null
        remainingWhenPausedMs = (currentStep?.seconds ?: 0) * 1000L
        lastSecond = -1
        endConfirmPlayed = false
        publish()
    }

    fun start() {
        if (schedule.isEmpty()) return
        if (status == EngineStatus.Finished) {
            index = 0
            remainingWhenPausedMs = (currentStep?.seconds ?: 0) * 1000L
        }
        if (status == EngineStatus.Idle) {
            remainingWhenPausedMs = (currentStep?.seconds ?: 0) * 1000L
        }

        val seedMs = if (remainingWhenPausedMs > 0) remainingWhenPausedMs
        else (currentStep?.seconds ?: 0) * 1000L

        status = EngineStatus.Running
        phaseEndsAtMs = clock.nowMs() + seedMs
        // Allow the first end-beep second (e.g. remaining == 3) to fire in tick.
        lastSecond = (seedMs / 1000).toInt() + 1
        endConfirmPlayed = false
        // Duck other audio for the whole run when Lower music is on, then play
        // the start train: do do do DOOOO.
        scope.launch(start = CoroutineStart.UNDISPATCHED) {
            cues.setWorkoutActive(true)
            cues.playStartTrain()
        }
        startTicker()
        publish()
    }

    fun pause() {
        if (status != EngineStatus.Running) return
        cues.cancelRepeats()
        cues.setWorkoutActive(false)
        remainingWhenPausedMs = remainingMs()
        phaseEndsAtMs = null
        status = EngineStatus.Paused
        ticker?.cancel()
        publish()
    }

    fun resume() {
        if (status != EngineStatus.Paused) return
        status = EngineStatus.Running
        phaseEndsAtMs = clock.nowMs() + remainingWhenPausedMs
        cues.setWorkoutActive(true)
        startTicker()
        publish()
    }

    fun toggle() {
        when (status) {
            EngineStatus.Running -> pause()
            EngineStatus.Paused -> resume()
            EngineStatus.Idle, EngineStatus.Finished -> start()
        }
    }

    fun skip() {
        if (schedule.isEmpty() || status == EngineStatus.Finished) return
        advance(playCue = true)
    }

    fun stop() {
        cues.cancelRepeats()
        cues.setWorkoutActive(false)
        ticker?.cancel()
        phaseEndsAtMs = null
        index = 0
        status = EngineStatus.Idle
        remainingWhenPausedMs = (currentStep?.seconds ?: 0) * 1000L
        lastSecond = -1
        endConfirmPlayed = false
        publish()
    }

    private fun startTicker() {
        ticker?.cancel()
        ticker = scope.launch {
            while (isActive) {
                delay(TICK_MS)
                tick()
            }
        }
    }

    internal fun tick() {
        if (status != EngineStatus.Running || phaseEndsAtMs == null) return
        val leftMs = remainingMs()
        val secs = (leftMs / 1000).toInt()
        if (secs != lastSecond) {
            lastSecond = secs
            val endCount = settings().endBeepCount.coerceIn(0, MAX_BEEP_COUNT)
            // End train on the same 1s grid as start: ...3,2,1 do's then DOOOO on 0.
            if (endCount > 0 && secs > 0 && secs <= endCount) {
                cues.play(CueKind.Countdown)
            } else if (secs == 0 && !endConfirmPlayed) {
                endConfirmPlayed = true
                cues.play(CueKind.Confirm)
            }
        }
        publish()
        if (leftMs <= 0) advance(playCue = true)
    }

    private fun advance(playCue: Boolean) {
        val alreadyConfirmed = endConfirmPlayed
        if (index >= schedule.size - 1) {
            cues.cancelRepeats()
            ticker?.cancel()
            phaseEndsAtMs = null
            status = EngineStatus.Finished
            remainingWhenPausedMs = 0
            endConfirmPlayed = false
            // Last phase: confirm on the zero beat (if not yet), then finish cue.
            scope.launch(start = CoroutineStart.UNDISPATCHED) {
                if (playCue) {
                    if (!alreadyConfirmed) {
                        cues.play(CueKind.Confirm)
                        delay(1000)
                    }
                    cues.play(CueKind.Complete)
                }
                cues.setWorkoutActive(false)
            }
            publish()
            return
        }
        index += 1
        remainingWhenPausedMs = currentStep!!.seconds * 1000L
        phaseEndsAtMs = clock.nowMs() + remainingWhenPausedMs
        // Allow end-beep at remaining == phase length when it falls in the window.
        lastSecond = currentStep!!.seconds + 1
        endConfirmPlayed = false
        status = EngineStatus.Running
        if (playCue) {
            // Confirm already on the zero beat; then next phase start train.
            scope.launch(start = CoroutineStart.UNDISPATCHED) {
                if (!alreadyConfirmed) {
                    cues.play(CueKind.Confirm)
                    delay(1000)
                }
                cues.playStartTrain()
            }
        }
        if (ticker?.isActive != true) startTicker()
        publish()
    }

    fun dispose() {
        ticker?.cancel()
        cues.dispose()
    }

    companion object {
        const val TICK_MS = 50L
    }
}
