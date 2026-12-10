package com.nuclearfessel.timeit.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.gestures.scrollBy
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.ExperimentalLayoutApi
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.ime
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicText
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.snapshotFlow
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalDensity
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.graphics.lerp
import com.nuclearfessel.timeit.core.EditorDraft
import com.nuclearfessel.timeit.core.MAX_PHASE_MINUTES
import com.nuclearfessel.timeit.core.MAX_PHASE_SECONDS_PART
import com.nuclearfessel.timeit.core.PhaseType
import com.nuclearfessel.timeit.core.SaveResult
import com.nuclearfessel.timeit.core.TimerKind
import com.nuclearfessel.timeit.core.TimerRound
import com.nuclearfessel.timeit.core.WorkoutTimer
import com.nuclearfessel.timeit.core.formatSeconds
import com.nuclearfessel.timeit.ds.AutoScrollHost
import com.nuclearfessel.timeit.ds.LocalAutoScroll
import com.nuclearfessel.timeit.ds.ReorderColumn
import com.nuclearfessel.timeit.ds.SheetStyle
import com.nuclearfessel.timeit.ds.TimeIt
import com.nuclearfessel.timeit.ds.TimeItAppBar
import com.nuclearfessel.timeit.ds.TimeItBottomSheet
import com.nuclearfessel.timeit.ds.TimeItButton
import com.nuclearfessel.timeit.ds.TimeItButtonVariant
import com.nuclearfessel.timeit.ds.TimeItCard
import com.nuclearfessel.timeit.ds.TimeItFabExtended
import com.nuclearfessel.timeit.ds.TimeItIcon
import com.nuclearfessel.timeit.ds.TimeItIconButton
import com.nuclearfessel.timeit.ds.TimeItPhaseChip
import com.nuclearfessel.timeit.ds.TimeItPhaseRow
import com.nuclearfessel.timeit.ds.TimeItSnackbar
import com.nuclearfessel.timeit.ds.TimeItStepper
import com.nuclearfessel.timeit.ds.TimeItText
import com.nuclearfessel.timeit.ds.TimeItTextField
import com.nuclearfessel.timeit.ds.TimeItType
import com.nuclearfessel.timeit.ds.TimeItWheel
import com.nuclearfessel.timeit.ds.TimeItGlyph
import com.nuclearfessel.timeit.ds.phaseColor
import com.nuclearfessel.timeit.ds.timeItPressable
import androidx.compose.foundation.shape.RoundedCornerShape
import kotlinx.coroutines.delay

private sealed interface EditorSheet {
    data class PickPhase(val onPick: (PhaseType) -> Unit) : EditorSheet
    data class Duration(val title: String, val initial: Int, val onSet: (Int) -> Unit) : EditorSheet
    data class Rounds(val initial: Int, val handle: Boolean, val onSet: (Int) -> Unit) : EditorSheet
    data class RoundName(val index: Int) : EditorSheet
}

@OptIn(ExperimentalLayoutApi::class)
@Composable
fun EditorScreen(
    draft: EditorDraft,
    skipLastRest: Boolean,
    onSave: (WorkoutTimer) -> Unit,
    onBack: () -> Unit,
) {
    val colors = TimeIt.colors
    val timer by draft.timer.collectAsState()
    var nameField by remember { mutableStateOf(TextFieldValue(draft.current.name)) }
    var sheet by remember { mutableStateOf<EditorSheet?>(null) }
    var snack by remember { mutableStateOf<String?>(null) }
    val scroll = rememberScrollState()
    val host = remember { AutoScrollHost(scroll) }
    val density = LocalDensity.current
    val topInset = WindowInsets.statusBars.getTop(density)
    val bottomInset = WindowInsets.navigationBars.getBottom(density)
    val view = LocalView.current
    val imeVisible = WindowInsets.ime.getBottom(density) > 0

    // Scroll the page while an item is dragged near the top or bottom edge.
    LaunchedEffect(host) {
        val edge = with(density) { 72.dp.toPx() }
        val step = with(density) { 18.dp.toPx() }
        val toolbar = with(density) { 56.dp.toPx() }
        snapshotFlow { host.pointerY != null }.collect { active ->
            while (active) {
                val y = host.pointerY ?: break
                val topBound = topInset + toolbar + edge
                val bottomBound = view.height - bottomInset - edge
                val delta = when {
                    y < topBound -> -step * ((topBound - y) / edge).coerceIn(0f, 1f)
                    y > bottomBound -> step * ((y - bottomBound) / edge).coerceIn(0f, 1f)
                    else -> 0f
                }
                if (delta != 0f) {
                    val consumed = scroll.scrollBy(delta)
                    host.compensate?.invoke(consumed)
                }
                delay(16)
            }
        }
    }
    LaunchedEffect(snack) {
        if (snack != null) {
            delay(4000)
            snack = null
        }
    }

    fun save() {
        when (val r = draft.validate()) {
            is SaveResult.Ok -> onSave(r.timer)
            is SaveResult.Invalid -> snack = r.message
        }
    }

    fun pickPhase(onPick: (PhaseType) -> Unit) {
        sheet = EditorSheet.PickPhase(onPick)
    }

    CompositionLocalProvider(LocalAutoScroll provides host) {
        Box(Modifier.fillMaxSize()) {
            Column(Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.statusBars)) {
                TimeItAppBar(
                    leading = { TimeItIconButton(TimeItIcon.ArrowBack, onClick = onBack, contentDescription = "Back") },
                    title = { TimeItText(if (draft.isNew) "New timer" else "Edit timer", TimeItType.header, colors.fg) },
                    actions = { TimeItButton("Save", onClick = ::save, variant = TimeItButtonVariant.Text, compact = true) },
                )
                Column(
                    Modifier
                        .weight(1f)
                        .verticalScroll(scroll)
                        .padding(start = 16.dp, top = 8.dp, end = 16.dp)
                        .windowInsetsPadding(WindowInsets.navigationBars)
                        .padding(bottom = 24.dp),
                ) {
                    TimeItTextField(
                        value = nameField,
                        onValueChange = { nameField = it; draft.setName(it.text) },
                        label = "Name",
                        textStyle = TimeItType.header.copy(fontSize = 22.sp),
                        keyboardOptions = KeyboardOptions(imeAction = ImeAction.Next),
                    )
                    Spacer(Modifier.height(16.dp))
                    BasicText(
                        if (timer.kind == TimerKind.Simple) "Simple" else "Advanced",
                        style = TimeItType.materialBody.copy(color = colors.mute),
                    )
                    Spacer(Modifier.height(12.dp))
                    if (timer.kind == TimerKind.Simple) {
                        SimpleFields(draft, timer, onPickPhase = ::pickPhase, setSheet = { sheet = it })
                    } else {
                        AdvancedFields(draft, timer, onPickPhase = ::pickPhase, setSheet = { sheet = it })
                    }
                    Spacer(Modifier.height(24.dp))
                    BasicText(
                        "Total ${formatSeconds(timer.totalSeconds(skipLastRest))}",
                        style = TimeItType.materialBody.copy(color = colors.mute),
                    )
                }
            }
            if (timer.kind == TimerKind.Advanced && !imeVisible) {
                TimeItFabExtended(
                    label = "Add round",
                    onClick = draft::addRound,
                    modifier = Modifier
                        .align(Alignment.BottomEnd)
                        .windowInsetsPadding(WindowInsets.navigationBars)
                        .padding(end = 32.dp, bottom = 28.dp),
                )
            }
            TimeItSnackbar(snack, Modifier.align(Alignment.BottomCenter))
        }
    }

    when (val s = sheet) {
        null -> Unit
        is EditorSheet.PickPhase -> PhasePickerSheet(
            onDismiss = { sheet = null },
            onPick = { sheet = null; s.onPick(it) },
        )
        is EditorSheet.Duration -> DurationSheet(
            title = s.title,
            initialSeconds = s.initial,
            onDismiss = { sheet = null },
            onSet = { sheet = null; s.onSet(it) },
        )
        is EditorSheet.Rounds -> RoundsSheet(
            initial = s.initial,
            showHandle = s.handle,
            onDismiss = { sheet = null },
            onSet = { sheet = null; s.onSet(it) },
        )
        is EditorSheet.RoundName -> {
            val round = timer.advancedRounds.getOrNull(s.index)
            if (round != null) {
                RoundNameSheet(
                    initialName = round.name,
                    placeholder = "Round ${s.index + 1}",
                    onDismiss = { sheet = null },
                    onSave = { sheet = null; draft.renameRound(s.index, it) },
                )
            } else {
                sheet = null
            }
        }
    }
}

// --- Simple ---------------------------------------------------------------------

@Composable
private fun SimpleFields(
    draft: EditorDraft,
    timer: WorkoutTimer,
    onPickPhase: ((PhaseType) -> Unit) -> Unit,
    setSheet: (EditorSheet) -> Unit,
) {
    val colors = TimeIt.colors
    BasicText(
        "Build the phase stack for each round. Standby before the first work runs once; rounds repeat from the first work phase.",
        style = TimeItType.materialBody.copy(color = colors.mute, lineHeight = (14 * 1.35f).sp),
    )
    Spacer(Modifier.height(12.dp))
    if (timer.simpleSteps.isNotEmpty()) {
        PhaseStackCard {
            ReorderColumn(
                items = timer.simpleSteps.mapIndexed { i, s -> i to s },
                key = { (i, s) -> "simple-step-$i-${s.type.name}-${s.seconds}" },
                onMove = draft::reorderSimple,
            ) { (index, step), _, handle, _ ->
                TimeItPhaseRow(
                    type = step.type,
                    durationLabel = formatSeconds(step.seconds),
                    handle = handle,
                    showDividerBelow = index < timer.simpleSteps.size - 1,
                    onPhaseTap = { onPickPhase { draft.setSimpleType(index, it) } },
                    onDurationTap = {
                        setSheet(EditorSheet.Duration(step.type.label, step.seconds) { draft.setSimpleSeconds(index, it) })
                    },
                    onDelete = { draft.deleteSimple(index) },
                )
            }
        }
        Spacer(Modifier.height(8.dp))
    }
    PhaseAddControl(onAdd = draft::addSimplePhase)
    if (timer.simpleSteps.isEmpty()) {
        Spacer(Modifier.height(8.dp))
        BasicText("Add at least one phase.", style = TimeItType.materialBody.copy(color = colors.mute, fontSize = 13.sp))
    }
    Spacer(Modifier.height(16.dp))
    TimeItStepper(
        label = "Rounds",
        value = timer.rounds,
        onNudge = draft::setRounds,
        onPick = { setSheet(EditorSheet.Rounds(timer.rounds, handle = true) { draft.setRounds(it) }) },
    )
    Spacer(Modifier.height(8.dp))
}

// --- Advanced -------------------------------------------------------------------

@Composable
private fun AdvancedFields(
    draft: EditorDraft,
    timer: WorkoutTimer,
    onPickPhase: ((PhaseType) -> Unit) -> Unit,
    setSheet: (EditorSheet) -> Unit,
) {
    val colors = TimeIt.colors
    BasicText(
        "Each round has its own phase stack and can run up to 99 times. Drag rounds to reorder — numbers update automatically.",
        style = TimeItType.materialBody.copy(color = colors.mute, lineHeight = (14 * 1.35f).sp),
    )
    Spacer(Modifier.height(12.dp))
    ReorderColumn(
        items = timer.advancedRounds,
        key = { it.id },
        onMove = draft::reorderRounds,
    ) { round, roundIndex, handle, _ ->
        RoundCard(
            round = round,
            roundIndex = roundIndex,
            handle = handle,
            draft = draft,
            onPickPhase = onPickPhase,
            setSheet = setSheet,
        )
    }
    if (timer.advancedRounds.isEmpty()) {
        BasicText(
            "No rounds yet. Add one to build this timer.",
            style = TimeItType.materialBody.copy(color = colors.mute, lineHeight = (14 * 1.35f).sp),
        )
        Spacer(Modifier.height(12.dp))
    }
}

@Composable
private fun RoundCard(
    round: TimerRound,
    roundIndex: Int,
    handle: Modifier,
    draft: EditorDraft,
    onPickPhase: ((PhaseType) -> Unit) -> Unit,
    setSheet: (EditorSheet) -> Unit,
) {
    val colors = TimeIt.colors
    val title = round.displayName(roundIndex + 1)
    val rename = { setSheet(EditorSheet.RoundName(roundIndex)) }
    Box(Modifier.padding(bottom = 12.dp)) {
        TimeItCard(
            Modifier.fillMaxWidth(),
            padding = PaddingValues(start = 8.dp, top = 10.dp, end = 8.dp, bottom = 12.dp),
        ) {
            Column(Modifier.fillMaxWidth()) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(handle.padding(horizontal = 4.dp)) { TimeItGlyph(TimeItIcon.DragHandle, color = colors.mute) }
                    Box(
                        Modifier
                            .weight(1f)
                            .timeItPressable(rename, com.nuclearfessel.timeit.ds.TimeItControlShape)
                            .padding(vertical = 6.dp, horizontal = 4.dp),
                    ) {
                        BasicText(
                            title,
                            maxLines = 1,
                            overflow = TextOverflow.Ellipsis,
                            style = TimeItType.header.copy(fontSize = 18.sp, color = colors.fg),
                        )
                    }
                    TimeItIconButton(TimeItIcon.Edit, onClick = rename, contentDescription = "Rename round")
                    Spacer(Modifier.width(8.dp))
                    TimeItIconButton(TimeItIcon.Copy, onClick = { draft.duplicateRound(roundIndex) }, contentDescription = "Duplicate round")
                    Spacer(Modifier.width(8.dp))
                    TimeItIconButton(TimeItIcon.Delete, onClick = { draft.deleteRound(roundIndex) }, contentDescription = "Delete round")
                }
                Box(Modifier.padding(start = 8.dp, end = 4.dp, bottom = 8.dp)) {
                    TimeItStepper(
                        label = "Times",
                        value = round.repeats,
                        inline = true,
                        onNudge = { draft.setRepeats(roundIndex, it) },
                        onPick = {
                            setSheet(EditorSheet.Rounds(round.repeats, handle = false) { draft.setRepeats(roundIndex, it) })
                        },
                    )
                }
                if (round.steps.isNotEmpty()) {
                    PhaseStackCard {
                        ReorderColumn(
                            items = round.steps.mapIndexed { i, s -> i to s },
                            key = { (i, s) -> "${round.id}-step-$i-${s.type.name}" },
                            onMove = { o, n -> draft.reorderPhases(roundIndex, o, n) },
                        ) { (index, step), _, h, _ ->
                            TimeItPhaseRow(
                                type = step.type,
                                durationLabel = formatSeconds(step.seconds),
                                handle = h,
                                showDividerBelow = index < round.steps.size - 1,
                                onPhaseTap = { onPickPhase { draft.setPhaseType(roundIndex, index, it) } },
                                onDurationTap = {
                                    setSheet(EditorSheet.Duration(step.type.label, step.seconds) { draft.setPhaseSeconds(roundIndex, index, it) })
                                },
                                onDelete = { draft.deletePhase(roundIndex, index) },
                            )
                        }
                    }
                }
                Box(Modifier.padding(start = 8.dp, top = 8.dp, end = 4.dp)) {
                    PhaseAddControl(onAdd = { draft.addPhase(roundIndex, it) })
                }
                if (round.steps.isEmpty()) {
                    Box(Modifier.padding(start = 8.dp, top = 8.dp, end = 4.dp)) {
                        BasicText(
                            "Add at least one phase to this round.",
                            style = TimeItType.materialBody.copy(color = colors.mute, fontSize = 13.sp),
                        )
                    }
                }
            }
        }
    }
}

// --- Shared pieces ----------------------------------------------------------------

@Composable
private fun PhaseStackCard(content: @Composable () -> Unit) {
    TimeItCard(Modifier.fillMaxWidth(), padding = PaddingValues(0.dp)) { content() }
}

@Composable
private fun PhaseAddControl(onAdd: (PhaseType) -> Unit) {
    val colors = TimeIt.colors
    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
        BasicText(
            "Add phase",
            Modifier.weight(1f),
            style = TimeItType.materialBody.copy(color = colors.fg),
        )
        PhaseType.entries.forEachIndexed { i, type ->
            if (i > 0) Spacer(Modifier.width(6.dp))
            TimeItPhaseChip(type) { onAdd(type) }
        }
    }
}

// --- Sheets -----------------------------------------------------------------------

@Composable
private fun PhasePickerSheet(onDismiss: () -> Unit, onPick: (PhaseType) -> Unit) {
    val colors = TimeIt.colors
    TimeItBottomSheet(onDismiss = onDismiss, style = SheetStyle.MaterialDefault, showHandle = false) {
        Column(Modifier.fillMaxWidth().padding(start = 8.dp, top = 10.dp, end = 8.dp, bottom = 16.dp)) {
            PhaseType.entries.forEachIndexed { i, type ->
                if (i > 0) Spacer(Modifier.height(4.dp))
                Row(
                    Modifier
                        .fillMaxWidth()
                        .timeItPressable({ onPick(type) }, com.nuclearfessel.timeit.ds.TimeItControlShape)
                        .padding(horizontal = 16.dp, vertical = 14.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Box(Modifier.size(12.dp).background(phaseColor(type), CircleShape))
                    Spacer(Modifier.width(14.dp))
                    BasicText(
                        type.label,
                        style = TimeItType.materialBody.copy(fontSize = 16.sp, lineHeight = (16 * 1.2f).sp, color = colors.fg, letterSpacing = 0.sp),
                    )
                }
            }
        }
    }
}

private fun digitsOnly(raw: TextFieldValue): TextFieldValue =
    if (raw.text.all { it.isDigit() }) raw else raw.copy(text = raw.text.filter { it.isDigit() })

@Composable
private fun SheetTitle(text: String) {
    BasicText(text, style = TimeItType.header.copy(fontSize = 20.sp, color = TimeIt.colors.fg))
}

@Composable
private fun SheetActions(onCancel: () -> Unit, onSet: () -> Unit) {
    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp, Alignment.End)) {
        TimeItButton("Cancel", onCancel, variant = TimeItButtonVariant.Text, compact = true)
        TimeItButton("Set", onSet, compact = true)
    }
}

@Composable
private fun fieldFill() = lerp(TimeIt.colors.bg, TimeIt.colors.surface, 0.22f)

@Composable
private fun DurationSheet(title: String, initialSeconds: Int, onDismiss: () -> Unit, onSet: (Int) -> Unit) {
    val colors = TimeIt.colors
    val maxTotal = MAX_PHASE_MINUTES * 60 + MAX_PHASE_SECONDS_PART
    val total0 = initialSeconds.coerceIn(0, maxTotal)
    var minutes by remember { mutableIntStateOf((total0 / 60).coerceIn(0, MAX_PHASE_MINUTES)) }
    var seconds by remember { mutableIntStateOf((total0 - minutes * 60).coerceIn(0, MAX_PHASE_SECONDS_PART)) }
    var text by remember { mutableStateOf(TextFieldValue("$total0", TextRange("$total0".length))) }
    val total = minutes * 60 + seconds

    fun syncText() {
        if (text.text != "$total") text = TextFieldValue("$total", TextRange("$total".length))
    }

    TimeItBottomSheet(onDismiss = onDismiss, style = SheetStyle.MaterialDefault) {
        Column(
            Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, bottom = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            SheetTitle(title)
            Spacer(Modifier.height(8.dp))
            Row(Modifier.fillMaxWidth()) {
                WheelColumn("min", MAX_PHASE_MINUTES + 1, minutes, Modifier.weight(1f)) {
                    minutes = it
                    syncText()
                }
                WheelColumn("sec", MAX_PHASE_SECONDS_PART + 1, seconds, Modifier.weight(1f)) {
                    seconds = it
                    syncText()
                }
            }
            Spacer(Modifier.height(8.dp))
            TimeItTextField(
                value = text,
                onValueChange = { raw ->
                    val v = digitsOnly(raw)
                    text = v
                    v.text.toIntOrNull()?.let { parsed ->
                        val clamped = parsed.coerceIn(0, maxTotal)
                        minutes = (clamped / 60).coerceIn(0, MAX_PHASE_MINUTES)
                        seconds = (clamped - minutes * 60).coerceIn(0, MAX_PHASE_SECONDS_PART)
                    }
                },
                label = "Or type total seconds",
                fillColor = fieldFill(),
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Text, imeAction = ImeAction.Done, autoCorrectEnabled = false),
                keyboardActions = KeyboardActions(onDone = { onSet(total) }),
            )
            Spacer(Modifier.height(8.dp))
            SheetActions(onCancel = onDismiss, onSet = { onSet(total) })
        }
    }
}

@Composable
private fun WheelColumn(unit: String, count: Int, selected: Int, modifier: Modifier, onSelected: (Int) -> Unit) {
    Column(modifier, horizontalAlignment = Alignment.CenterHorizontally) {
        BasicText(
            unit,
            style = TimeItType.materialBody.copy(color = TimeIt.colors.mute, fontSize = 13.sp, lineHeight = (13 * 1.43f).sp),
        )
        Spacer(Modifier.height(4.dp))
        TimeItWheel(count, selected, onSelected, Modifier.fillMaxWidth())
    }
}

@Composable
private fun RoundsSheet(initial: Int, showHandle: Boolean, onDismiss: () -> Unit, onSet: (Int) -> Unit) {
    var selected by remember { mutableIntStateOf(initial.coerceIn(1, 99)) }
    var text by remember { mutableStateOf(TextFieldValue("$selected", TextRange("$selected".length))) }
    TimeItBottomSheet(onDismiss = onDismiss, style = SheetStyle.MaterialDefault, showHandle = showHandle) {
        Column(
            Modifier.fillMaxWidth().padding(start = 16.dp, top = 0.dp, end = 16.dp, bottom = 16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            SheetTitle("Rounds")
            Spacer(Modifier.height(8.dp))
            // The wheel shows 1..99; its index is value - 1.
            TimeItWheel(99, selected - 1, { i ->
                selected = i + 1
                if (text.text != "$selected") text = TextFieldValue("$selected", TextRange("$selected".length))
            }, Modifier.fillMaxWidth(), labelOffset = 1)
            Spacer(Modifier.height(8.dp))
            TimeItTextField(
                value = text,
                onValueChange = { raw ->
                    val v = digitsOnly(raw)
                    text = v
                    v.text.toIntOrNull()?.let { selected = it.coerceIn(1, 99) }
                },
                label = "Or type rounds",
                fillColor = fieldFill(),
                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Text, imeAction = ImeAction.Done, autoCorrectEnabled = false),
                keyboardActions = KeyboardActions(onDone = { onSet(selected) }),
            )
            Spacer(Modifier.height(8.dp))
            SheetActions(onCancel = onDismiss, onSet = { onSet(selected) })
        }
    }
}

@Composable
private fun RoundNameSheet(initialName: String, placeholder: String, onDismiss: () -> Unit, onSave: (String) -> Unit) {
    val colors = TimeIt.colors
    var text by remember { mutableStateOf(TextFieldValue(initialName, TextRange(initialName.length))) }
    TimeItBottomSheet(onDismiss = onDismiss, style = SheetStyle.MaterialDefault) {
        Column(Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, bottom = 16.dp)) {
            SheetTitle("Round name")
            Spacer(Modifier.height(12.dp))
            TimeItTextField(
                value = text,
                onValueChange = { text = it },
                label = "Name",
                hint = placeholder,
                autofocus = true,
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                keyboardActions = KeyboardActions(onDone = { onSave(text.text) }),
            )
            Spacer(Modifier.height(16.dp))
            BasicText("Leave blank to use “$placeholder”.", style = TimeItType.subtitle.copy(color = colors.mute))
            Spacer(Modifier.height(16.dp))
            Row(Modifier.fillMaxWidth()) {
                TimeItButton("Cancel", onDismiss, Modifier.weight(1f), variant = TimeItButtonVariant.Outlined, expanded = true)
                Spacer(Modifier.width(12.dp))
                TimeItButton("Save", { onSave(text.text) }, Modifier.weight(1f), expanded = true)
            }
        }
    }
}
