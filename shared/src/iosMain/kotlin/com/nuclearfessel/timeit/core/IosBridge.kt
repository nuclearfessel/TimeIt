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
