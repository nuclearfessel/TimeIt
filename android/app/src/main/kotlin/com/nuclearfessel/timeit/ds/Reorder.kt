package com.nuclearfessel.timeit.ds

import androidx.compose.foundation.ScrollState
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.runtime.staticCompositionLocalOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.graphicsLayer
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onGloballyPositioned
import androidx.compose.ui.layout.positionInWindow
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.zIndex

/**
 * Lets any [ReorderColumn] on a scrolling page ask that page to scroll while an
 * item is dragged near the top or bottom edge (the editor does this).
 */
class AutoScrollHost(val scrollState: ScrollState) {
    /** Pointer y in window coordinates while a drag is active, else null. */
    var pointerY by mutableStateOf<Float?>(null)

    /** Set by the column being dragged: shift the dragged item by the page's scroll delta. */
    var compensate: ((Float) -> Unit)? = null
}

val LocalAutoScroll = staticCompositionLocalOf<AutoScrollHost?> { null }

/**
 * Non-lazy reorderable column. Dragging starts only from the item's handle (the
 * `handle` modifier passed to [content]). The order is previewed while dragging
 * and committed once on drop through [onMove] (oldIndex, final newIndex).
 */
@Composable
fun <T> ReorderColumn(
    items: List<T>,
    key: (T) -> Any,
    onMove: (Int, Int) -> Unit,
    modifier: Modifier = Modifier,
    spacing: Dp = 0.dp,
    shadowRadius: Dp = 8.dp,
    content: @Composable (item: T, index: Int, handle: Modifier, dragging: Boolean) -> Unit,
) {
    val auto = LocalAutoScroll.current
    var order by remember(items) { mutableStateOf(items) }
    val heights = remember { mutableStateMapOf<Any, Int>() }
    var draggedKey by remember { mutableStateOf<Any?>(null) }
    var offset by remember { mutableFloatStateOf(0f) }
    val density = androidx.compose.ui.platform.LocalDensity.current
    val spacingPx = with(density) { spacing.toPx() }
    val onMoveState = rememberUpdatedState(onMove)
    val itemsState = rememberUpdatedState(items)

    fun settle() {
        val k = draggedKey ?: return
        var guard = 0
        while (guard++ < 20) {
            val idx = order.indexOfFirst { key(it) == k }
            if (idx < 0) return
            val h = (heights[k] ?: return).toFloat()
            var moved = false
            if (idx < order.lastIndex) {
                val nh = (heights[key(order[idx + 1])] ?: 0).toFloat()
                // Like Flutter: swap once the dragged item's trailing edge passes the neighbor's midpoint.
                if (offset >= spacingPx + nh / 2f) {
                    order = order.toMutableList().apply { add(idx + 1, removeAt(idx)) }
                    offset -= nh + spacingPx
                    moved = true
                }
            }
            if (!moved && idx > 0) {
                val ph = (heights[key(order[idx - 1])] ?: 0).toFloat()
                if (offset <= -(spacingPx + ph / 2f)) {
                    order = order.toMutableList().apply { add(idx - 1, removeAt(idx)) }
                    offset += ph + spacingPx
                    moved = true
                }
            }
            if (!moved) return
        }
    }

    Column(modifier, verticalArrangement = Arrangement.spacedBy(spacing)) {
        order.forEachIndexed { index, item ->
            val k = key(item)
            // Keyed so an item keeps its composition (and its drag gesture) when it changes slot.
            androidx.compose.runtime.key(k) {
            val dragging = draggedKey == k
            var handleWindowOrigin by remember { mutableStateOf(Offset.Zero) }
            val handle = Modifier
                .onGloballyPositioned { handleWindowOrigin = it.positionInWindow() }
                .pointerInput(k) {
                    detectDragGestures(
                        onDragStart = {
                            draggedKey = k
                            offset = 0f
                            auto?.compensate = { delta -> offset += delta; settle() }
                        },
                        onDrag = { change, amount ->
                            change.consume()
                            offset += amount.y
                            auto?.pointerY = handleWindowOrigin.y + change.position.y
                            settle()
                        },
                        onDragEnd = {
                            val moving = draggedKey
                            draggedKey = null
                            auto?.pointerY = null
                            auto?.compensate = null
                            if (moving != null) {
                                val from = itemsState.value.indexOfFirst { key(it) == moving }
                                val to = order.indexOfFirst { key(it) == moving }
                                if (from >= 0 && to >= 0 && from != to) onMoveState.value(from, to)
                            }
                        },
                        onDragCancel = {
                            draggedKey = null
                            auto?.pointerY = null
                            auto?.compensate = null
                            order = itemsState.value
                        },
                    )
                }
            Box(
                Modifier
                    .onSizeChanged { heights[k] = it.height }
                    .zIndex(if (dragging) 1f else 0f)
                    .graphicsLayer { translationY = if (dragging) offset else 0f }
                    .then(
                        if (dragging) Modifier.shadow(
                            14.dp,
                            RoundedCornerShape(shadowRadius),
                            ambientColor = Color.Black.copy(alpha = 0.35f),
                            spotColor = Color.Black.copy(alpha = 0.35f),
                        ) else Modifier,
                    ),
            ) {
                content(item, index, handle, dragging)
            }
            }
        }
    }
}
