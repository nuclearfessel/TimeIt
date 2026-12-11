package com.nuclearfessel.timeit.core

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

// Swift cannot collect Kotlin flows directly, so the SwiftUI app watches them
// through this small bridge. Everything stays on the main thread.

/** A scope bound to the main thread for engines and watchers created from Swift. */
fun mainScope(): CoroutineScope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

/** Swift cannot use Kotlin default arguments, so this builds the repository with the real clock. */
fun createTimerRepository(store: KeyValueStore): TimerRepository = TimerRepository(store)

/** Calls [onChange] with the current value, then on every change, until [cancel]. */
class FlowWatcher<T : Any>(flow: StateFlow<T>, scope: CoroutineScope, onChange: (T) -> Unit) {
    private val job: Job = scope.launch { flow.collect { onChange(it) } }

    fun cancel() {
        job.cancel()
    }
}

// Kotlin default arguments, companion objects and enum `entries` are awkward from
// Swift, so the iOS app uses these small helpers instead.

fun makeSimpleTimer(): WorkoutTimer = WorkoutTimer.newSimple()

fun makeAdvancedTimer(): WorkoutTimer = WorkoutTimer.newAdvanced()

fun renameTimer(timer: WorkoutTimer, name: String): WorkoutTimer = timer.copy(name = name)

fun phaseTypes(): List<PhaseType> = PhaseType.entries

fun alertTones(): List<AlertTone> = AlertTone.entries

/** Result of validating the editor draft: either a timer to save or a message to show. */
class DraftOutcome(val timer: WorkoutTimer?, val message: String?)

fun validateDraft(draft: EditorDraft): DraftOutcome = when (val r = draft.validate()) {
    is SaveResult.Ok -> DraftOutcome(r.timer, null)
    is SaveResult.Invalid -> DraftOutcome(null, r.message)
}

fun guideSections(): List<GuideSection> = GuideContent.sections

fun guideJumps(): List<GuideJump> = GuideContent.jumps

fun guideTitle(): String = GuideContent.TITLE

fun guideIntro(): String = GuideContent.INTRO
