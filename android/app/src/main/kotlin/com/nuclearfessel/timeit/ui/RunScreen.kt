package com.nuclearfessel.timeit.ui

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.os.SystemClock
import androidx.activity.compose.BackHandler
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.ContextCompat
import androidx.activity.compose.LocalActivity
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawing
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clipToBounds
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.layout.Layout
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.view.WindowCompat
import com.nuclearfessel.timeit.TimeItApplication
import com.nuclearfessel.timeit.audio.AndroidCueOutput
import com.nuclearfessel.timeit.core.CueController
import com.nuclearfessel.timeit.core.EngineStatus
import com.nuclearfessel.timeit.core.IntervalStep
import com.nuclearfessel.timeit.core.MonotonicClock
import com.nuclearfessel.timeit.core.TimerEngine
import com.nuclearfessel.timeit.core.WorkoutTimer
import com.nuclearfessel.timeit.core.formatDuration
import com.nuclearfessel.timeit.core.formatSeconds
import com.nuclearfessel.timeit.core.PhaseType
import com.nuclearfessel.timeit.ds.TimeIt
import com.nuclearfessel.timeit.ds.TimeItControlShape
import com.nuclearfessel.timeit.ds.TimeItIcon
import com.nuclearfessel.timeit.ds.TimeItIconButton
import com.nuclearfessel.timeit.ds.TimeItOnChromeButton
import com.nuclearfessel.timeit.ds.TimeItOnChromeButtonVariant
import com.nuclearfessel.timeit.ds.TimeItRunProgress
import com.nuclearfessel.timeit.ds.TimeItTimerDigits
import com.nuclearfessel.timeit.ds.TimeItType
import com.nuclearfessel.timeit.tokens.TimeItComponent
import com.nuclearfessel.timeit.tokens.TimeItPrimitive
import com.nuclearfessel.timeit.tokens.TimeItSemantic

/** Run screen: phase-colored field, big digits, up-next strip and controls. */
@Composable
fun RunScreen(timer: WorkoutTimer, app: TimeItApplication, onClose: () -> Unit) {
    val colors = TimeIt.colors
    val view = LocalView.current
    val activity = LocalActivity.current
    val scope = rememberCoroutineScope()
    val settings by app.settings.state.collectAsState()

    val output = remember { AndroidCueOutput(app).also { it.workoutTitle = timer.name } }
    val cues = remember { CueController({ app.settings.current }, output) }
    val engine = remember {
        TimerEngine(
            scope = scope,
            clock = MonotonicClock { SystemClock.elapsedRealtime() },
            settings = { app.settings.current },
            cues = cues,
        ).also { it.load(timer.expand(skipLastRest = app.settings.current.skipLastRest)) }
    }
    val state by engine.state.collectAsState()

    BackHandler(onBack = onClose)

    // The ongoing-workout notification (needed to keep running with the screen off) is
    // hidden on Android 13+ unless notifications are allowed, so ask once on the run screen.
    val askNotifications = rememberLauncherForActivityResult(ActivityResultContracts.RequestPermission()) {}
    LaunchedEffect(Unit) {
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(app, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            runCatching { askNotifications.launch(Manifest.permission.POST_NOTIFICATIONS) }
        }
    }

    DisposableEffect(engine) {
        onDispose {
            engine.dispose()
            output.release()
        }
    }
    // Duck-hold follows Lower music, Alert sounds and the beep sliders while a workout is active.
    LaunchedEffect(settings.lowerMusicDuringWorkout, settings.hasAudibleBeeps) { cues.onSettingsChanged() }

    // Keep the screen awake while running or paused (Settings).
    val hold = settings.keepScreenOnDuringWorkout &&
        (state.status == EngineStatus.Running || state.status == EngineStatus.Paused)
    DisposableEffect(hold) {
        view.keepScreenOn = hold
        onDispose { view.keepScreenOn = false }
    }

    // Light status/navigation icons over the phase color; restore on exit.
    DisposableEffect(activity) {
        val window = activity?.window
        val controller = window?.let { WindowCompat.getInsetsController(it, view) }
        val previous = controller?.isAppearanceLightStatusBars
        val previousNav = controller?.isAppearanceLightNavigationBars
        controller?.isAppearanceLightStatusBars = false
        controller?.isAppearanceLightNavigationBars = false
        onDispose {
            if (previous != null) controller.isAppearanceLightStatusBars = previous
            if (previousNav != null) controller.isAppearanceLightNavigationBars = previousNav
        }
    }

    // Spoken status for screen readers on every phase / status change.
    LaunchedEffect(state.status, state.index) {
        val message = when (state.status) {
            EngineStatus.Running, EngineStatus.Paused ->
                "${state.phase?.label ?: "Phase"}, ${state.remainingMs / 1000} seconds"
            EngineStatus.Finished -> "Workout complete"
            EngineStatus.Idle -> null
        }
        if (message != null) {
            @Suppress("DEPRECATION")
            view.announceForAccessibility(message)
        }
    }

    val finished = state.status == EngineStatus.Finished
    val bg = when {
        finished -> colors.phaseComplete
        else -> when (state.phase) {
            PhaseType.Standby -> colors.phaseStandby
            PhaseType.Work -> colors.phaseWork
            PhaseType.Rest -> colors.phaseRest
            null -> colors.bg
        }
    }
    val onBg = colors.onChrome

    Column(
        Modifier
            .fillMaxSize()
            .background(bg)
            .windowInsetsPadding(WindowInsets.safeDrawing)
            .padding(
                start = TimeItSemantic.spaceInsetSm.dp,
                top = TimeItPrimitive.space2.dp,
                end = TimeItSemantic.spaceInsetSm.dp,
                bottom = TimeItSemantic.spaceInsetSm.dp,
            ),
    ) {
        TimerPane(
            title = timer.name,
            phaseLabel = if (finished) "Done" else (state.phase?.label?.uppercase() ?: ""),
            digits = formatDuration((state.remainingMs / 1000).toInt()),
            progress = if (finished) 1f else state.phaseProgress.toFloat(),
            stepSummary = if (finished) {
                "Workout complete"
            } else {
                "Step ${state.index + 1} of ${state.totalSteps} · " +
                    "${formatDuration((state.totalRemainingMs / 1000).toInt())} left"
            },
            showProgress = !finished,
            onClose = onClose,
            onBg = onBg,
            modifier = Modifier.weight(1f),
        )
        Spacer(Modifier.height(TimeItSemantic.spaceInsetSm.dp))
        val hasNext = state.index + 1 < state.totalSteps && !finished
        UpNext(next = if (hasNext) engine.stepAt(state.index + 1) else null, onBg = onBg)
        Spacer(Modifier.height(TimeItSemantic.spaceInsetSm.dp))
        Controls(
            status = state.status,
            onBg = onBg,
            onReset = engine::stop,
            onPrimary = {
                if (finished) {
                    engine.stop()
                    engine.start()
                } else {
                    engine.toggle()
                }
            },
            onSkip = if (finished) null else engine::skip,
        )
    }
}

@Composable
private fun TimerPane(
    title: String,
    phaseLabel: String,
    digits: String,
    progress: Float,
    stepSummary: String,
    showProgress: Boolean,
    onClose: () -> Unit,
    onBg: Color,
    modifier: Modifier = Modifier,
) {
    Column(modifier.fillMaxWidth()) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            TimeItIconButton(icon = TimeItIcon.Close, onClick = onClose, contentDescription = "Close", color = onBg)
            BasicText(
                title,
                modifier = Modifier.weight(1f),
                style = TimeItType.runMeta.copy(
                    fontSize = 14.sp,
                    lineHeight = androidx.compose.ui.unit.TextUnit.Unspecified,
                    color = onBg.copy(alpha = 0.9f),
                    textAlign = TextAlign.Center,
                ),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis,
            )
            Spacer(Modifier.width(48.dp))
        }
        BoxWithConstraints(Modifier.weight(1f).fillMaxWidth().clipToBounds()) {
            val digitSize = (maxWidth.value / 3.8f).coerceIn(40f, 96f)
            val tight = maxHeight < 220.dp
            val gap = if (tight) 6.dp else 12.dp
            val inner = maxWidth - 16.dp
            ScaleDownCenter(Modifier.fillMaxSize().padding(horizontal = 8.dp), maxContentWidth = inner) {
                Column(
                    Modifier.widthIn(max = inner),
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.Center,
                ) {
                    BasicText(
                        phaseLabel,
                        style = (if (tight) TimeItType.phaseLabelTight else TimeItType.phaseLabel)
                            .copy(color = onBg.copy(alpha = 0.92f)),
                    )
                    Spacer(Modifier.height(gap))
                    TimeItTimerDigits(digits, color = onBg, fontSizeSp = digitSize, compact = tight)
                    Spacer(Modifier.height(if (tight) 8.dp else 16.dp))
                    if (showProgress) {
                        TimeItRunProgress(progress, Modifier.width(inner))
                    }
                    Spacer(Modifier.height(gap))
                    BasicText(
                        stepSummary,
                        style = TimeItType.runMeta.copy(
                            color = onBg.copy(alpha = 0.85f),
                            lineHeight = androidx.compose.ui.unit.TextUnit.Unspecified,
                            textAlign = TextAlign.Center,
                        ),
                    )
                }
            }
        }
    }
}

/**
 * Flutter `FittedBox(fit: scaleDown)`: measures the child unconstrained in
 * height, then scales it down uniformly to fit, centered.
 */
@Composable
private fun ScaleDownCenter(
    modifier: Modifier,
    maxContentWidth: androidx.compose.ui.unit.Dp,
    content: @Composable () -> Unit,
) {
    Layout(content = content, modifier = modifier) { measurables, constraints ->
        val maxW = maxContentWidth.roundToPx()
        val child = measurables.first().measure(
            Constraints(minWidth = 0, maxWidth = maxW, minHeight = 0, maxHeight = Constraints.Infinity),
        )
        val availW = constraints.maxWidth
        val availH = constraints.maxHeight
        val scale = minOf(1f, availW.toFloat() / child.width, availH.toFloat() / child.height)
        layout(availW, availH) {
            val x = (availW - child.width) / 2
            val y = (availH - child.height) / 2
            child.placeWithLayer(x, y) {
                scaleX = scale
                scaleY = scale
            }
        }
    }
}

@Composable
private fun UpNext(next: IntervalStep?, onBg: Color) {
    val colors = TimeIt.colors
    val text = if (next == null) "Up next: " else "Up next: ${next.type.label} · ${formatSeconds(next.seconds)}"
    BasicText(
        text,
        modifier = Modifier
            .fillMaxWidth()
            .background(
                if (next == null) Color.Transparent else colors.onChromeInk.copy(alpha = 0.18f),
                TimeItControlShape,
            )
            .padding(
                horizontal = TimeItSemantic.spaceInsetSm.dp,
                vertical = TimeItSemantic.spaceInsetSm.dp,
            ),
        style = TimeItType.runMeta.copy(
            color = onBg.copy(alpha = if (next == null) 0f else 0.9f),
            textAlign = TextAlign.Center,
        ),
    )
}

@Composable
private fun Controls(
    status: EngineStatus,
    onBg: Color,
    onReset: () -> Unit,
    onPrimary: () -> Unit,
    onSkip: (() -> Unit)?,
) {
    val label = when (status) {
        EngineStatus.Finished -> "Restart"
        EngineStatus.Running -> "Pause"
        EngineStatus.Paused -> "Resume"
        EngineStatus.Idle -> "Start"
    }
    val h = TimeItComponent.onChromeHeightWide.dp
    Row(horizontalArrangement = Arrangement.spacedBy(TimeItComponent.onChromeGapWide.dp)) {
        TimeItOnChromeButton(
            "Reset", onReset, Modifier.weight(1f),
            variant = TimeItOnChromeButtonVariant.Outlined, height = h,
        )
        TimeItOnChromeButton(label, onPrimary, Modifier.weight(2f), height = h)
        TimeItOnChromeButton(
            "Skip", onSkip, Modifier.weight(1f),
            variant = TimeItOnChromeButtonVariant.Outlined, height = h,
        )
    }
}
