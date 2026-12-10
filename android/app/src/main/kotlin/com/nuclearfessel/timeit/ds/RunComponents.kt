package com.nuclearfessel.timeit.ds

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.text.BasicText
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.nuclearfessel.timeit.tokens.TimeItComponent

// Run-screen pieces drawn on a phase-colored field. Mirrors packages/timeit_ds
// `TimeItOnChromeButton`, `TimeItProgress(onChrome)` and `TimeItTimerDigits`.

enum class TimeItOnChromeButtonVariant { Filled, Outlined }

/**
 * Primary is an inverted fill (onChrome background, ink label, Hepta);
 * secondary is an outline with an onChrome label.
 */
@Composable
fun TimeItOnChromeButton(
    label: String,
    onClick: (() -> Unit)?,
    modifier: Modifier = Modifier,
    variant: TimeItOnChromeButtonVariant = TimeItOnChromeButtonVariant.Filled,
    height: Dp = TimeItComponent.onChromeHeight.dp,
) {
    val colors = TimeIt.colors
    val enabled = onClick != null
    val onChrome = colors.onChrome
    val ink = colors.onChromeInk
    val base = modifier.height(height)
    when (variant) {
        TimeItOnChromeButtonVariant.Filled -> {
            val style = (if (height >= 64.dp) TimeItType.onChromePrimaryLarge else TimeItType.onChromePrimaryCompact)
            Box(
                base
                    .background(if (enabled) onChrome else onChrome.copy(alpha = 0.4f), TimeItControlShape)
                    .overlayPressable(onClick, ink.copy(alpha = 0.18f))
                    .padding(horizontal = 24.dp),
                contentAlignment = Alignment.Center,
            ) {
                BasicText(label, style = style.copy(color = if (enabled) ink else ink.copy(alpha = 0.7f)))
            }
        }
        TimeItOnChromeButtonVariant.Outlined -> {
            Box(
                base
                    .border(
                        BorderStroke(TimeItComponent.onChromeBorderWidth.dp, onChrome.copy(alpha = 0.55f)),
                        TimeItControlShape,
                    )
                    .overlayPressable(onClick, onChrome.copy(alpha = 0.14f)),
                contentAlignment = Alignment.Center,
            ) {
                BasicText(
                    label,
                    style = TimeItType.onChromeSecondary.copy(
                        color = onChrome.copy(alpha = if (enabled) 1f else 0.4f),
                    ),
                )
            }
        }
    }
}

/** Run phase bar: white indicator on a translucent white track. */
@Composable
fun TimeItRunProgress(value: Float, modifier: Modifier = Modifier) {
    val chrome = TimeIt.colors.onChrome
    Box(
        modifier
            .fillMaxWidth()
            .height(TimeItComponent.progressRunHeight.dp)
            .clip(TimeItControlShape)
            .background(chrome.copy(alpha = 0.2f)),
    ) {
        Box(
            Modifier
                .fillMaxWidth(value.coerceIn(0f, 1f))
                .height(TimeItComponent.progressRunHeight.dp)
                .background(chrome),
        )
    }
}

/** Hepta Slab tabular timer digits ([compact] uses the smaller style). */
@Composable
fun TimeItTimerDigits(
    text: String,
    color: Color,
    fontSizeSp: Float,
    compact: Boolean = false,
    modifier: Modifier = Modifier,
) {
    val base = if (compact) TimeItType.digitsSm else TimeItType.digits
    BasicText(
        text,
        modifier,
        style = base.copy(
            color = color,
            fontSize = androidx.compose.ui.unit.TextUnit(fontSizeSp, androidx.compose.ui.unit.TextUnitType.Sp),
            textAlign = androidx.compose.ui.text.style.TextAlign.Center,
        ),
        maxLines = 1,
        softWrap = false,
    )
}
