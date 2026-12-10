package com.nuclearfessel.timeit.core

// Port of app/lib/utils/format.dart.

/** `mm:ss` for the run clock. */
fun formatDuration(totalSeconds: Int): String {
    val total = if (totalSeconds < 0) 0 else totalSeconds
    return "${(total / 60).toString().padStart(2, '0')}:${(total % 60).toString().padStart(2, '0')}"
}

/** `45s`, `3m`, `3m 20s` for summaries. */
fun formatSeconds(seconds: Int): String {
    val s = if (seconds < 0) 0 else seconds
    val m = s / 60
    val r = s % 60
    return when {
        m == 0 -> "${r}s"
        r == 0 -> "${m}m"
        else -> "${m}m ${r}s"
    }
}
