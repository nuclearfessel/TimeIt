package com.nuclearfessel.timeit.ui

import androidx.compose.foundation.Image
import androidx.compose.foundation.gestures.detectDragGestures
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
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.windowInsetsPadding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.boundsInWindow
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.platform.LocalView
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.input.TextFieldValue
import androidx.compose.ui.text.TextRange
import androidx.compose.ui.text.input.ImeAction
import androidx.compose.foundation.text.KeyboardActions
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.IntRect
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.zIndex
import com.nuclearfessel.timeit.R
import com.nuclearfessel.timeit.core.SettingsRepository
import com.nuclearfessel.timeit.core.TimerKind
import com.nuclearfessel.timeit.core.TimerRepository
import com.nuclearfessel.timeit.core.WorkoutTimer
import com.nuclearfessel.timeit.core.formatSeconds
import com.nuclearfessel.timeit.ds.SheetStyle
import com.nuclearfessel.timeit.ds.TimeIt
import com.nuclearfessel.timeit.ds.TimeItAppBar
import com.nuclearfessel.timeit.ds.TimeItBottomSheet
import com.nuclearfessel.timeit.ds.TimeItBrandTitle
import com.nuclearfessel.timeit.ds.TimeItButton
import com.nuclearfessel.timeit.ds.TimeItButtonVariant
import com.nuclearfessel.timeit.ds.TimeItCard
import com.nuclearfessel.timeit.ds.TimeItDialog
import com.nuclearfessel.timeit.ds.TimeItFabExtended
import com.nuclearfessel.timeit.ds.TimeItGlyph
import com.nuclearfessel.timeit.ds.TimeItIcon
import com.nuclearfessel.timeit.ds.TimeItIconButton
import com.nuclearfessel.timeit.ds.TimeItMenuAt
import com.nuclearfessel.timeit.ds.TimeItMenuItem
import com.nuclearfessel.timeit.ds.TimeItSheetOption
import com.nuclearfessel.timeit.ds.TimeItText
import com.nuclearfessel.timeit.ds.TimeItTextField
import com.nuclearfessel.timeit.ds.TimeItType
import com.nuclearfessel.timeit.tokens.TimeItComponent

@Composable
fun HomeScreen(
    timers: TimerRepository,
    settings: SettingsRepository,
    onRun: (WorkoutTimer) -> Unit,
    onSettings: () -> Unit,
    onCreate: (TimerKind) -> Unit,
    onEdit: (WorkoutTimer) -> Unit,
) {
    val list by timers.timers.collectAsState()
    val prefs by settings.state.collectAsState()
    val colors = TimeIt.colors
    val view = LocalView.current

    var menu by remember { mutableStateOf<Pair<WorkoutTimer, IntRect>?>(null) }
    var newSheet by remember { mutableStateOf(false) }
    var renaming by remember { mutableStateOf<WorkoutTimer?>(null) }
    var deleting by remember { mutableStateOf<WorkoutTimer?>(null) }

    fun openMenu(timer: WorkoutTimer, rect: IntRect) {
        view.performHapticFeedback(android.view.HapticFeedbackConstants.KEYBOARD_TAP)
        menu = timer to rect
    }

    fun requestDelete(timer: WorkoutTimer) {
        if (prefs.deleteWithoutConfirmation) timers.delete(timer.id) else deleting = timer
    }

    Box(Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize().windowInsetsPadding(WindowInsets.statusBars)) {
            TimeItAppBar(
                title = { TimeItBrandTitle() },
                actions = {
                    TimeItIconButton(
                        icon = TimeItIcon.Settings,
                        onClick = onSettings,
                        contentDescription = "Settings",
                        fill = 1f,
                    )
                },
            )
            if (list.isEmpty()) {
                EmptyState(onCreate)
            } else {
                TimerList(
                    list = list,
                    skipLastRest = prefs.skipLastRest,
                    onRun = onRun,
                    onMenu = ::openMenu,
                    onReorder = timers::reorder,
                )
            }
        }
        if (list.isNotEmpty()) {
            // Flutter: Scaffold FAB margin 16 + Padding(right 16, bottom 12).
            TimeItFabExtended(
                label = "New timer",
                onClick = { newSheet = true },
                modifier = Modifier
                    .align(Alignment.BottomEnd)
                    .windowInsetsPadding(WindowInsets.navigationBars)
                    .padding(end = 32.dp, bottom = 28.dp),
            )
        }
    }

    menu?.let { (timer, rect) ->
        TimeItMenuAt(rect, onDismiss = { menu = null }) {
            TimeItMenuItem("Edit timer", onClick = { menu = null; onEdit(timer) })
            TimeItMenuItem("Rename timer", onClick = { menu = null; renaming = timer })
            TimeItMenuItem("Duplicate timer", onClick = { menu = null; timers.insertAfter(timer.id, timer.duplicate()) })
            TimeItMenuItem("Delete timer", color = colors.error, onClick = { menu = null; requestDelete(timer) })
        }
    }

    if (newSheet) {
        TimeItBottomSheet(onDismiss = { newSheet = false }) {
            Column(Modifier.fillMaxWidth()) {
                TimeItSheetOption("Simple timer", "Standby, work, rest phases and rounds") {
                    newSheet = false
                    onCreate(TimerKind.Simple)
                }
                Spacer(Modifier.height(8.dp))
                TimeItSheetOption("Advanced timer", "Rounds with their own phase stacks") {
                    newSheet = false
                    onCreate(TimerKind.Advanced)
                }
            }
        }
    }

    renaming?.let { timer ->
        RenameSheet(
            initialName = timer.name,
            onDismiss = { renaming = null },
            onSave = { raw ->
                renaming = null
                val name = raw.trim()
                // A blank name would leave an unlabelled card, so keep the old one.
                if (name.isNotEmpty() && name != timer.name) timers.upsert(timer.copy(name = name))
            },
        )
    }

    deleting?.let { timer ->
        TimeItDialog(
            title = "Delete timer?",
            body = "Remove “${timer.name}”?",
            confirmLabel = "Delete",
            onConfirm = { deleting = null; timers.delete(timer.id) },
            onCancel = { deleting = null },
        )
    }
}

@Composable
private fun RenameSheet(initialName: String, onDismiss: () -> Unit, onSave: (String) -> Unit) {
    var text by remember { mutableStateOf(TextFieldValue(initialName, TextRange(0, initialName.length))) }
    TimeItBottomSheet(onDismiss = onDismiss, style = SheetStyle.MaterialDefault) {
        Column(Modifier.fillMaxWidth().padding(start = 16.dp, end = 16.dp, bottom = 16.dp)) {
            TimeItText("Rename timer", TimeItType.header.copy(fontSize = 20.sp), TimeIt.colors.fg)
            Spacer(Modifier.height(12.dp))
            TimeItTextField(
                value = text,
                onValueChange = { text = it },
                label = "Name",
                autofocus = true,
                keyboardOptions = KeyboardOptions(imeAction = ImeAction.Done),
                keyboardActions = KeyboardActions(onDone = { onSave(text.text) }),
            )
            Spacer(Modifier.height(16.dp))
            Row(Modifier.fillMaxWidth()) {
                TimeItButton("Cancel", onDismiss, Modifier.weight(1f), variant = TimeItButtonVariant.Outlined, expanded = true)
                Spacer(Modifier.size(12.dp))
                TimeItButton("Save", { onSave(text.text) }, Modifier.weight(1f), expanded = true)
            }
        }
    }
}

@Composable
private fun TimerList(
    list: List<WorkoutTimer>,
    skipLastRest: Boolean,
    onRun: (WorkoutTimer) -> Unit,
    onMenu: (WorkoutTimer, IntRect) -> Unit,
    onReorder: (Int, Int) -> Unit,
) {
    val state = rememberLazyListState()
    // Display order while a drag is in progress; committed to the store on drop.
    var order by remember(list) { mutableStateOf(list) }
    var draggedId by remember { mutableStateOf<String?>(null) }
    var dragAccum by remember { mutableStateOf(0f) }
    var dragStart by remember { mutableStateOf(0) }

    fun itemInfo(id: String) = state.layoutInfo.visibleItemsInfo.firstOrNull { it.key == id }

    fun maybeSwap() {
        val id = draggedId ?: return
        val me = itemInfo(id) ?: return
        // Like Flutter: swap once the dragged card's leading/trailing edge passes a neighbor's midpoint.
        val top = dragStart + dragAccum
        val bottom = top + me.size
        val target = state.layoutInfo.visibleItemsInfo.firstOrNull {
            val mid = it.offset + it.size / 2f
            it.key != id && ((it.offset > me.offset && mid < bottom) || (it.offset < me.offset && mid > top))
        } ?: return
        val from = order.indexOfFirst { it.id == id }
        val to = order.indexOfFirst { it.id == target.key }
        if (from < 0 || to < 0 || from == to) return
        order = order.toMutableList().apply { add(to, removeAt(from)) }
    }

    LazyColumn(
        state = state,
        contentPadding = PaddingValues(start = 16.dp, top = 8.dp, end = 16.dp, bottom = 100.dp),
        verticalArrangement = Arrangement.spacedBy(10.dp),
    ) {
        itemsIndexed(order, key = { _, t -> t.id }) { _, timer ->
            val dragging = draggedId == timer.id
            Box(
                Modifier
                    .then(if (dragging) Modifier else Modifier.animateItem())
                    .zIndex(if (dragging) 1f else 0f)
                    .graphicsLayer {
                        translationY = if (dragging) {
                            val current = itemInfo(timer.id)?.offset ?: dragStart
                            dragStart + dragAccum - current
                        } else {
                            0f
                        }
                    }
                    .then(
                        if (dragging) {
                            Modifier.shadow(
                                elevation = 14.dp,
                                shape = RoundedCornerShape(TimeItComponent.cardRadius.dp),
                                ambientColor = Color.Black.copy(alpha = 0.35f),
                                spotColor = Color.Black.copy(alpha = 0.35f),
                            )
                        } else {
                            Modifier
                        },
                    ),
            ) {
                TimerCard(
                    timer = timer,
                    skipLastRest = skipLastRest,
                    onClick = { onRun(timer) },
                    onMenu = onMenu,
                    dragHandle = Modifier.pointerInput(timer.id) {
                        detectDragGestures(
                            onDragStart = {
                                draggedId = timer.id
                                dragAccum = 0f
                                dragStart = itemInfo(timer.id)?.offset ?: 0
                            },
                            onDrag = { change, amount ->
                                change.consume()
                                dragAccum += amount.y
                                maybeSwap()
                            },
                            onDragEnd = {
                                val id = draggedId
                                draggedId = null
                                if (id != null) {
                                    val from = list.indexOfFirst { it.id == id }
                                    val to = order.indexOfFirst { it.id == id }
                                    if (from >= 0 && to >= 0 && from != to) onReorder(from, to)
                                }
                            },
                            onDragCancel = {
                                draggedId = null
                                order = list
                            },
                        )
                    },
                )
            }
        }
    }
}

@Composable
private fun TimerCard(
    timer: WorkoutTimer,
    skipLastRest: Boolean,
    onClick: () -> Unit,
    onMenu: (WorkoutTimer, IntRect) -> Unit,
    dragHandle: Modifier,
) {
    val colors = TimeIt.colors
    val kindLabel = if (timer.kind == TimerKind.Simple) "Simple" else "Advanced"
    val total = formatSeconds(timer.totalSeconds(skipLastRest))
    val summary = if (timer.kind == TimerKind.Simple) {
        "${timer.simpleSteps.size} phases · ${timer.rounds} rounds · $total"
    } else {
        "${timer.advancedRoundCount} rounds · ${timer.advancedRounds.sumOf { it.repeats }} runs · $total"
    }
    var moreBounds by remember { mutableStateOf(IntRect.Zero) }
    TimeItCard(
        modifier = Modifier.fillMaxWidth(),
        onClick = onClick,
        onLongPress = { p -> onMenu(timer, IntRect(p.x.toInt(), p.y.toInt(), p.x.toInt(), p.y.toInt())) },
        padding = PaddingValues(start = 8.dp, top = 14.dp, end = 8.dp, bottom = 14.dp),
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            // Drag handle: 40x40 container, same glyph as the editor's.
            Box(dragHandle.size(TimeItComponent.iconButtonSize.dp), contentAlignment = Alignment.Center) {
                TimeItGlyph(TimeItIcon.DragHandle, color = colors.mute)
            }
            Spacer(Modifier.size(8.dp))
            Column(Modifier.weight(1f)) {
                TimeItText(timer.name, TimeItType.title, colors.fg)
                Spacer(Modifier.height(4.dp))
                TimeItText("$kindLabel · $summary", TimeItType.subtitle, colors.mute)
            }
            TimeItIconButton(
                icon = TimeItIcon.MoreVert,
                onClick = { onMenu(timer, moreBounds) },
                contentDescription = "More",
                weight = 700,
                modifier = Modifier.onGloballyPositioned {
                    val b = it.boundsInWindow()
                    moreBounds = IntRect(b.left.toInt(), b.top.toInt(), b.right.toInt(), b.bottom.toInt())
                },
            )
        }
    }
}

@Composable
private fun EmptyState(onCreate: (TimerKind) -> Unit) {
    val colors = TimeIt.colors
    Box(Modifier.fillMaxSize().padding(horizontal = 28.dp, vertical = 28.dp), contentAlignment = Alignment.Center) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
            Image(
                painter = painterResource(R.drawable.timeit_mark_color),
                contentDescription = null,
                modifier = Modifier.size(112.dp),
            )
            Spacer(Modifier.height(18.dp))
            TimeItText(
                "Your next routine starts here.",
                TimeItType.emptyHeadline.copy(textAlign = TextAlign.Center),
                colors.fg,
            )
            Spacer(Modifier.height(10.dp))
            TimeItText(
                "Create a timer. Simple work/rest rounds, or advanced rounds each with their own phase stack.",
                TimeItType.emptyBody.copy(textAlign = TextAlign.Center),
                colors.mute,
            )
            Spacer(Modifier.height(28.dp))
            TimeItButton("Create timer", onClick = { onCreate(TimerKind.Simple) }, expanded = true)
            Spacer(Modifier.height(12.dp))
            TimeItButton(
                "Create advanced timer",
                onClick = { onCreate(TimerKind.Advanced) },
                variant = TimeItButtonVariant.Outlined,
                expanded = true,
            )
        }
    }
}
