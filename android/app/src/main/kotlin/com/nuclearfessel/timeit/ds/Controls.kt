package com.nuclearfessel.timeit.ds

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.gestures.awaitEachGesture
import androidx.compose.foundation.gestures.awaitFirstDown
import androidx.compose.foundation.gestures.detectHorizontalDragGestures
import androidx.compose.ui.input.pointer.PointerEventPass
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.selection.toggleable
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.unit.sp
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.rotate
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.semantics.stateDescription
import androidx.compose.ui.text.drawText
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.dp
import com.nuclearfessel.timeit.tokens.TimeItComponent
import kotlin.math.roundToInt

// --- Switch -----------------------------------------------------------------

/** 52x32 pill switch: thumb is always on-chrome; track is accent when on, line when off. */
@Composable
fun TimeItSwitch(value: Boolean, onChange: ((Boolean) -> Unit)?) {
    val colors = TimeIt.colors
    val t by animateFloatAsState(if (value) 1f else 0f, tween(200), label = "switch")
    val source = remember { MutableInteractionSource() }
    val pressed by source.collectIsPressedAsState()
    val thumb = if (pressed) 28f else 16f + 8f * t
    val trackW = TimeItComponent.switchWidth
    val trackH = TimeItComponent.switchHeight
    // Owner decision (2026-12-10): the track is the Figma 52x32, not Flutter's accidental ~45x28.
    Box(
        Modifier
            .size(trackW.dp, trackH.dp)
            .then(
                if (onChange == null) Modifier else Modifier.toggleable(
                    value = value,
                    interactionSource = source,
                    indication = null,
                    role = Role.Switch,
                    onValueChange = onChange,
                ),
            ),
        contentAlignment = Alignment.Center,
    ) {
    Box(
        Modifier
            .size(trackW.dp, trackH.dp)
            .clip(CircleShape)
            .background(lerp(colors.line, colors.accent, t)),
    ) {
        // Thumb centre travels from 16 (off) to trackW - 16 (on); 28 dp while pressed.
        val centerX = 16f + (trackW - 32f) * t
        Box(
            Modifier
                .offset { IntOffset(((centerX - thumb / 2f) * density).roundToInt(), (((trackH - thumb) / 2f) * density).roundToInt()) }
                .size(thumb.dp)
                .background(colors.onChrome, CircleShape),
        )
    }
    }
}

// --- List row ---------------------------------------------------------------

/** Title + optional subtitle + trailing slot. Matches the ListTile geometry the Flutter app uses. */
@Composable
fun TimeItListRow(
    title: String,
    subtitle: String? = null,
    trailing: (@Composable () -> Unit)? = null,
    onClick: (() -> Unit)? = null,
) {
    val colors = TimeIt.colors
    val shape = RoundedCornerShape(0.dp)
    Row(
        Modifier
            .fillMaxWidth()
            .heightIn(min = if (subtitle != null) 72.dp else TimeItComponent.listRowMinHeight.dp)
            .timeItPressable(onClick, shape)
            .padding(vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Column(Modifier.weight(1f)) {
            // ListTile titles inherit Material bodyLarge: letter spacing 0.5 (subtitle: bodyMedium, 0.25).
            BasicText(title, style = TimeItType.body.copy(color = Color(colors.palette.listRowColorTitle), letterSpacing = 0.5.sp))
            if (subtitle != null) {
                BasicText(subtitle, style = TimeItType.subtitle.copy(color = Color(colors.palette.listRowColorSubtitle)))
            }
        }
        if (trailing != null) {
            Spacer(Modifier.width(16.dp))
            trailing()
        }
    }
}

// --- Segmented --------------------------------------------------------------

data class TimeItSegment<T>(val value: T, val label: String, val icon: TimeItIcon? = null)

/** Two-or-more segment control with a pill that slides to the selection (340 ms, cubic 0.22/1/0.36/1). */
@Composable
fun <T> TimeItSegmented(
    segments: List<TimeItSegment<T>>,
    selected: T,
    onSelect: (T) -> Unit,
    modifier: Modifier = Modifier,
) {
    val colors = TimeIt.colors
    val index = segments.indexOfFirst { it.value == selected }.coerceAtLeast(0)
    val pill by animateFloatAsState(
        index.toFloat(),
        tween(340, easing = CubicBezierEasing(0.22f, 1f, 0.36f, 1f)),
        label = "segmented",
    )
    val shape = RoundedCornerShape(com.nuclearfessel.timeit.tokens.TimeItPrimitive.radiusMd.dp)
    BoxWithConstraints(
        modifier
            .fillMaxWidth()
            .height(40.dp)
            .clip(shape)
            .background(colors.surface)
            .border(BorderStroke(TimeItComponent.buttonBorderWidth.dp, colors.line), shape),
    ) {
        val segW = maxWidth / segments.size
        Box(
            Modifier
                .offset(x = segW * pill)
                .width(segW)
                .height(40.dp)
                .background(colors.accent),
        )
        Row(Modifier.fillMaxWidth()) {
            segments.forEachIndexed { i, segment ->
                val highlight = (1f - kotlin.math.abs(pill - i)).coerceIn(0f, 1f)
                val fg = lerp(colors.fg, colors.onAccent, highlight)
                Box(
                    Modifier
                        .weight(1f)
                        .height(40.dp)
                        .semantics {
                            contentDescription = segment.label
                            stateDescription = if (i == index) "Selected" else "Not selected"
                        }
                        .pointerInput(i) { detectTapGestures { if (i != index) onSelect(segment.value) } },
                    contentAlignment = Alignment.Center,
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        if (segment.icon != null) {
                            TimeItGlyph(segment.icon, color = fg, size = 18.dp)
                            Spacer(Modifier.width(8.dp))
                        }
                        BasicText(segment.label, style = TimeItType.subtitle.copy(color = fg))
                    }
                }
            }
        }
    }
}

// --- Slider -----------------------------------------------------------------

/** Title + value readout on top, stepped slider below. Integer steps, like the Flutter one. */
@Composable
fun TimeItSlider(
    title: String,
    subtitle: String?,
    value: Int,
    min: Int,
    max: Int,
    enabled: Boolean,
    onChange: (Int) -> Unit,
) {
    val colors = TimeIt.colors
    val p = colors.palette
    val titleColor = if (enabled) Color(p.listRowColorTitle) else Color(p.listRowColorSubtitle)
    val active = Color(p.sliderColorActive)
    val inactive = Color(p.sliderColorInactive)
    val thumbColor = Color(p.sliderColorThumb)
    Column(Modifier.fillMaxWidth().alpha(if (enabled) 1f else 0.45f)) {
        Row(verticalAlignment = Alignment.Top) {
            Column(Modifier.weight(1f).padding(end = 8.dp)) {
                BasicText(title, style = TimeItType.body.copy(color = titleColor))
                if (subtitle != null) {
                    Spacer(Modifier.height(2.dp))
                    BasicText(
                        subtitle,
                        style = TimeItType.subtitle.copy(
                            color = Color(p.listRowColorSubtitle),
                            lineBreak = androidx.compose.ui.text.style.LineBreak.Paragraph, // balanced, no orphan
                        ),
                    )
                }
            }
            // Fixed width so the value changing from 1 to 5 never re-wraps the subtitle.
            Box(Modifier.width(32.dp), contentAlignment = Alignment.TopEnd) {
                BasicText("$value", style = TimeItType.value.copy(color = titleColor))
            }
        }
        val steps = (max - min).coerceAtLeast(1)
        var widthPx by remember { mutableStateOf(0f) }
        // Value bubble above the thumb while the finger is down (Flutter's slider label).
        var pressed by remember { mutableStateOf(false) }
        val measurer = androidx.compose.ui.text.rememberTextMeasurer()
        val insetPx = with(androidx.compose.ui.platform.LocalDensity.current) { 24.dp.toPx() }
        fun setFromX(x: Float) {
            val track = (widthPx - 2 * insetPx).coerceAtLeast(1f)
            val f = ((x - insetPx) / track).coerceIn(0f, 1f)
            onChange(min + (f * steps).roundToInt())
        }
        Canvas(
            Modifier
                .fillMaxWidth()
                .height(48.dp)
                .onSizeChanged { widthPx = it.width.toFloat() }
                .semantics { stateDescription = "$value" }
                .then(
                    if (!enabled) Modifier else Modifier
                        // Observe-only (Initial pass, never consumes): the bubble stays up for
                        // the whole touch, including while the finger drags across steps.
                        .pointerInput(Unit) {
                            awaitEachGesture {
                                awaitFirstDown(requireUnconsumed = false, pass = PointerEventPass.Initial)
                                pressed = true
                                do {
                                    val event = awaitPointerEvent(PointerEventPass.Initial)
                                } while (event.changes.any { it.pressed })
                                pressed = false
                            }
                        }
                        .pointerInput(min, max) { detectTapGestures { setFromX(it.x) } }
                        .pointerInput(min, max) {
                            detectHorizontalDragGestures(
                                onDragStart = { setFromX(it.x) },
                                onHorizontalDrag = { change, _ -> setFromX(change.position.x) },
                            )
                        },
                ),
        ) {
            val trackH = TimeItComponent.sliderTrackHeight.dp.toPx()
            val left = insetPx
            val right = size.width - insetPx
            val cy = size.height / 2f
            val fraction = (value - min).toFloat() / steps
            val thumbX = left + (right - left) * fraction
            val r = trackH / 2f
            // inactive track, then active part
            drawRoundRect(inactive, Offset(left, cy - r), androidx.compose.ui.geometry.Size(right - left, trackH), androidx.compose.ui.geometry.CornerRadius(r, r))
            drawRoundRect(active, Offset(left, cy - r), androidx.compose.ui.geometry.Size(thumbX - left, trackH), androidx.compose.ui.geometry.CornerRadius(r, r))
            for (i in 0..steps) {
                val x = left + (right - left) * i / steps
                val on = x <= thumbX
                drawCircle(
                    if (on) colors.onAccent.copy(alpha = 0.38f) else colors.fg.copy(alpha = 0.38f),
                    radius = 1.dp.toPx(),
                    center = Offset(x, cy),
                )
            }
            drawCircle(thumbColor, radius = 10.dp.toPx(), center = Offset(thumbX, cy))
            if (pressed) {
                // Teardrop bubble above the thumb: accent fill, on-accent number.
                val br = 16.dp.toPx()
                val bc = Offset(thumbX, cy - 10.dp.toPx() - 6.dp.toPx() - br)
                drawCircle(active, radius = br, center = bc)
                val tail = androidx.compose.ui.graphics.Path().apply {
                    moveTo(thumbX - br * 0.62f, bc.y + br * 0.78f)
                    lineTo(thumbX + br * 0.62f, bc.y + br * 0.78f)
                    lineTo(thumbX, cy - 12.dp.toPx())
                    close()
                }
                drawPath(tail, active)
                val layout = measurer.measure("$value", TimeItType.subtitle.copy(color = colors.onAccent))
                drawText(
                    layout,
                    topLeft = Offset(bc.x - layout.size.width / 2f, bc.y - layout.size.height / 2f),
                )
            }
        }
    }
}

// --- Dropdown ---------------------------------------------------------------

/** Labelled outlined field that opens a menu of [items]. */
@Composable
fun <T> TimeItDropdown(
    title: String,
    subtitle: String?,
    value: T,
    items: List<T>,
    itemLabel: (T) -> String,
    enabled: Boolean,
    onChange: (T) -> Unit,
) {
    val colors = TimeIt.colors
    val p = colors.palette
    val titleColor = if (enabled) Color(p.dropdownColorLabel) else Color(p.listRowColorSubtitle)
    var open by remember { mutableStateOf(false) }
    Column(Modifier.fillMaxWidth().alpha(if (enabled) 1f else 0.45f)) {
        BasicText(title, style = TimeItType.body.copy(color = titleColor))
        if (subtitle != null) {
            Spacer(Modifier.height(2.dp))
            BasicText(subtitle, style = TimeItType.subtitle.copy(color = Color(p.listRowColorSubtitle)))
        }
        Spacer(Modifier.height(8.dp))
        val shape = RoundedCornerShape(com.nuclearfessel.timeit.tokens.TimeItPrimitive.radiusMd.dp)
        TimeItMenuAnchor(
            open = open,
            onDismiss = { open = false },
            matchAnchorWidth = true,
            menuBelowAnchor = true,
            anchor = {
                Row(
                    Modifier
                        .fillMaxWidth()
                        .height(56.dp)
                        .clip(shape)
                        .border(BorderStroke(1.dp, if (open) colors.accent else colors.line), shape)
                        .timeItPressable(if (enabled) ({ open = !open }) else null, shape)
                        .padding(start = 16.dp, end = 8.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    BasicText(itemLabel(value), Modifier.weight(1f), style = TimeItType.body.copy(color = titleColor))
                    Box(Modifier.size(40.dp), contentAlignment = Alignment.Center) {
                        Box(Modifier.rotate(if (open) 180f else 0f)) {
                            TimeItGlyph(TimeItIcon.ExpandMore, color = titleColor)
                        }
                    }
                }
            },
        ) {
            items.forEach { item ->
                TimeItMenuItem(itemLabel(item), onClick = {
                    open = false
                    onChange(item)
                })
            }
        }
    }
}
