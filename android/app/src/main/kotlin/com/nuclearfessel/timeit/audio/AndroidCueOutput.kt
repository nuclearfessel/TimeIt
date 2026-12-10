package com.nuclearfessel.timeit.audio

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.view.HapticFeedbackConstants
import android.view.View
import com.nuclearfessel.timeit.core.AlertTone
import com.nuclearfessel.timeit.core.CueKind
import com.nuclearfessel.timeit.core.CueOutput

/**
 * Android primitives behind the shared CueController. Same strategy as the
 * Flutter app: beeps use a media player that mixes (no focus), while "Lower
 * music" holds a near-silent looping stream that owns transient-may-duck focus
 * for the whole running workout. Audio failures never stop the timer.
 */
class AndroidCueOutput(private val context: Context) : CueOutput {
    /** View used for haptics; set by the screen that is showing. */
    @Volatile
    var hapticView: View? = null

    private val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private var beep: MediaPlayer? = null
    private var hold: MediaPlayer? = null
    private var focus: AudioFocusRequest? = null

    private val beepAttrs = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
        .build()

    private val holdAttrs = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()

    private fun rawId(name: String): Int =
        context.resources.getIdentifier(name, "raw", context.packageName)

    private fun player(resName: String, attrs: AudioAttributes, loop: Boolean, volume: Float): MediaPlayer? {
        val id = rawId(resName)
        if (id == 0) return null
        val afd = context.resources.openRawResourceFd(id) ?: return null
        return afd.use {
            MediaPlayer().apply {
                setAudioAttributes(attrs)
                setDataSource(it.fileDescriptor, it.startOffset, it.length)
                isLooping = loop
                setVolume(volume, volume)
                prepare()
            }
        }
    }

    @Synchronized
    override fun playTone(tone: AlertTone, emphasis: Boolean, volume: Double) {
        try {
            beep?.let { runCatching { it.stop() }; it.release() }
            beep = null
            val name = "tone_${tone.jsonName}" + if (emphasis) "_emphasis" else ""
            val v = volume.coerceIn(0.0, 1.0).toFloat()
            val p = player(name, beepAttrs, loop = false, volume = v) ?: return
            p.setOnCompletionListener { mp ->
                synchronized(this) { if (beep === mp) beep = null }
                mp.release()
            }
            beep = p
            p.start()
        } catch (_: Exception) {
            // Audio failure should never stop the timer UI.
        }
    }

    override fun vibrate(kind: CueKind) {
        // Same view haptics Flutter's HapticFeedback uses on Android.
        val view = hapticView ?: return
        val constant = when (kind) {
            CueKind.Countdown -> HapticFeedbackConstants.VIRTUAL_KEY
            CueKind.Phase, CueKind.Confirm -> HapticFeedbackConstants.KEYBOARD_TAP
            CueKind.Complete -> HapticFeedbackConstants.LONG_PRESS
        }
        view.post { runCatching { view.performHapticFeedback(constant) } }
    }

    @Synchronized
    override fun setDuckHold(active: Boolean) {
        try {
            if (active) {
                if (hold != null) return
                val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                    .setAudioAttributes(holdAttrs)
                    .setWillPauseWhenDucked(false)
                    .setOnAudioFocusChangeListener { }
                    .build()
                audio.requestAudioFocus(request)
                focus = request
                // Near-inaudible tone (not digital silence) keeps the duck session alive.
                hold = player("silence", holdAttrs, loop = true, volume = 1f)?.also { it.start() }
            } else {
                hold?.let { runCatching { it.stop() }; it.release() }
                hold = null
                focus?.let { audio.abandonAudioFocusRequest(it) }
                focus = null
            }
        } catch (_: Exception) {
            hold = null
        }
    }

    fun release() {
        setDuckHold(false)
        synchronized(this) {
            beep?.release()
            beep = null
        }
    }
}
