package com.nuclearfessel.timeit.core

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonObject
import kotlin.time.ExperimentalTime

/** Port of app/lib/services/timer_store.dart. */
@OptIn(ExperimentalTime::class)
class TimerRepository(
    private val store: KeyValueStore,
    private val now: () -> kotlin.time.Instant = ::nowInstant,
) {
    private val _timers = MutableStateFlow<List<WorkoutTimer>>(emptyList())

    /** Timers in the user's order (top of the home screen first). */
    val timers: StateFlow<List<WorkoutTimer>> = _timers.asStateFlow()

    var loaded: Boolean = false
        private set

    fun load() {
        val raw = store.getString(KEY)
        var list = if (!raw.isNullOrEmpty()) {
            (Json.parseToJsonElement(raw) as JsonArray).map { WorkoutTimer.fromJson(it as JsonObject) }
        } else {
            emptyList()
        }
        if (store.getBoolean(MANUAL_ORDER_KEY) != true) {
            // Before manual ordering existed the home screen sorted by last
            // edited; keep that order once and save it.
            list = list.sortedByDescending { it.updatedAt }
            _timers.value = list
            persist()
            store.putBoolean(MANUAL_ORDER_KEY, true)
        }
        _timers.value = list
        loaded = true
    }

    fun byId(id: String): WorkoutTimer? = _timers.value.firstOrNull { it.id == id }

    /** Saves a timer. An existing timer keeps its place; a new one goes to the top. */
    fun upsert(timer: WorkoutTimer) {
        val stamped = timer.copy(updatedAt = now())
        val list = _timers.value.toMutableList()
        val index = list.indexOfFirst { it.id == stamped.id }
        if (index >= 0) list[index] = stamped else list.add(0, stamped)
        commit(list)
    }

    /** Adds [timer] directly below the timer with [afterId] (used by Duplicate). */
    fun insertAfter(afterId: String, timer: WorkoutTimer) {
        val stamped = timer.copy(updatedAt = now())
        val list = _timers.value.toMutableList()
        val index = list.indexOfFirst { it.id == afterId }
        list.add(if (index >= 0) index + 1 else 0, stamped)
        commit(list)
    }

    /**
     * Moves a timer. [newIndex] is the final position (already adjusted for the
     * removal), as given by a reorderable list's "reorder item" callback.
     */
    fun reorder(oldIndex: Int, newIndex: Int) {
        val list = _timers.value.toMutableList()
        if (oldIndex !in list.indices) return
        val target = newIndex.coerceIn(0, list.lastIndex)
        if (target == oldIndex) return
        list.add(target, list.removeAt(oldIndex))
        commit(list)
    }

    fun delete(id: String) {
        commit(_timers.value.filterNot { it.id == id })
    }

    private fun commit(list: List<WorkoutTimer>) {
        _timers.value = list
        persist()
    }

    private fun persist() {
        store.putString(KEY, JsonArray(_timers.value.map { it.toJson() }).toString())
    }

    companion object {
        const val KEY = "timeit.workout_timers.v1"
        const val MANUAL_ORDER_KEY = "timeit.workout_timers.manual_order.v1"
    }
}
