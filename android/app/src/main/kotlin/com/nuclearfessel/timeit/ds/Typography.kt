package com.nuclearfessel.timeit.ds

import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.LineHeightStyle
import androidx.compose.ui.unit.sp
import com.nuclearfessel.timeit.R
import com.nuclearfessel.timeit.tokens.TimeItFontFamily
import com.nuclearfessel.timeit.tokens.TimeItTextStyle
import com.nuclearfessel.timeit.tokens.TimeItTextStyles

val HeptaSlab = FontFamily(
    Font(R.font.hepta_slab_regular, FontWeight.Normal),
    Font(R.font.hepta_slab_medium, FontWeight.Medium),
    Font(R.font.hepta_slab_semibold, FontWeight.SemiBold),
    Font(R.font.hepta_slab_bold, FontWeight.Bold),
)

val PlusJakartaSans = FontFamily(
    Font(R.font.plus_jakarta_sans_regular, FontWeight.Normal),
    Font(R.font.plus_jakarta_sans_medium, FontWeight.Medium),
    Font(R.font.plus_jakarta_sans_semibold, FontWeight.SemiBold),
    Font(R.font.plus_jakarta_sans_bold, FontWeight.Bold),
)

private const val MATERIAL_LINE_HEIGHT = 1.43
private const val MATERIAL_LETTER_SPACING = 0.25

/** Maps a generated token text style to Compose. Line height is a multiple of the size. */
fun TimeItTextStyle.toCompose(): TextStyle = TextStyle(
    fontFamily = if (family == TimeItFontFamily.Display) HeptaSlab else PlusJakartaSans,
    fontWeight = FontWeight(weight),
    fontSize = size.sp,
    // Flutter text that sets no height / letter spacing inherits Material bodyMedium
    // (height 1.43, letter spacing 0.25 sp). The Flutter app relies on that everywhere, so
    // matching it here keeps text widths and line heights identical.
    lineHeight = (size * (lineHeight ?: MATERIAL_LINE_HEIGHT)).sp,
    letterSpacing = (letterSpacing ?: MATERIAL_LETTER_SPACING).sp,
    fontFeatureSettings = if (tabularFigures) "tnum" else null,
    lineHeightStyle = LineHeightStyle(LineHeightStyle.Alignment.Center, LineHeightStyle.Trim.None),
)

/** The composed styles, same names as Flutter's `TimeItTypography`. */
object TimeItType {
    val digits = TimeItTextStyles.digits.toCompose()
    val digitsSm = TimeItTextStyles.digitsSm.toCompose()
    val header = TimeItTextStyles.header.toCompose()
    val title = TimeItTextStyles.title.toCompose()
    val section = TimeItTextStyles.section.toCompose()
    val meta = TimeItTextStyles.meta.toCompose()
    val value = TimeItTextStyles.value.toCompose()
    val button = TimeItTextStyles.button.toCompose()
    val body = TimeItTextStyles.body.toCompose()
    val subtitle = TimeItTextStyles.subtitle.toCompose()
    val sheetTitle = TimeItTextStyles.sheetTitle.toCompose()
    val emptyHeadline = TimeItTextStyles.emptyHeadline.toCompose()
    val emptyHeadlineLandscape = TimeItTextStyles.emptyHeadlineLandscape.toCompose()
    val emptyBody = TimeItTextStyles.emptyBody.toCompose()
    val emptyBodyLandscape = TimeItTextStyles.emptyBodyLandscape.toCompose()
    val phaseLabel = TimeItTextStyles.phaseLabel.toCompose()
    val phaseLabelTight = TimeItTextStyles.phaseLabelTight.toCompose()
    val onChromePrimaryLarge = TimeItTextStyles.onChromePrimaryLarge.toCompose()
    val onChromePrimaryCompact = TimeItTextStyles.onChromePrimaryCompact.toCompose()
    val onChromeSecondary = TimeItTextStyles.onChromeSecondary.toCompose()
    val runMeta = TimeItTextStyles.runMeta.toCompose()

    /**
     * Flutter's default body style under Material 3 (bodyMedium: 14 sp, 0.25 letter
     * spacing, 1.43 line height) in Jakarta Medium. Used by the editor's plain
     * `Text(...)` lines, which don't use a TimeIt style.
     */
    val materialBody = TextStyle(
        fontFamily = PlusJakartaSans,
        fontWeight = FontWeight.Medium,
        fontSize = 14.sp,
        letterSpacing = 0.25.sp,
        lineHeight = 20.sp,
    )
}
