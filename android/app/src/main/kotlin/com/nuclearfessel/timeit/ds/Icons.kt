package com.nuclearfessel.timeit.ds

import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.size
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontVariation
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.LineHeightStyle
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.foundation.text.BasicText
import com.nuclearfessel.timeit.R

/**
 * TimeIt icons: Google Material Symbols (Outlined), same glyph names and
 * codepoints as the Flutter `TimeItIcons`. Every glyph in the app comes from
 * here; never use other icon sets.
 */
enum class TimeItIcon(val codepoint: Int) {
    Add(0xe145),
    Remove(0xe15b),
    Close(0xe5cd),
    Settings(0xe8b8),
    Edit(0xf097),
    Delete(0xe92e),
    Copy(0xe14d),
    DragHandle(0xe25d),
    LightMode(0xe518),
    DarkMode(0xe51c),
    Guide(0xea19),
    ArrowBack(0xe5c4),
    ExpandMore(0xe5cf),
    ChevronRight(0xe5cc),
    MoreHoriz(0xe5d3),
    MoreVert(0xe5d4),
    Play(0xe037),
    Pause(0xe034),
    Skip(0xe044),
}

/** Flutter's default Material Symbols settings: weight 300 in TimeIt, fill 0, grade 0, optical size 48. */
@OptIn(androidx.compose.ui.text.ExperimentalTextApi::class)
private fun symbolsFamily(fill: Float, weight: Int): FontFamily = FontFamily(
    Font(
        R.font.material_symbols_outlined,
        weight = FontWeight(weight),
        variationSettings = FontVariation.Settings(
            FontVariation.weight(weight),
            FontVariation.Setting("FILL", fill),
            FontVariation.Setting("GRAD", 0f),
            FontVariation.Setting("opsz", 48f),
        ),
    ),
)

@Composable
fun TimeItGlyph(
    icon: TimeItIcon,
    modifier: Modifier = Modifier,
    color: Color = TimeIt.colors.fg,
    size: Dp = 24.dp,
    fill: Float = 0f,
    weight: Int = 300,
) {
    val family = remember(fill, weight) { symbolsFamily(fill, weight) }
    // Icons do not follow the font scale, exactly like Flutter's Icon.
    val sizeSp = with(LocalDensity.current) { size.toSp() }
    Box(modifier.size(size), contentAlignment = Alignment.Center) {
        BasicText(
            text = String(Character.toChars(icon.codepoint)),
            style = TextStyle(
                color = color,
                fontFamily = family,
                fontSize = sizeSp,
                lineHeight = sizeSp,
                textAlign = TextAlign.Center,
                lineHeightStyle = LineHeightStyle(
                    LineHeightStyle.Alignment.Center,
                    LineHeightStyle.Trim.None,
                ),
            ),
        )
    }
}
