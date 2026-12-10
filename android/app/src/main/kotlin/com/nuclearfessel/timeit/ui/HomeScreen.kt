package com.nuclearfessel.timeit.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.nuclearfessel.timeit.R
import com.nuclearfessel.timeit.core.SettingsRepository
import com.nuclearfessel.timeit.core.TimerKind
import com.nuclearfessel.timeit.core.TimerRepository
import com.nuclearfessel.timeit.core.WorkoutTimer
import com.nuclearfessel.timeit.core.formatSeconds
import com.nuclearfessel.timeit.ds.TimeIt
import com.nuclearfessel.timeit.ds.TimeItAppBar
import com.nuclearfessel.timeit.ds.TimeItBrandTitle
import com.nuclearfessel.timeit.ds.TimeItButton
import com.nuclearfessel.timeit.ds.TimeItButtonVariant
import com.nuclearfessel.timeit.ds.TimeItCard
import com.nuclearfessel.timeit.ds.TimeItFabExtended
import com.nuclearfessel.timeit.ds.TimeItGlyph
import com.nuclearfessel.timeit.ds.TimeItIcon
import com.nuclearfessel.timeit.ds.TimeItIconButton
import com.nuclearfessel.timeit.ds.TimeItText
import com.nuclearfessel.timeit.ds.TimeItType
import com.nuclearfessel.timeit.tokens.TimeItComponent

@Composable
fun HomeScreen(timers: TimerRepository, settings: SettingsRepository, onRun: (WorkoutTimer) -> Unit) {
    val list by timers.timers.collectAsState()
    val prefs by settings.state.collectAsState()
    val colors = TimeIt.colors

    Box(Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.statusBars)) {
            TimeItAppBar(
                title = { TimeItBrandTitle() },
                actions = {
                    TimeItIconButton(
                        icon = TimeItIcon.Settings,
                        onClick = { /* Settings screen: not built yet */ },
                        contentDescription = "Settings",
                        fill = 1f,
                    )
                },
            )
            if (list.isEmpty()) {
                EmptyState()
            } else {
                LazyColumn(
                    contentPadding = PaddingValues(start = 16.dp, top = 8.dp, end = 16.dp, bottom = 100.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    items(list, key = { it.id }) { timer ->
                        TimerCard(timer, skipLastRest = prefs.skipLastRest, onClick = { onRun(timer) })
                    }
                }
            }
        }
        if (list.isNotEmpty()) {
            // Flutter: Scaffold FAB margin 16 + Padding(right 16, bottom 12).
            TimeItFabExtended(
                label = "New timer",
                onClick = { /* New timer sheet: not built yet */ },
                modifier = Modifier
                    .align(Alignment.BottomEnd)
                    .windowInsetsPadding(WindowInsets.navigationBars)
                    .padding(end = 32.dp, bottom = 28.dp),
            )
        }
    }
}

@Composable
private fun TimerCard(timer: WorkoutTimer, skipLastRest: Boolean, onClick: () -> Unit) {
    val colors = TimeIt.colors
    val kindLabel = if (timer.kind == TimerKind.Simple) "Simple" else "Advanced"
    val total = formatSeconds(timer.totalSeconds(skipLastRest))
    val summary = if (timer.kind == TimerKind.Simple) {
        "${timer.simpleSteps.size} phases · ${timer.rounds} rounds · $total"
    } else {
        "${timer.advancedRoundCount} rounds · ${timer.advancedRounds.sumOf { it.repeats }} runs · $total"
    }
    TimeItCard(
        modifier = Modifier.fillMaxWidth(),
        onClick = onClick,
        padding = PaddingValues(start = 8.dp, top = 14.dp, end = 8.dp, bottom = 14.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            // Drag handle: 40x40 container, same glyph as the editor's.
            Box(Modifier.size(TimeItComponent.iconButtonSize.dp), contentAlignment = Alignment.Center) {
                TimeItGlyph(TimeItIcon.DragHandle, color = colors.mute)
            }
            Spacer(Modifier.size(8.dp))
            Column(Modifier.weight(1f)) {
                TimeItText(timer.name, TimeItType.title, colors.fg)
                Spacer(Modifier.height(4.dp))
                TimeItText("$kindLabel · $summary", TimeItType.subtitle, colors.mute)
            }
            TimeItIconButton(
                icon = TimeItIcon.MoreVert,
                onClick = { /* Menu: not built yet */ },
                contentDescription = "More",
                weight = 700,
            )
        }
    }
}

@Composable
private fun EmptyState() {
    val colors = TimeIt.colors
    Box(Modifier.fillMaxSize().padding(horizontal = 28.dp, vertical = 28.dp), contentAlignment = Alignment.Center) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Image(
                painter = painterResource(R.drawable.timeit_mark_color),
                contentDescription = null,
                modifier = Modifier.size(112.dp),
            )
            Spacer(Modifier.height(18.dp))
            TimeItText(
                "Your next routine starts here.",
                TimeItType.emptyHeadline.copy(textAlign = TextAlign.Center),
                colors.fg,
            )
            Spacer(Modifier.height(10.dp))
            TimeItText(
                "Create a timer. Simple work/rest rounds, or advanced rounds each with their own phase stack.",
                TimeItType.emptyBody.copy(textAlign = TextAlign.Center),
                colors.mute,
            )
            Spacer(Modifier.height(28.dp))
            TimeItButton("Create timer", onClick = {}, expanded = true)
            Spacer(Modifier.height(12.dp))
            TimeItButton("Create advanced timer", onClick = {}, variant = TimeItButtonVariant.Outlined, expanded = true)
        }
    }
}
