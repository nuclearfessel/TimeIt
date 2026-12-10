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
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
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
    padding: PaddingValues = PaddingValues(TimeItComponent.cardPadding.dp),
    content: @Composable () -> Unit,
) {
    val colors = TimeIt.colors
    val shape = RoundedCornerShape(TimeItComponent.cardRadius.dp)
    Box(
        modifier
            .background(colors.surface, shape)
            .border(BorderStroke(TimeItComponent.cardBorderWidth.dp, colors.line), shape)
            .timeItPressable(onClick, shape)
            .padding(padding),
    ) { content() }
}

/** The 40x40 container is the icon (and the touch target). */
@Composable
fun TimeItIconButton(
    icon: TimeItIcon,
    onClick: () -> Unit,
    contentDescription: String,
    modifier: Modifier = Modifier,
    color: Color = TimeIt.colors.fg,
    fill: Float = 0f,
    weight: Int = 300,
) {
    Box(
        modifier
            .size(TimeItComponent.iconButtonSize.dp)
            .timeItPressable(onClick, TimeItControlShape, label = contentDescription),
        contentAlignment = Alignment.Center,
    ) {
        TimeItGlyph(icon, color = color, size = TimeItComponent.iconSize.dp, fill = fill, weight = weight)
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

enum class TimeItButtonVariant { Filled, Outlined }

@Composable
fun TimeItButton(
    label: String,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    variant: TimeItButtonVariant = TimeItButtonVariant.Filled,
    expanded: Boolean = false,
) {
    val colors = TimeIt.colors
    val filled = variant == TimeItButtonVariant.Filled
    val base = if (expanded) modifier.fillMaxWidth() else modifier
    Box(
        base
            .background(if (filled) colors.accent else Color.Transparent, TimeItControlShape)
            .then(
                if (filled) Modifier
                else Modifier.border(
                    BorderStroke(TimeItComponent.buttonBorderWidth.dp, colors.line),
                    TimeItControlShape,
                ),
            )
            .timeItPressable(onClick, TimeItControlShape, onAccent = filled)
            .padding(horizontal = TimeItComponent.buttonPaddingX.dp, vertical = TimeItComponent.buttonPaddingY.dp),
        contentAlignment = Alignment.Center,
    ) {
        BasicText(
            label,
            style = TimeItType.button.copy(color = if (filled) colors.onAccent else colors.fg),
        )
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
