package com.nuclearfessel.timeit.core

import kotlin.test.Test
import kotlin.test.assertEquals

class FormatTest {
    @Test
    fun formatSecondsMatchesFlutter() {
        assertEquals("0s", formatSeconds(0))
        assertEquals("45s", formatSeconds(45))
        assertEquals("3m", formatSeconds(180))
        assertEquals("3m 20s", formatSeconds(200))
        assertEquals("0s", formatSeconds(-5))
    }

    @Test
    fun formatDurationMatchesFlutter() {
        assertEquals("00:00", formatDuration(0))
        assertEquals("00:10", formatDuration(10))
        assertEquals("01:05", formatDuration(65))
        assertEquals("100:00", formatDuration(6000))
        assertEquals("00:00", formatDuration(-1))
    }
}
