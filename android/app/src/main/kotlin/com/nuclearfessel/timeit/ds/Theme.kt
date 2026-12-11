package com.nuclearfessel.timeit.ds

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.background
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.ReadOnlyComposable
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import com.nuclearfessel.timeit.tokens.TimeItColors
import com.nuclearfessel.timeit.tokens.TimeItPalette

/**
 * Colors for the active theme. Generated tokens are 0xAARRGGBB longs; this
 * wraps them as Compose colors under the same names as the Flutter
 * `TimeItColorSemantic` so both apps read the same.
 */
class TimeItColorScheme(val dark: Boolean, private val p: TimeItPalette) {
    val bg = Color(p.colorBg)
    val surface = Color(p.colorSurface)
    val surfaceElevated = Color(p.colorSurfaceElevated)
    val line = Color(p.colorLine)
    val border = Color(p.colorBorder)
    val borderStrong = Color(p.colorBorderStrong)
    val fg = Color(p.colorFg)
    val mute = Color(p.colorMute)
    val accent = Color(p.colorAccent)
    val onAccent = Color(p.colorOnAccent)
    val link = Color(p.colorLink)
    val error = Color(p.colorError)
    val phaseStandby = Color(p.colorPhaseStandby)
    val phaseWork = Color(p.colorPhaseWork)
    val phaseRest = Color(p.colorPhaseRest)
    val phaseComplete = Color(p.colorPhaseComplete)
    val pressOnAccent = Color(p.colorOverlayPressOnAccent)
    val hoverOnAccent = Color(p.colorOverlayHoverOnAccent)
    val pressOnSurface = Color(p.colorOverlayPressOnSurface)
    val hoverOnSurface = Color(p.colorOverlayHoverOnSurface)
    val scrim = Color(p.colorScrim)
    val onChrome = Color(p.colorOnChrome)
    val onChromeInk = Color(p.colorOnChromeInk)
    val palette: TimeItPalette get() = p
}

private val lightScheme = TimeItColorScheme(dark = false, TimeItColors.light)
private val darkScheme = TimeItColorScheme(dark = true, TimeItColors.dark)

val LocalTimeItColors = staticCompositionLocalOf { darkScheme }

object TimeIt {
    val colors: TimeItColorScheme
        @Composable @ReadOnlyComposable get() = LocalTimeItColors.current
}

@Composable
fun TimeItTheme(dark: Boolean, content: @Composable () -> Unit) {
    val scheme = if (dark) darkScheme else lightScheme
    CompositionLocalProvider(LocalTimeItColors provides scheme) {
        Box(Modifier.fillMaxSize().background(scheme.bg)) { content() }
    }
}
