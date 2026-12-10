package com.nuclearfessel.timeit.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.dp
import com.nuclearfessel.timeit.R
import com.nuclearfessel.timeit.TimeItApplication
import com.nuclearfessel.timeit.core.AlertTone
import com.nuclearfessel.timeit.core.AppAppearance
import com.nuclearfessel.timeit.core.MAX_BEEP_COUNT
import com.nuclearfessel.timeit.ds.TimeIt
import com.nuclearfessel.timeit.ds.TimeItAppBar
import com.nuclearfessel.timeit.ds.TimeItButton
import com.nuclearfessel.timeit.ds.TimeItButtonVariant
import com.nuclearfessel.timeit.ds.TimeItCard
import com.nuclearfessel.timeit.ds.TimeItDropdown
import com.nuclearfessel.timeit.ds.TimeItIcon
import com.nuclearfessel.timeit.ds.TimeItIconButton
import com.nuclearfessel.timeit.ds.TimeItListRow
import com.nuclearfessel.timeit.ds.TimeItSegment
import com.nuclearfessel.timeit.ds.TimeItSegmented
import com.nuclearfessel.timeit.ds.TimeItSlider
import com.nuclearfessel.timeit.ds.TimeItSwitch
import com.nuclearfessel.timeit.ds.TimeItText
import com.nuclearfessel.timeit.ds.TimeItType

@Composable
fun SettingsScreen(app: TimeItApplication, onBack: () -> Unit, onGuide: () -> Unit) {
    val repo = app.settings
    val s by repo.state.collectAsState()
    val colors = TimeIt.colors

    fun preview(tone: AlertTone, emphasis: Boolean, volume: Double) =
        app.previewCues.playTone(tone, emphasis, volume)

    Column(Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.statusBars)) {
        TimeItAppBar(
            leading = { TimeItIconButton(TimeItIcon.ArrowBack, onClick = onBack, contentDescription = "Back") },
            title = { TimeItText("Settings", TimeItType.header, colors.fg) },
        )
        Column(
            Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(start = 16.dp, top = 8.dp, end = 16.dp)
                .windowInsetsPadding(WindowInsets.navigationBars),
        ) {
            SectionLabel("Appearance")
            Spacer(Modifier.height(8.dp))
            TimeItText("Theme", TimeItType.sheetTitle, colors.fg)
            Spacer(Modifier.height(4.dp))
            TimeItText(
                "Light and Dark are set here. TimeIt does not follow the system theme.",
                TimeItType.subtitle,
                colors.mute,
            )
            Spacer(Modifier.height(12.dp))
            TimeItSegmented(
                segments = listOf(
                    TimeItSegment(AppAppearance.Light, "Light", TimeItIcon.LightMode),
                    TimeItSegment(AppAppearance.Dark, "Dark", TimeItIcon.DarkMode),
                ),
                selected = s.appearance,
                onSelect = repo::setAppearance,
            )
            Spacer(Modifier.height(28.dp))
            SectionLabel("Sound")
            Spacer(Modifier.height(4.dp))
            SwitchRow(
                "Lower music during workout",
                "Other audio, especially music, stays quieter the whole time a workout is running",
                s.lowerMusicDuringWorkout,
                repo::setLowerMusicDuringWorkout,
            )
            SwitchRow(
                "Alert sounds",
                "Start beeps, end beeps, confirm, and workout complete",
                s.alertSounds,
                repo::setAlertSounds,
            )
            Spacer(Modifier.height(8.dp))
            TimeItSlider(
                title = "Start beeps",
                subtitle = "One beep per second at the start of each phase",
                value = s.startBeepCount,
                min = 0,
                max = MAX_BEEP_COUNT,
                enabled = s.alertSounds,
                onChange = repo::setStartBeepCount,
            )
            Spacer(Modifier.height(4.dp))
            ToneDropdown(
                "Start sound", "Short soft “do” at the start of each phase",
                s.startTone, s.alertSounds,
            ) {
                repo.setStartTone(it)
                preview(it, emphasis = false, volume = 0.55)
            }
            Spacer(Modifier.height(12.dp))
            TimeItSlider(
                title = "End beeps",
                subtitle = "How many short “do”s leading into the end of each phase",
                value = s.endBeepCount,
                min = 0,
                max = MAX_BEEP_COUNT,
                enabled = s.alertSounds,
                onChange = repo::setEndBeepCount,
            )
            Spacer(Modifier.height(4.dp))
            ToneDropdown(
                "End sound", "Short soft “do” for the end-of-phase train",
                s.endTone, s.alertSounds,
            ) {
                repo.setEndTone(it)
                preview(it, emphasis = false, volume = 0.55)
            }
            Spacer(Modifier.height(12.dp))
            ToneDropdown(
                "Confirm sound", "“DOOOO” after start beeps and after end beeps each phase",
                s.confirmTone, s.alertSounds,
            ) {
                repo.setConfirmTone(it)
                preview(it, emphasis = true, volume = 1.0)
            }
            Spacer(Modifier.height(12.dp))
            ToneDropdown(
                "Finish sound", "Final cue after the last phase confirm (all rounds done)",
                s.finishTone, s.alertSounds,
            ) {
                repo.setFinishTone(it)
                preview(it, emphasis = true, volume = 1.0)
            }
            Spacer(Modifier.height(8.dp))
            SwitchRow(
                "Vibrate on alert",
                "Haptic pulse with start beeps, end beeps, confirm, and complete",
                s.vibrateOnAlert,
                repo::setVibrateOnAlert,
            )
            Spacer(Modifier.height(28.dp))
            SectionLabel("Timers")
            Spacer(Modifier.height(4.dp))
            SwitchRow(
                "Keep screen on",
                "While a workout is running or paused, don’t let the phone sleep",
                s.keepScreenOnDuringWorkout,
                repo::setKeepScreenOnDuringWorkout,
            )
            SwitchRow(
                "Skip last rest",
                "End the workout after the last work — omit a trailing rest",
                s.skipLastRest,
                repo::setSkipLastRest,
            )
            SwitchRow(
                "Delete without confirmation",
                "Remove a timer immediately — skip the Delete timer? dialog",
                s.deleteWithoutConfirmation,
                repo::setDeleteWithoutConfirmation,
            )
            Spacer(Modifier.height(28.dp))
            SectionLabel("About")
            Spacer(Modifier.height(8.dp))
            AboutCard(dark = s.appearance == AppAppearance.Dark, onGuide = onGuide)
            Spacer(Modifier.height(24.dp))
        }
    }
}

@Composable
private fun SectionLabel(text: String) {
    TimeItText(text, TimeItType.section, TimeIt.colors.fg)
}

@Composable
private fun SwitchRow(title: String, subtitle: String, value: Boolean, onChange: (Boolean) -> Unit) {
    TimeItListRow(
        title = title,
        subtitle = subtitle,
        trailing = { TimeItSwitch(value, onChange) },
        onClick = { onChange(!value) },
    )
}

@Composable
private fun ToneDropdown(
    title: String,
    subtitle: String,
    value: AlertTone,
    enabled: Boolean,
    onChange: (AlertTone) -> Unit,
) {
    TimeItDropdown(
        title = title,
        subtitle = subtitle,
        value = value,
        items = AlertTone.entries,
        itemLabel = { it.label },
        enabled = enabled,
        onChange = onChange,
    )
}

@Composable
private fun AboutCard(dark: Boolean, onGuide: () -> Unit) {
    val colors = TimeIt.colors
    val context = LocalContext.current
    val version = remember {
        runCatching { context.packageManager.getPackageInfo(context.packageName, 0).versionName }.getOrNull()
            ?.substringBefore('-')
    }
    val painter = painterResource(if (dark) R.drawable.timeit_wordmark_dark else R.drawable.timeit_wordmark_light)
    val ratio = painter.intrinsicSize.let { if (it.height > 0f) it.width / it.height else 4f }
    TimeItCard(
        modifier = Modifier.fillMaxWidth(),
        padding = PaddingValues(start = 16.dp, top = 16.dp, end = 16.dp, bottom = 12.dp),
    ) {
        Column(Modifier.fillMaxWidth()) {
            Image(
                painter = painter,
                contentDescription = "TimeIt",
                modifier = Modifier.height(36.dp).aspectRatio(ratio),
                contentScale = ContentScale.Fit,
                alignment = Alignment.CenterStart,
            )
            Spacer(Modifier.height(12.dp))
            TimeItText(
                if (version.isNullOrEmpty()) "Workout interval timer" else "Workout interval timer · v$version",
                TimeItType.subtitle,
                colors.mute,
            )
            Spacer(Modifier.height(4.dp))
            TimeItText(
                "Simple and advanced rounds — create and delete your own timers.",
                TimeItType.subtitle,
                colors.mute,
            )
            Spacer(Modifier.height(8.dp))
            TimeItButton(
                label = "User guide",
                onClick = onGuide,
                variant = TimeItButtonVariant.Text,
                compact = true,
                icon = TimeItIcon.Guide,
            )
        }
    }
}
