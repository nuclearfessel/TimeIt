package com.nuclearfessel.timeit.ds

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.slideInVertically
import androidx.compose.animation.slideOutVertically
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.snapping.rememberSnapFlingBehavior
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nuclearfessel.timeit.core.PhaseType
import com.nuclearfessel.timeit.tokens.TimeItComponent
import com.nuclearfessel.timeit.tokens.TimeItDomain
import com.nuclearfessel.timeit.tokens.TimeItPrimitive
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.roundToInt
import kotlin.math.sin

@Composable
fun phaseColor(type: PhaseType): Color = when (type) {
    PhaseType.Standby -> TimeIt.colors.phaseStandby
    PhaseType.Work -> TimeIt.colors.phaseWork
    PhaseType.Rest -> TimeIt.colors.phaseRest
}

/** Add-phase chip in its inactive look: surface with a phase-colored border. */
@Composable
fun TimeItPhaseChip(type: PhaseType, onClick: () -> Unit) {
    val colors = TimeIt.colors
    val shape = RoundedCornerShape(TimeItComponent.chipRadius.dp)
    Box(
        Modifier
            .background(colors.surface, shape)
            .border(BorderStroke(TimeItComponent.chipBorderWidth.dp, phaseColor(type)), shape)
            .timeItPressable(onClick, shape)
            .padding(horizontal = TimeItComponent.chipPaddingX.dp, vertical = TimeItComponent.chipPaddingY.dp),
    ) {
        BasicText(
            type.label,
            maxLines = 1,
            softWrap = false,
            style = TimeItType.body.copy(
                fontWeight = FontWeight.SemiBold,
                fontSize = 14.sp,
                lineHeight = (14 * 1.2f).sp,
                color = colors.fg,
            ),
        )
    }
}

/** One phase in a stack: drag handle, dot + name (tap to change), duration (tap to edit), delete. */
@Composable
fun TimeItPhaseRow(
    type: PhaseType,
    durationLabel: String,
    handle: Modifier,
    showDividerBelow: Boolean,
    onPhaseTap: () -> Unit,
    onDurationTap: () -> Unit,
    onDelete: () -> Unit,
) {
    val colors = TimeIt.colors
    val p = colors.palette
    Column(Modifier.fillMaxWidth().background(colors.surface)) {
        Row(
            Modifier.fillMaxWidth().padding(horizontal = 4.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Box(
                handle.padding(horizontal = 6.dp, vertical = 10.dp),
            ) { TimeItGlyph(TimeItIcon.DragHandle, color = colors.mute) }
            Row(
                Modifier
                    .weight(1f)
                    .timeItPressable(onPhaseTap, RoundedCornerShape(0.dp))
                    .padding(vertical = 10.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Box(Modifier.size(10.dp).background(phaseColor(type), CircleShape))
                Spacer(Modifier.width(10.dp))
                BasicText(type.label, style = TimeItType.body.copy(lineHeight = (15 * 1.1f).sp, color = Color(p.phaseRowColorLabel)))
            }
            Box(
                Modifier
                    // Flutter's TextButton keeps its 48dp tap target in layout (40 is only the visual).
                    .heightIn(min = 48.dp)
                    .timeItPressable(onDurationTap, TimeItControlShape)
                    .padding(start = 12.dp, end = 8.dp),
                contentAlignment = Alignment.Center,
            ) {
                BasicText(durationLabel, style = TimeItType.meta.copy(color = Color(p.phaseRowColorMeta)))
            }
            TimeItIconButton(TimeItIcon.Close, onClick = onDelete, contentDescription = "Remove phase")
        }
        if (showDividerBelow) Box(Modifier.fillMaxWidth().height(1.dp).background(colors.line))
    }
}

/** `-  N  +` control. [inline] is the compact variant used on round cards. */
@Composable
fun TimeItStepper(
    label: String,
    value: Int,
    onNudge: (Int) -> Unit,
    onPick: () -> Unit,
    inline: Boolean = false,
    min: Int = 1,
    max: Int = 99,
) {
    val colors = TimeIt.colors
    val fieldFill = lerp(colors.bg, colors.surface, 0.22f)
    val iconSize = if (inline) 20.dp else 22.dp
    val measurer = rememberTextMeasurer()
    val density = LocalDensity.current
    val twoDigit = remember(measurer) { with(density) { measurer.measure("00", TimeItType.meta).size.width.toDp() } }
    val shape = TimeItControlShape
    val row: @Composable () -> Unit = {
        Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
            if (!inline) Spacer(Modifier.width(8.dp))
            BasicText(
                label,
                Modifier.weight(1f),
                style = if (inline) {
                    TimeItType.body.copy(fontSize = 14.sp, color = colors.fg)
                } else {
                    TimeItType.body.copy(color = colors.fg)
                },
            )
            Row(
                Modifier
                    .background(fieldFill, shape)
                    .border(BorderStroke(1.dp, colors.line), shape),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                TimeItIconButton(
                    TimeItIcon.Remove,
                    onClick = if (value > min) ({ onNudge(value - 1) }) else null,
                    contentDescription = "Decrease",
                    iconSize = iconSize,
                )
                Box(
                    Modifier
                        .overlayPressable(onPick, colors.accent.copy(alpha = 0.20f), shape)
                        .then(if (inline) Modifier else Modifier.padding(horizontal = 10.dp, vertical = 8.dp))
                        .width(twoDigit),
                    contentAlignment = Alignment.Center,
                ) {
                    BasicText("$value", style = TimeItType.meta.copy(color = colors.fg, textAlign = TextAlign.Center))
                }
                TimeItIconButton(
                    TimeItIcon.Add,
                    onClick = if (value < max) ({ onNudge(value + 1) }) else null,
                    contentDescription = "Increase",
                    iconSize = iconSize,
                )
            }
        }
    }
    if (inline) {
        row()
    } else {
        TimeItCard(Modifier.fillMaxWidth(), padding = androidx.compose.foundation.layout.PaddingValues(8.dp)) { row() }
    }
}

/**
 * Wheel picker (Flutter ListWheelScrollView look: item extent 40, 160 high,
 * cylinder diameter 1.4x the height). The selected number is 28 sp, the rest 20.
 * [selected] is the controlled value; scrolling reports through [onSelected].
 */
@Composable
fun TimeItWheel(count: Int, selected: Int, onSelected: (Int) -> Unit, modifier: Modifier = Modifier, labelOffset: Int = 0) {
    val colors = TimeIt.colors
    val state = rememberLazyListState(initialFirstVisibleItemIndex = selected.coerceIn(0, count - 1))
    val density = LocalDensity.current
    val itemPx = with(density) { TimeItComponent.sheetWheelItem.dp.toPx() }
    val heightPx = with(density) { TimeItComponent.sheetWheelHeight.dp.toPx() }
    val radiusPx = heightPx * 1.4f / 2f
    val centered by remember {
        derivedStateOf {
            (state.firstVisibleItemIndex + if (state.firstVisibleItemScrollOffset > itemPx / 2f) 1 else 0).coerceIn(0, count - 1)
        }
    }
    val scope = rememberCoroutineScope()
    val currentOnSelected by androidx.compose.runtime.rememberUpdatedState(onSelected)
    LaunchedEffect(Unit) { snapshotFlow { centered }.collect { currentOnSelected(it) } }
    // Jump when the controlled value changes from outside (typed number).
    LaunchedEffect(selected) {
        if (selected != centered && !state.isScrollInProgress) state.scrollToItem(selected.coerceIn(0, count - 1))
    }
    val padding = ((TimeItComponent.sheetWheelHeight - TimeItComponent.sheetWheelItem) / 2f).dp
    LazyColumn(
        state = state,
        modifier = modifier.height(TimeItComponent.sheetWheelHeight.dp),
        contentPadding = androidx.compose.foundation.layout.PaddingValues(vertical = padding),
        flingBehavior = rememberSnapFlingBehavior(state),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        itemsIndexed(List(count) { it }) { _, n ->
            val isSelected = n == selected
            Box(
                Modifier
                    .height(TimeItComponent.sheetWheelItem.dp)
                    .fillMaxWidth()
                    .graphicsLayer {
                        // Project the item onto a cylinder around the viewport center.
                        val info = state.layoutInfo.visibleItemsInfo.firstOrNull { it.index == n }
                        if (info != null) {
                            val center = (info.offset + info.size / 2f) - (state.layoutInfo.viewportEndOffset - state.layoutInfo.viewportStartOffset) / 2f
                            val theta = (center / radiusPx).coerceIn(-1.4f, 1.4f)
                            translationY = radiusPx * sin(theta) - center
                            scaleY = cos(theta)
                            alpha = (1f - abs(theta) * 0.35f).coerceIn(0f, 1f)
                        }
                    },
                contentAlignment = Alignment.Center,
            ) {
                BasicText(
                    "${n + labelOffset}",
                    style = TimeItType.header.copy(
                        fontSize = if (isSelected) {
                            TimeItDomain.wheelFontSelected.sp
                        } else {
                            TimeItDomain.wheelFontUnselected.sp
                        },
                        color = if (isSelected) colors.fg else colors.mute,
                    ),
                )
            }
        }
    }
}

/** Fixed-to-bottom snackbar (Material fixed behavior: full width, 4 s). */
@Composable
fun TimeItSnackbar(message: String?, modifier: Modifier = Modifier) {
    val p = TimeIt.colors.palette
    AnimatedVisibility(
        visible = message != null,
        modifier = modifier,
        enter = slideInVertically { it },
        exit = slideOutVertically { it },
    ) {
        var last by remember { androidx.compose.runtime.mutableStateOf(message) }
        if (message != null) last = message
        Box(
            Modifier
                .fillMaxWidth()
                .heightIn(min = 48.dp)
                .background(Color(p.snackbarColorBackground))
                .windowInsetsPadding(androidx.compose.foundation.layout.WindowInsets.navigationBars)
                .padding(horizontal = TimeItComponent.snackbarPaddingX.dp, vertical = TimeItComponent.snackbarPaddingY.dp),
            contentAlignment = Alignment.CenterStart,
        ) {
            BasicText(last ?: "", style = TimeItType.body.copy(color = Color(p.snackbarColorLabel)))
        }
    }
}
