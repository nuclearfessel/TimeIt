package com.nuclearfessel.timeit.ui

import android.content.Intent
import android.net.Uri
import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.FlowRow
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.lerp
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.layout.positionInParent
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.AnnotatedString
import androidx.compose.ui.text.SpanStyle
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.buildAnnotatedString
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.withStyle
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.nuclearfessel.timeit.core.GuideBlock
import com.nuclearfessel.timeit.core.GuideContent
import com.nuclearfessel.timeit.core.GuideKind
import com.nuclearfessel.timeit.core.GuideSection
import com.nuclearfessel.timeit.core.PhaseType
import com.nuclearfessel.timeit.ds.TimeIt
import com.nuclearfessel.timeit.ds.TimeItAppBar
import com.nuclearfessel.timeit.ds.TimeItControlShape
import com.nuclearfessel.timeit.ds.TimeItGlyph
import com.nuclearfessel.timeit.ds.TimeItIcon
import com.nuclearfessel.timeit.ds.TimeItIconButton
import com.nuclearfessel.timeit.ds.TimeItMenuAnchor
import com.nuclearfessel.timeit.ds.TimeItMenuItem
import com.nuclearfessel.timeit.ds.TimeItSnackbar
import com.nuclearfessel.timeit.ds.TimeItText
import com.nuclearfessel.timeit.ds.TimeItType
import com.nuclearfessel.timeit.ds.phaseColor
import com.nuclearfessel.timeit.ds.timeItPressable
import com.nuclearfessel.timeit.tokens.TimeItPrimitive
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch

@Composable
private fun guideBody(): TextStyle =
    TimeItType.materialBody.copy(fontSize = 14.sp, lineHeight = (14 * 1.45f).sp, color = TimeIt.colors.fg)

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun GuideScreen(onBack: () -> Unit) {
    val colors = TimeIt.colors
    val scroll = rememberScrollState()
    val scope = rememberCoroutineScope()
    val density = LocalDensity.current
    val tops = remember { mutableStateMapOf<String, Float>() }
    var viewportH by remember { mutableStateOf(0) }
    var snack by remember { mutableStateOf<String?>(null) }
    val showBackToTop by remember { derivedStateOf { scroll.value >= with(density) { 120.dp.toPx() } } }
    val context = LocalContext.current
    val padTop = with(density) { 12.dp.toPx() }

    androidx.compose.runtime.LaunchedEffect(snack) {
        if (snack != null) {
            delay(4000)
            snack = null
        }
    }

    fun jumpTo(id: String) {
        val y = tops[id] ?: return
        scope.launch {
            val target = (padTop + y - 0.02f * viewportH).toInt().coerceAtLeast(0)
            scroll.animateScrollTo(target, tween(320, easing = CubicBezierEasing(0.33f, 1f, 0.68f, 1f)))
        }
    }

    fun openUrl(url: String) {
        val ok = runCatching {
            context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        }.isSuccess
        if (!ok) snack = "Could not open link."
    }

    Box(Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.statusBars)) {
            TimeItAppBar(
                leading = { TimeItIconButton(TimeItIcon.ArrowBack, onClick = onBack, contentDescription = "Back") },
                title = { TimeItText("User guide", TimeItType.header, colors.fg) },
            )
            JumpBar(onJump = ::jumpTo)
            Box(Modifier.weight(1f).fillMaxWidth().onSizeChanged { viewportH = it.height }) {
                Column(Modifier.fillMaxSize().verticalScroll(scroll)) {
                    Column(
                        Modifier
                            .padding(
                                start = 16.dp, top = 12.dp, end = 16.dp,
                                bottom = 32.dp + if (showBackToTop) 64.dp else 0.dp,
                            )
                            .windowInsetsPadding(WindowInsets.navigationBars),
                    ) {
                        BasicText(
                            GuideContent.TITLE,
                            style = TimeItType.header.copy(fontSize = 28.sp, color = colors.fg),
                        )
                        Spacer(Modifier.height(8.dp))
                        BasicText(GuideContent.INTRO, style = guideBody().copy(color = colors.mute))
                        Spacer(Modifier.height(16.dp))
                        PhaseLegend()
                        Spacer(Modifier.height(28.dp))
                        GuideContent.sections.forEach { section ->
                            SectionView(
                                section,
                                Modifier.onGloballyPositioned { tops[section.id] = it.positionInParent().y },
                                onLink = ::openUrl,
                            )
                        }
                    }
                }
            }
        }
        if (showBackToTop) {
            BackToTop(
                onClick = { scope.launch { scroll.animateScrollTo(0, tween(320, easing = CubicBezierEasing(0.33f, 1f, 0.68f, 1f))) } },
                modifier = Modifier
                    .align(Alignment.BottomEnd)
                    .windowInsetsPadding(WindowInsets.navigationBars)
                    .padding(end = 20.dp, bottom = 20.dp),
            )
        }
        TimeItSnackbar(snack, Modifier.align(Alignment.BottomCenter))
    }
}

@Composable
private fun JumpBar(onJump: (String) -> Unit) {
    val colors = TimeIt.colors
    var open by remember { mutableStateOf(false) }
    val shape = RoundedCornerShape(TimeItPrimitive.radiusMd.dp)
    Column(Modifier.fillMaxWidth().background(colors.surface)) {
        Row(
            Modifier.fillMaxWidth().padding(start = 16.dp, top = 10.dp, end = 16.dp, bottom = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            BasicText(
                "On this page",
                style = TimeItType.materialBody.copy(
                    fontSize = 11.5.sp, fontWeight = FontWeight.SemiBold, letterSpacing = 0.7.sp, color = colors.mute,
                ),
            )
            Spacer(Modifier.width(12.dp))
            Box(Modifier.weight(1f)) {
                TimeItMenuAnchor(
                    open = open,
                    onDismiss = { open = false },
                    matchAnchorWidth = true,
                    menuBelowAnchor = true,
                    anchor = {
                        Row(
                            Modifier
                                .fillMaxWidth()
                                .height(44.dp)
                                .background(lerp(colors.bg, colors.surface, 0.12f), shape)
                                .border(BorderStroke(1.dp, if (open) colors.phaseWork.copy(alpha = 0.7f) else colors.line), shape)
                                .timeItPressable({ open = !open }, shape)
                                .padding(start = 12.dp, end = 8.dp),
                            verticalAlignment = Alignment.CenterVertically,
                        ) {
                            BasicText(
                                "Jump to section",
                                Modifier.weight(1f),
                                style = TimeItType.body.copy(color = colors.fg),
                            )
                            TimeItGlyph(TimeItIcon.ExpandMore, color = colors.mute)
                        }
                    },
                ) {
                    GuideContent.jumps.forEach { j ->
                        TimeItMenuItem(j.label, onClick = {
                            open = false
                            onJump(j.id)
                        })
                    }
                }
            }
        }
        Box(Modifier.fillMaxWidth().height(1.dp).background(colors.line))
    }
}

@Composable
private fun BackToTop(onClick: () -> Unit, modifier: Modifier = Modifier) {
    val colors = TimeIt.colors
    // Ink fill + white label + work border in both themes, like the site.
    val ink = Color(com.nuclearfessel.timeit.tokens.TimeItColors.light.colorFg)
    Box(
        modifier
            .shadow(8.dp, TimeItControlShape)
            .background(ink, TimeItControlShape)
            .border(BorderStroke(2.dp, colors.phaseWork), TimeItControlShape)
            .timeItPressable(onClick, TimeItControlShape, onAccent = true)
            .padding(horizontal = 18.dp, vertical = 12.dp),
    ) {
        BasicText(
            "Back to top",
            style = TimeItType.button.copy(color = colors.onChrome, fontWeight = FontWeight.Bold, fontSize = 14.sp, letterSpacing = 0.3.sp),
        )
    }
}

@Composable
private fun PhaseLegend() {
    val colors = TimeIt.colors
    @OptIn(ExperimentalLayoutApi::class)
    FlowRow(horizontalArrangement = Arrangement.spacedBy(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        listOf(PhaseType.Standby, PhaseType.Work, PhaseType.Rest).forEach { type ->
            Row(verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.size(12.dp).background(phaseColor(type), RoundedCornerShape(3.dp)))
                Spacer(Modifier.width(6.dp))
                BasicText(
                    type.label,
                    style = TimeItType.materialBody.copy(color = colors.mute, fontWeight = FontWeight.SemiBold, fontSize = 13.sp),
                )
            }
        }
    }
}

@Composable
private fun SectionView(section: GuideSection, modifier: Modifier, onLink: (String) -> Unit) {
    val colors = TimeIt.colors
    val tint = phaseColor(section.phase)
    Column(modifier.fillMaxWidth().padding(bottom = 36.dp)) {
        Box(Modifier.fillMaxWidth().height(3.dp).background(tint, RoundedCornerShape(2.dp)))
        Spacer(Modifier.height(12.dp))
        BasicText(
            section.phaseLabel.uppercase(),
            style = TimeItType.materialBody.copy(color = tint, fontWeight = FontWeight.Bold, fontSize = 11.sp, letterSpacing = 1.2.sp),
        )
        Spacer(Modifier.height(4.dp))
        BasicText(section.title, style = TimeItType.header.copy(fontSize = 22.sp, color = colors.fg))
        Spacer(Modifier.height(12.dp))
        section.blocks.forEach { BlockView(it, onLink) }
    }
}

@Composable
private fun BlockView(block: GuideBlock, onLink: (String) -> Unit) {
    val colors = TimeIt.colors
    when (block.kind) {
        GuideKind.Space -> Spacer(Modifier.height(block.height.dp))
        GuideKind.Body -> BasicText(block.text, style = guideBody())
        GuideKind.Subhead -> Box(Modifier.padding(bottom = 8.dp)) {
            BasicText(block.text, style = TimeItType.header.copy(fontSize = 17.sp, color = colors.fg))
        }
        GuideKind.Bullets -> Column(Modifier.fillMaxWidth()) {
            block.items.forEach { item -> BulletRow(AnnotatedString(item)) }
        }
        GuideKind.Numbered -> Column(Modifier.fillMaxWidth()) {
            block.items.forEachIndexed { i, item ->
                Row(Modifier.padding(bottom = 8.dp)) {
                    Box(Modifier.width(22.dp)) {
                        BasicText("${i + 1}.", style = guideBody().copy(color = colors.mute, fontWeight = FontWeight.Bold))
                    }
                    BasicText(item, Modifier.weight(1f), style = guideBody())
                }
            }
        }
        GuideKind.Bullet -> BulletRow(boldLead(block.text, block.detail))
        GuideKind.PhaseBullet -> Row(Modifier.padding(bottom = 8.dp)) {
            Box(Modifier.padding(top = 3.dp)) {
                Box(Modifier.size(12.dp).background(phaseColor(block.phase!!), RoundedCornerShape(3.dp)))
            }
            Spacer(Modifier.width(10.dp))
            BasicText(boldLead(block.text, block.detail), Modifier.weight(1f), style = guideBody())
        }
        GuideKind.Shot -> ShotView(block)
        GuideKind.Link -> Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.CenterStart) {
            Box(
                Modifier
                    .timeItPressable({ onLink(block.url) }, TimeItControlShape)
                    .padding(horizontal = 4.dp, vertical = 8.dp),
            ) {
                BasicText(
                    block.text,
                    style = TimeItType.body.copy(color = colors.link, fontWeight = FontWeight.Medium),
                )
            }
        }
        GuideKind.MiniStrip -> MiniStrip()
        GuideKind.Legend -> PhaseLegend()
    }
}

private fun boldLead(lead: String, detail: String): AnnotatedString = buildAnnotatedString {
    withStyle(SpanStyle(fontWeight = FontWeight.Bold)) { append(lead) }
    append(detail)
}

@Composable
private fun BulletRow(text: AnnotatedString) {
    val colors = TimeIt.colors
    Row(Modifier.fillMaxWidth().padding(bottom = 8.dp)) {
        Box(Modifier.padding(top = 7.dp)) { Box(Modifier.size(5.dp).background(colors.mute, CircleShape)) }
        Spacer(Modifier.width(10.dp))
        BasicText(text, Modifier.weight(1f), style = guideBody())
    }
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
private fun MiniStrip() {
    val chips = listOf(
        "R1 Standby" to PhaseType.Standby,
        "R1 Work" to PhaseType.Work,
        "R1 Rest" to PhaseType.Rest,
        "R2 Work" to PhaseType.Work,
        "R2 Rest" to PhaseType.Rest,
    )
    FlowRow(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
        chips.forEach { (label, type) ->
            Box(
                Modifier
                    .background(phaseColor(type), RoundedCornerShape(TimeItPrimitive.radiusMd.dp))
                    .padding(horizontal = 10.dp, vertical = 6.dp),
            ) {
                BasicText(
                    label,
                    style = TimeItType.materialBody.copy(
                        color = TimeIt.colors.onChrome,
                        fontWeight = FontWeight.Bold,
                        fontSize = TimeItPrimitive.space3.sp,
                    ),
                )
            }
        }
    }
}

@Composable
private fun ShotView(block: GuideBlock) {
    val colors = TimeIt.colors
    val context = LocalContext.current
    val dark = colors.dark
    val name = "guide_" + block.asset.replace('-', '_') + if (block.themed) (if (dark) "_dark" else "_light") else ""
    val resId = remember(name) { context.resources.getIdentifier(name, "drawable", context.packageName) }
    val aspect = if (block.wide) 2772f / 1272f else 1272f / 2752f
    val maxWidth = if (block.wide) 560.dp else 280.dp
    val shape = RoundedCornerShape(TimeItPrimitive.radiusMd.dp)
    Column(Modifier.fillMaxWidth()) {
        Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
            Box(
                Modifier
                    .widthIn(max = maxWidth)
                    .fillMaxWidth()
                    .aspectRatio(aspect)
                    .background(colors.surface, shape)
                    .border(BorderStroke(1.dp, colors.line), shape)
                    .clip(shape),
            ) {
                if (resId != 0) {
                    Image(
                        painter = painterResource(resId),
                        contentDescription = block.text,
                        modifier = Modifier.fillMaxSize(),
                        contentScale = ContentScale.Fit,
                    )
                }
            }
        }
        Spacer(Modifier.height(8.dp))
        BasicText(
            block.text,
            Modifier.fillMaxWidth(),
            style = TimeItType.materialBody.copy(
                color = colors.mute, fontSize = 12.sp, lineHeight = (12 * 1.35f).sp, textAlign = TextAlign.Center,
            ),
        )
    }
}
