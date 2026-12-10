package com.nuclearfessel.timeit.ds

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsPressedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionInWindow
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Shape
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.semantics.semantics
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.nuclearfessel.timeit.R
import com.nuclearfessel.timeit.tokens.TimeItComponent
import com.nuclearfessel.timeit.tokens.TimeItPrimitive

// Compose build of the TimeIt design system. Names, sizes and colors follow the
// Flutter package (packages/timeit_ds) and the generated tokens, so both apps
// match. Controls are TimeIt's own, not Material defaults.

/** Radius of buttons, FAB, icon buttons and fields (semantic `radius/control`). */
val TimeItControlShape: Shape = RoundedCornerShape(TimeItPrimitive.radiusMd.dp)

/** Overlay used for press feedback. [onAccent] picks the on-accent overlay. */
@Composable
fun Modifier.timeItPressable(
    onClick: (() -> Unit)?,
    shape: Shape,
    onAccent: Boolean = false,
    label: String? = null,
): Modifier {
    val colors = TimeIt.colors
    val source = remember { MutableInteractionSource() }
    val pressed = source.collectIsPressedAsState().value
    val overlay = when {
        !pressed -> Color.Transparent
        onAccent -> colors.pressOnAccent
        else -> colors.pressOnSurface
    }
    var m = this.clip(shape).background(overlay)
    if (label != null) m = m.semantics { contentDescription = label }
    return if (onClick == null) m else m.clickable(
        interactionSource = source,
        indication = null,
        role = Role.Button,
        onClick = onClick,
    )
}

/** Press feedback with a caller-chosen overlay color (run-chrome controls). */
@Composable
fun Modifier.overlayPressable(
    onClick: (() -> Unit)?,
    pressColor: Color,
    shape: Shape = TimeItControlShape,
): Modifier {
    val source = remember { MutableInteractionSource() }
    val pressed = source.collectIsPressedAsState().value
    val m = this.clip(shape).background(if (pressed && onClick != null) pressColor else Color.Transparent)
    return if (onClick == null) m else m.clickable(
        interactionSource = source,
        indication = null,
        role = Role.Button,
        onClick = onClick,
    )
}

@Composable
fun TimeItCard(
    modifier: Modifier = Modifier,
    onClick: (() -> Unit)? = null,
    /** Long-press with the press point in window coordinates (opens the Home context menu). */
    onLongPress: ((androidx.compose.ui.geometry.Offset) -> Unit)? = null,
    padding: PaddingValues = PaddingValues(TimeItComponent.cardPadding.dp),
    content: @Composable () -> Unit,
) {
    val colors = TimeIt.colors
    val shape = RoundedCornerShape(TimeItComponent.cardRadius.dp)
    var origin by remember { mutableStateOf(androidx.compose.ui.geometry.Offset.Zero) }
    var pressed by remember { mutableStateOf(false) }
    val gestures = if (onLongPress != null) {
        Modifier
            .onGloballyPositioned { origin = it.positionInWindow() }
            .pointerInput(onClick, onLongPress) {
                detectTapGestures(
                    onPress = {
                        pressed = true
                        tryAwaitRelease()
                        pressed = false
                    },
                    onTap = { onClick?.invoke() },
                    onLongPress = { onLongPress(origin + it) },
                )
            }
    } else {
        Modifier.timeItPressable(onClick, shape)
    }
    Box(
        modifier
            .background(colors.surface, shape)
            .border(BorderStroke(TimeItComponent.cardBorderWidth.dp, colors.line), shape)
            .clip(shape)
            .then(gestures)
            .background(if (pressed) colors.pressOnSurface else Color.Transparent)
            .padding(padding),
    ) { content() }
}
/** The 40x40 container is the icon (and the touch target). Pass a null [onClick] for the disabled look. */
@Composable
fun TimeItIconButton(
    icon: TimeItIcon,
    onClick: (() -> Unit)?,
    contentDescription: String,
    modifier: Modifier = Modifier,
    color: Color = TimeIt.colors.fg,
    fill: Float = 0f,
    weight: Int = 300,
    iconSize: Dp = TimeItComponent.iconSize.dp,
) {
    Box(
        modifier
            .size(TimeItComponent.iconButtonSize.dp)
            .timeItPressable(onClick, TimeItControlShape, label = contentDescription),
        contentAlignment = Alignment.Center,
    ) {
        TimeItGlyph(
            icon,
            color = if (onClick == null) TimeIt.colors.mute else color,
            size = iconSize,
            fill = fill,
            weight = weight,
        )
    }
}
@Composable
fun TimeItAppBar(
    modifier: Modifier = Modifier,
    title: @Composable () -> Unit,
    leading: @Composable (() -> Unit)? = null,
    actions: @Composable () -> Unit = {},
) {
    Row(
        modifier
            .fillMaxWidth()
            .background(TimeIt.colors.bg)
            .height(TimeItComponent.appBarHeight.dp)
            .padding(horizontal = 16.dp),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        if (leading != null) {
            leading()
            Spacer(Modifier.width(16.dp))
        }
        Box(Modifier.weight(1f)) { title() }
        actions()
    }
}

/** Home app-bar title: brand mark + product name. */
@Composable
fun TimeItBrandTitle(name: String = "TimeIt") {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Image(
            painter = painterResource(R.drawable.timeit_mark_color),
            contentDescription = null,
            modifier = Modifier.size(TimeItComponent.appBarMark.dp),
        )
        Spacer(Modifier.width(10.dp))
        BasicText(name, style = TimeItType.header.copy(color = TimeIt.colors.fg))
    }
}

enum class TimeItButtonVariant { Filled, Outlined, Text }

@Composable
fun TimeItButton(
    label: String,
    onClick: (() -> Unit)?,
    modifier: Modifier = Modifier,
    variant: TimeItButtonVariant = TimeItButtonVariant.Filled,
    expanded: Boolean = false,
    compact: Boolean = false,
    icon: TimeItIcon? = null,
) {
    val colors = TimeIt.colors
    val filled = variant == TimeItButtonVariant.Filled
    val base = if (expanded) modifier.fillMaxWidth() else modifier
    val enabled = onClick != null
    val fg = when {
        filled -> colors.onAccent.copy(alpha = if (enabled) 1f else 0.7f)
        else -> if (enabled) colors.fg else colors.mute
    }
    val padH = if (compact) 12.dp else TimeItComponent.buttonPaddingX.dp
    val padV = if (compact) 8.dp else TimeItComponent.buttonPaddingY.dp
    val minH = if (compact) 40.dp else 48.dp
    val textStyle = if (variant == TimeItButtonVariant.Text) {
        TimeItType.button.copy(fontWeight = androidx.compose.ui.text.font.FontWeight.Medium)
    } else {
        TimeItType.button
    }
    Box(
        base
            .heightIn(min = minH)
            .background(
                if (filled) colors.accent.copy(alpha = if (enabled) 1f else 0.4f) else Color.Transparent,
                TimeItControlShape,
            )
            .then(
                if (variant != TimeItButtonVariant.Outlined) Modifier
                else Modifier.border(
                    BorderStroke(TimeItComponent.buttonBorderWidth.dp, colors.line),
                    TimeItControlShape,
                ),
            )
            .timeItPressable(onClick, TimeItControlShape, onAccent = filled)
            .padding(horizontal = padH, vertical = padV),
        contentAlignment = Alignment.Center,
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            if (icon != null) {
                TimeItGlyph(icon, color = fg, size = 20.dp)
                Spacer(Modifier.width(TimeItComponent.buttonGap.dp))
            }
            BasicText(label, style = textStyle.copy(color = fg))
        }
    }
}
/** Home "New timer" extended floating action button. */
@Composable
fun TimeItFabExtended(label: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    val colors = TimeIt.colors
    Row(
        modifier
            .height(56.dp)
            .background(colors.accent, TimeItControlShape)
            .timeItPressable(onClick, TimeItControlShape, onAccent = true)
            .padding(horizontal = TimeItComponent.fabPaddingX.dp),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(TimeItComponent.fabGap.dp),
    ) {
        TimeItGlyph(TimeItIcon.Add, color = colors.onAccent, weight = 300)
        BasicText(label, style = TimeItType.button.copy(color = colors.onAccent))
    }
}

/** Inline text with a color, for places that only need a styled string. */
@Composable
fun TimeItText(text: String, style: TextStyle, color: Color = TimeIt.colors.fg, modifier: Modifier = Modifier) {
    BasicText(text, modifier, style = style.copy(color = color))
}
