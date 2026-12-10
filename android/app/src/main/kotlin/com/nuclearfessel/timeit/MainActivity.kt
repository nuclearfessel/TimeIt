package com.nuclearfessel.timeit

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.runtime.saveable.rememberSaveable
import com.nuclearfessel.timeit.core.AppAppearance
import com.nuclearfessel.timeit.ds.TimeItTheme
import com.nuclearfessel.timeit.ui.HomeScreen
import com.nuclearfessel.timeit.ui.RunScreen

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val app = application as TimeItApplication
        enableEdgeToEdge()
        setContent {
            val settings by app.settings.state.collectAsState()
            val dark = settings.appearance == AppAppearance.Dark
            val timers by app.timers.timers.collectAsState()
            // Id of the timer being run, or null for Home. Run is not saved across
            // process death (Flutter did not restore it either).
            var runId by rememberSaveable { mutableStateOf<String?>(null) }
            val running = runId?.let { id -> timers.firstOrNull { it.id == id } }
            TimeItTheme(dark = dark) {
                if (running != null) {
                    RunScreen(running, app, onClose = { runId = null })
                } else {
                    HomeScreen(
                        timers = app.timers,
                        settings = app.settings,
                        onRun = { runId = it.id },
                    )
                }
            }
        }
    }
}
