package com.nuclearfessel.timeit

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.BackHandler
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import com.nuclearfessel.timeit.core.AppAppearance
import com.nuclearfessel.timeit.ds.TimeItTheme
import com.nuclearfessel.timeit.ui.HomeScreen
import com.nuclearfessel.timeit.ui.RunScreen
import com.nuclearfessel.timeit.ui.SettingsScreen

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val app = application as TimeItApplication
        enableEdgeToEdge()
        setContent {
            val settings by app.settings.state.collectAsState()
            val dark = settings.appearance == AppAppearance.Dark
            val timers by app.timers.timers.collectAsState()
            // Route: "home", "settings", or "run:<timer id>". Run is not saved across
            // process death (Flutter did not restore it either).
            var route by rememberSaveable { mutableStateOf("home") }
            val runId = route.removePrefix("run:").takeIf { route.startsWith("run:") }
            val running = runId?.let { id -> timers.firstOrNull { it.id == id } }
            val view = androidx.compose.ui.platform.LocalView.current
            androidx.compose.runtime.DisposableEffect(dark, running != null) {
                // Status/navigation icon contrast follows the app theme (not the OS theme).
                if (running == null) {
                    val c = androidx.core.view.WindowCompat.getInsetsController(window, view)
                    c.isAppearanceLightStatusBars = !dark
                    c.isAppearanceLightNavigationBars = !dark
                }
                onDispose { }
            }
            TimeItTheme(dark = dark) {
                when {
                    running != null -> RunScreen(running, app, onClose = { route = "home" })
                    route == "settings" -> {
                        BackHandler { route = "home" }
                        SettingsScreen(app, onBack = { route = "home" }, onGuide = { /* Guide: not built yet */ })
                    }
                    else -> HomeScreen(
                        timers = app.timers,
                        settings = app.settings,
                        onRun = { route = "run:${it.id}" },
                        onSettings = { route = "settings" },
                        onCreate = { /* Editor: not built yet */ },
                        onEdit = { /* Editor: not built yet */ },
                    )
                }
            }
        }
    }
}
