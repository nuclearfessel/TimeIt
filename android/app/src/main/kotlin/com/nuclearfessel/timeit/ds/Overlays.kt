package com.nuclearfessel.timeit.ds

import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.core.MutableTransitionState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.slideInVertically
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsFocusedAsState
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
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.systemBars
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Rect
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.ClipOp
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.clipRect
import androidx.compose.ui.layout.layout
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.unit.Constraints
import androidx.compose.ui.unit.IntOffset
import androidx.compose.ui.unit.IntRect
import androidx.compose.ui.unit.IntSize
import androidx.compose.ui.unit.LayoutDirection
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.window.Dialog
import androidx.compose.ui.window.DialogProperties
import androidx.compose.ui.window.Popup
import androidx.compose.ui.window.PopupPositionProvider
import androidx.compose.ui.window.PopupProperties
import com.nuclearfessel.timeit.tokens.TimeItComponent
import com.nuclearfessel.timeit.tokens.TimeItDomain
import com.nuclearfessel.timeit.tokens.TimeItPrimitive
import kotlin.math.ceil
import kotlin.math.max
import kotlin.math.min

// --- Menu -------------------------------------------------------------------

private class MenuPositionProvider(
    private val below: Boolean,
    private val absolute: IntRect?,
    private val marginPx: Int,
) : PopupPositionProvider {
    override fun calculatePosition(
        anchorBounds: IntRect,
        windowSize: IntSize,
        layoutDirection: LayoutDirection,
        popupContentSize: IntSize,
    ): IntOffset {
        val a = absolute ?: anchorBounds
        var x = a.left
        if (x + popupContentSize.width > windowSize.width - marginPx) x = windowSize.width - marginPx - popupContentSize.width
        x = max(marginPx, x)
        var y = if (below) a.bottom else a.top
        if (y + popupContentSize.height > windowSize.height - marginPx) {
            y = max(marginPx, windowSize.height - marginPx - popupContentSize.height)
        }
        return IntOffset(x, y)
    }
}

/**
 * Elevated menu surface. Width is the content's width rounded up to a 56 dp
 * step (112 dp minimum, 280 dp maximum), as Flutter's popup menu does.
 */
@Composable
private fun MenuSurface(modifier: Modifier = Modifier, content: @Composable () -> Unit) {
    val colors = TimeIt.colors
    val shape = RoundedCornerShape(TimeItPrimitive.radiusMd.dp)
    Column(
        modifier
            .shadow(8.dp, shape)
            .background(colors.surfaceElevated, shape)
            .border(BorderStroke(1.dp, colors.line), shape)
            .clip(shape)
            .padding(vertical = TimeItDomain.menuPaddingY.dp),
    ) { content() }
}

private fun Modifier.steppedMenuWidth(): Modifier = this.layout { measurable, constraints ->
    val step = 56.dp.roundToPx()
    val intrinsic = measurable.maxIntrinsicWidth(Constraints.Infinity)
    val stepped = (ceil(intrinsic / step.toFloat()) * step).toInt()
    val w = stepped.coerceIn(112.dp.roundToPx(), 280.dp.roundToPx()).coerceAtMost(constraints.maxWidth)
    val p = measurable.measure(Constraints.fixedWidth(w).copy(minHeight = 0, maxHeight = constraints.maxHeight))
    layout(p.width, p.height) { p.place(0, 0) }
}

@Composable
fun TimeItMenuItem(label: String, onClick: () -> Unit, color: Color = TimeIt.colors.fg) {
    Box(
        Modifier
            .fillMaxWidth()
            .heightIn(min = TimeItDomain.menuItemMinHeight.dp)
            .timeItPressable(onClick, RoundedCornerShape(0.dp))
            .padding(horizontal = TimeItDomain.menuItemPaddingX.dp),
        contentAlignment = Alignment.CenterStart,
    ) {
        BasicText(label, style = TimeItType.body.copy(color = color))
    }
}

/** A menu at an absolute window rect (a long-press point or the More button's bounds). */
@Composable
fun TimeItMenuAt(anchor: IntRect, onDismiss: () -> Unit, content: @Composable () -> Unit) {
    val margin = with(LocalDensity.current) { 8.dp.roundToPx() }
    Popup(
        popupPositionProvider = MenuPositionProvider(below = false, absolute = anchor, marginPx = margin),
        onDismissRequest = onDismiss,
        properties = PopupProperties(focusable = true),
    ) {
        MenuSurface(Modifier.steppedMenuWidth()) { content() }
    }
}

/** An anchor composable with a menu attached under it (used by the dropdown). */
@Composable
fun TimeItMenuAnchor(
    open: Boolean,
    onDismiss: () -> Unit,
    matchAnchorWidth: Boolean,
    menuBelowAnchor: Boolean,
    anchor: @Composable () -> Unit,
    content: @Composable () -> Unit,
) {
    var anchorWidth by remember { mutableStateOf(0) }
    val margin = with(LocalDensity.current) { 8.dp.roundToPx() }
    Box(Modifier.onSizeChanged { anchorWidth = it.width }) {
        anchor()
        if (open) {
            Popup(
                popupPositionProvider = MenuPositionProvider(menuBelowAnchor, null, margin),
                onDismissRequest = onDismiss,
                properties = PopupProperties(focusable = true),
            ) {
                val width = with(LocalDensity.current) { anchorWidth.toDp() }
                MenuSurface(if (matchAnchorWidth) Modifier.width(width) else Modifier.steppedMenuWidth()) { content() }
            }
        }
    }
}

// --- Bottom sheet / dialog --------------------------------------------------

enum class SheetStyle { TimeIt, MaterialDefault }

/**
 * Modal bottom sheet. [SheetStyle.TimeIt] is the DS sheet (title, 36x4 handle,
 * 16 dp top radius). [SheetStyle.MaterialDefault] reproduces the plain Flutter
 * sheet the rename flow uses (surface background, drag handle, 28 dp radius).
 */
@Composable
fun TimeItBottomSheet(
    onDismiss: () -> Unit,
    title: String? = null,
    style: SheetStyle = SheetStyle.TimeIt,
    showHandle: Boolean = true,
    content: @Composable () -> Unit,
) {
    val colors = TimeIt.colors
    val p = colors.palette
    val visible = remember { MutableTransitionState(false).apply { targetState = true } }
    Dialog(
        onDismissRequest = onDismiss,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false),
    ) {
        Box(
            Modifier
                .fillMaxSize()
                .background(if (style == SheetStyle.TimeIt) Color(p.sheetColorScrim) else colors.scrim)
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, onClick = onDismiss),
            contentAlignment = Alignment.BottomCenter,
        ) {
            AnimatedVisibility(
                visibleState = visible,
                enter = slideInVertically(tween(250)) { it } + fadeIn(tween(150)),
            ) {
                val radius = if (style == SheetStyle.TimeIt) TimeItComponent.sheetRadius.dp else 28.dp
                val shape = RoundedCornerShape(topStart = radius, topEnd = radius)
                Column(
                    Modifier
                        .widthIn(max = 640.dp)
                        .fillMaxWidth()
                        .background(if (style == SheetStyle.TimeIt) Color(p.sheetColorBackground) else colors.surface, shape)
                        .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, onClick = {})
                        .navigationBarsPadding()
                        .imePadding(),
                ) {
                    if (style == SheetStyle.TimeIt) {
                        Column(Modifier.padding(start = 8.dp, top = 12.dp, end = 8.dp, bottom = 20.dp)) {
                            Box(
                                Modifier
                                    .align(Alignment.CenterHorizontally)
                                    .width(TimeItComponent.sheetHandleWidth.dp)
                                    .height(TimeItComponent.sheetHandleHeight.dp)
                                    .background(Color(p.sheetColorHandle), TimeItControlShape),
                            )
                            if (title != null) {
                                Spacer(Modifier.height((TimeItComponent.sheetGap + 8).dp))
                                BasicText(
                                    title,
                                    Modifier.padding(horizontal = 8.dp),
                                    style = TimeItType.header.copy(color = Color(p.sheetColorTitle)),
                                )
                            }
                            Spacer(Modifier.height(if (title == null) 16.dp else TimeItComponent.sheetGap.dp))
                            content()
                        }
                    } else {
                        if (showHandle) {
                            Box(Modifier.fillMaxWidth().height(48.dp), contentAlignment = Alignment.Center) {
                                Box(Modifier.width(32.dp).height(4.dp).background(colors.fg.copy(alpha = 0.4f), RoundedCornerShape(2.dp)))
                            }
                        }
                        content()
                    }
                }
            }
        }
    }
}

/** Card-style option row inside a sheet. */
@Composable
fun TimeItSheetOption(title: String, subtitle: String?, onClick: () -> Unit) {
    val p = TimeIt.colors.palette
    TimeItCard(
        modifier = Modifier.fillMaxWidth(),
        onClick = onClick,
        padding = PaddingValues(start = 16.dp, top = 14.dp, end = 16.dp, bottom = 14.dp),
    ) {
        Column(Modifier.fillMaxWidth()) {
            BasicText(title, style = TimeItType.sheetTitle.copy(color = Color(p.sheetOptionColorTitle)))
            if (subtitle != null) {
                Spacer(Modifier.height(6.dp))
                BasicText(subtitle, style = TimeItType.subtitle.copy(color = Color(p.sheetOptionColorSubtitle)))
            }
        }
    }
}

/** Confirm dialog: title, body, Cancel + confirm text buttons. */
@Composable
fun TimeItDialog(
    title: String,
    body: String,
    confirmLabel: String,
    onConfirm: () -> Unit,
    onCancel: () -> Unit,
    cancelLabel: String = "Cancel",
) {
    val p = TimeIt.colors.palette
    Dialog(
        onDismissRequest = onCancel,
        properties = DialogProperties(usePlatformDefaultWidth = false, decorFitsSystemWindows = false),
    ) {
        Box(
            Modifier
                .fillMaxSize()
                .background(Color(p.dialogColorScrim))
                .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, onClick = onCancel)
                .padding(horizontal = 40.dp),
            contentAlignment = Alignment.Center,
        ) {
            val shape = RoundedCornerShape(TimeItComponent.dialogRadius.dp)
            Column(
                Modifier
                    .widthIn(min = 280.dp, max = 560.dp)
                    .background(Color(p.dialogColorBackground), shape)
                    .clickable(interactionSource = remember { MutableInteractionSource() }, indication = null, onClick = {})
                    .padding(TimeItComponent.dialogPadding.dp),
            ) {
                BasicText(title, style = TimeItType.header.copy(color = Color(p.dialogColorTitle)))
                Spacer(Modifier.height(16.dp))
                BasicText(body, style = TimeItType.body.copy(fontSize = 14.sp, color = Color(p.dialogColorBody)))
                Spacer(Modifier.height(24.dp))
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp, Alignment.End)) {
                    TimeItButton(cancelLabel, onCancel, variant = TimeItButtonVariant.Text, compact = true)
                    TimeItButton(confirmLabel, onConfirm, variant = TimeItButtonVariant.Text, compact = true)
                }
            }
        }
    }
}

// --- Text field -------------------------------------------------------------

/**
 * Outlined text field with a floating label that sits in a gap of the border
 * (Material outlined field geometry: 12 dp padding, 1 dp border, 2 dp accent
 * border when focused).
 */
@Composable
fun TimeItTextField(
    value: TextFieldValue,
    onValueChange: (TextFieldValue) -> Unit,
    modifier: Modifier = Modifier,
    label: String? = null,
    hint: String? = null,
    textStyle: TextStyle? = null,
    autofocus: Boolean = false,
    enabled: Boolean = true,
    keyboardOptions: KeyboardOptions = KeyboardOptions.Default,
    keyboardActions: KeyboardActions = KeyboardActions.Default,
    fillColor: Color? = null,
) {
    val colors = TimeIt.colors
    val source = remember { MutableInteractionSource() }
    val focused by source.collectIsFocusedAsState()
    val floated = focused || value.text.isNotEmpty()
    val t by animateFloatAsState(if (floated) 1f else 0f, tween(150), label = "fieldLabel")
    val measurer = rememberTextMeasurer()
    val density = LocalDensity.current
    val style = textStyle ?: TimeItType.body
    val bodyLabel = TimeItType.body
    val floatSize = bodyLabel.fontSize.value * 0.75f
    val labelWidthPx = remember(label, floatSize) {
        if (label == null) 0f
        else measurer.measure(label, bodyLabel.copy(fontSize = floatSize.sp)).size.width.toFloat()
    }
    val floatLabelH = with(density) { (floatSize * 1.3f).sp.toPx() }
    // Flutter reserves no space for the label overhang: the floating label straddles the top
    // border and may overlap whatever sits above the field.
    val topInset = 0.dp
    val focusRequester = remember { FocusRequester() }
    var fieldHeightPx by remember { mutableStateOf(0f) }
    val shape = RoundedCornerShape(TimeItPrimitive.radiusMd.dp)
    val borderColor = if (focused) colors.accent else colors.line.copy(alpha = if (enabled) 1f else 0.5f)
    val borderPx = with(density) { (if (focused) TimeItComponent.fieldBorderWidth * 2 else TimeItComponent.fieldBorderWidth).dp.toPx() }
    val radiusPx = with(density) { TimeItPrimitive.radiusMd.dp.toPx() }
    val gapPadPx = with(density) { 4.dp.toPx() }
    val labelX = with(density) { 12.dp.toPx() }
    val topInsetPx = with(density) { topInset.toPx() }

    Box(modifier.padding(top = topInset)) {
        Box(
            Modifier
                .fillMaxWidth()
                .onSizeChanged { fieldHeightPx = it.height.toFloat() }
                .then(if (fillColor != null) Modifier.background(fillColor, shape) else Modifier)
                .drawBehind {
                    val half = borderPx / 2f
                    val rect = Rect(half, half, size.width - half, size.height - half)
                    val gapW = (labelWidthPx + 2 * gapPadPx) * t
                    clipRect(
                        left = labelX - gapPadPx,
                        top = -borderPx,
                        right = labelX - gapPadPx + gapW,
                        bottom = borderPx * 2f,
                        clipOp = ClipOp.Difference,
                    ) {
                        drawRoundRect(
                            color = borderColor,
                            topLeft = rect.topLeft,
                            size = rect.size,
                            cornerRadius = CornerRadius(radiusPx, radiusPx),
                            style = Stroke(width = borderPx),
                        )
                    }
                },
        ) {
            BasicTextField(
                value = value,
                onValueChange = onValueChange,
                enabled = enabled,
                textStyle = style.copy(color = colors.fg),
                cursorBrush = SolidColor(colors.accent),
                keyboardOptions = keyboardOptions,
                keyboardActions = keyboardActions,
                singleLine = true,
                interactionSource = source,
                decorationBox = { inner ->
                    Box {
                        if (hint != null && value.text.isEmpty() && floated) {
                            BasicText(hint, style = style.copy(color = colors.mute))
                        }
                        inner()
                    }
                },
                modifier = Modifier
                    .fillMaxWidth()
                    .focusRequester(focusRequester)
                    .padding(horizontal = TimeItComponent.fieldPaddingX.dp, vertical = TimeItComponent.fieldPaddingY.dp),
            )
            if (label != null) {
                val sizeSp = (bodyLabel.fontSize.value + (floatSize - bodyLabel.fontSize.value) * t).sp
                val color = if (focused) colors.accent else colors.fg.copy(alpha = 0.8f)
                val labelHeightPx = with(density) { (sizeSp.value * 1.3f).sp.toPx() }
                BasicText(
                    label,
                    modifier = Modifier.offset {
                        val centered = fieldHeightPx / 2f - labelHeightPx / 2f
                        val floating = -labelHeightPx / 2f
                        IntOffset(labelX.toInt(), (centered + (floating - centered) * t).toInt())
                    },
                    style = bodyLabel.copy(fontSize = sizeSp, color = color, lineHeight = (sizeSp.value * 1.3f).sp),
                )
            }
        }
    }
    if (autofocus) {
        LaunchedEffect(Unit) { focusRequester.requestFocus() }
    }
}
