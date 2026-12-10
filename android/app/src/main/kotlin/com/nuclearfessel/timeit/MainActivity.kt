package com.nuclearfessel.timeit

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import com.nuclearfessel.timeit.core.AppAppearance
import com.nuclearfessel.timeit.ds.TimeItTheme
import com.nuclearfessel.timeit.ui.HomeScreen

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val app = application as TimeItApplication
        enableEdgeToEdge()
        setContent {
            val settings by app.settings.state.collectAsState()
            val dark = settings.appearance == AppAppearance.Dark
            TimeItTheme(dark = dark) {
                HomeScreen(timers = app.timers, settings = app.settings)
            }
        }
    }
}
