package com.nuclearfessel.timeit.core

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

// Port of the editing rules in app/lib/screens/editor_screen.dart. Both apps drive
// the editor through this class, so every edit (clamps, defaults, validation)
// behaves identically on Android and iOS.

const val MAX_PHASE_MINUTES = 99
const val MAX_PHASE_SECONDS_PART = 60

/** Longest phase the wheel can express: 99 min 60 s. */
const val MAX_PHASE_SECONDS = MAX_PHASE_MINUTES * 60 + MAX_PHASE_SECONDS_PART

sealed interface SaveResult {
    data class Ok(val timer: WorkoutTimer) : SaveResult
    data class Invalid(val message: String) : SaveResult
}

class EditorDraft(initial: WorkoutTimer, val isNew: Boolean) {
    private val _timer = MutableStateFlow(initial)
    val timer: StateFlow<WorkoutTimer> = _timer.asStateFlow()

    val current: WorkoutTimer get() = _timer.value

    private fun update(block: (WorkoutTimer) -> WorkoutTimer) {
        _timer.value = block(_timer.value)
    }

    private fun updateSimple(steps: List<IntervalStep>) =
        update { it.copy(simpleSteps = steps).withSimpleScalarsFromSteps() }

    fun setName(name: String) = update { it.copy(name = name) }

    // --- Simple -------------------------------------------------------------

    fun addSimplePhase(type: PhaseType) =
        updateSimple(current.simpleSteps + IntervalStep(type, type.defaultSeconds))

    fun reorderSimple(oldIndex: Int, newIndex: Int) =
        updateSimple(current.simpleSteps.moved(oldIndex, newIndex))

    fun setSimpleType(index: Int, type: PhaseType) =
        updateSimple(current.simpleSteps.replaced(index) { it.copy(type = type) })

    fun setSimpleSeconds(index: Int, seconds: Int) {
        val step = current.simpleSteps.getOrNull(index) ?: return
        val min = if (step.type == PhaseType.Work) 1 else 0
        updateSimple(current.simpleSteps.replaced(index) { it.copy(seconds = seconds.coerceIn(min, MAX_PHASE_SECONDS)) })
    }

    fun deleteSimple(index: Int) =
        updateSimple(current.simpleSteps.filterIndexed { i, _ -> i != index })

    fun setRounds(rounds: Int) = update { it.copy(rounds = rounds.coerceIn(1, 99)) }

    // --- Advanced -----------------------------------------------------------

    private fun updateRounds(rounds: List<TimerRound>) = update { it.copy(advancedRounds = rounds) }

    private fun updateRound(roundIndex: Int, block: (TimerRound) -> TimerRound) =
        updateRounds(current.advancedRounds.replaced(roundIndex, block))

    fun addRound() = updateRounds(
        current.advancedRounds + TimerRound(
            steps = listOf(
                IntervalStep(PhaseType.Work, PhaseType.Work.defaultSeconds),
                IntervalStep(PhaseType.Rest, PhaseType.Rest.defaultSeconds),
            ),
        ),
    )

    fun deleteRound(index: Int) =
        updateRounds(current.advancedRounds.filterIndexed { i, _ -> i != index })

    fun duplicateRound(index: Int) {
        val round = current.advancedRounds.getOrNull(index) ?: return
        val copy = TimerRound(name = round.name, steps = round.steps.toList(), repeats = round.repeats)
        updateRounds(current.advancedRounds.toMutableList().apply { add(index + 1, copy) })
    }

    fun renameRound(index: Int, name: String) = updateRound(index) { it.copy(name = name.trim()) }

    fun setRepeats(index: Int, repeats: Int) = updateRound(index) { it.copy(repeats = repeats.coerceIn(1, 99)) }

    fun reorderRounds(oldIndex: Int, newIndex: Int) =
        updateRounds(current.advancedRounds.moved(oldIndex, newIndex))

    fun addPhase(roundIndex: Int, type: PhaseType) =
        updateRound(roundIndex) { it.copy(steps = it.steps + IntervalStep(type, type.defaultSeconds)) }

    fun setPhaseType(roundIndex: Int, stepIndex: Int, type: PhaseType) =
        updateRound(roundIndex) { r -> r.copy(steps = r.steps.replaced(stepIndex) { it.copy(type = type) }) }

    fun setPhaseSeconds(roundIndex: Int, stepIndex: Int, seconds: Int) =
        updateRound(roundIndex) { r ->
            r.copy(steps = r.steps.replaced(stepIndex) { it.copy(seconds = seconds.coerceIn(1, MAX_PHASE_SECONDS)) })
        }

    fun deletePhase(roundIndex: Int, stepIndex: Int) =
        updateRound(roundIndex) { r -> r.copy(steps = r.steps.filterIndexed { i, _ -> i != stepIndex }) }

    fun reorderPhases(roundIndex: Int, oldIndex: Int, newIndex: Int) =
        updateRound(roundIndex) { r -> r.copy(steps = r.steps.moved(oldIndex, newIndex)) }

    // --- Save ---------------------------------------------------------------

    /** Applies the save rules: blank name -> "Untitled timer", and at least one phase. */
    fun validate(): SaveResult {
        var t = current
        val trimmed = t.name.trim()
        t = t.copy(name = if (trimmed.isEmpty()) "Untitled timer" else trimmed)
        if (t.kind == TimerKind.Simple) {
            t = t.withSimpleScalarsFromSteps()
            if (t.simpleSteps.none { it.seconds > 0 }) return SaveResult.Invalid("Add at least one phase.")
        } else if (t.advancedRounds.none { it.activeSteps().isNotEmpty() }) {
            return SaveResult.Invalid("Add at least one phase in a round.")
        }
        return SaveResult.Ok(t)
    }
}

private fun <T> List<T>.replaced(index: Int, block: (T) -> T): List<T> =
    mapIndexed { i, item -> if (i == index) block(item) else item }

/** Move like ReorderableListView.onReorderItem: [newIndex] is the final position. */
private fun <T> List<T>.moved(oldIndex: Int, newIndex: Int): List<T> {
    if (oldIndex !in indices) return this
    val list = toMutableList()
    val item = list.removeAt(oldIndex)
    list.add(newIndex.coerceIn(0, list.size), item)
    return list
}
