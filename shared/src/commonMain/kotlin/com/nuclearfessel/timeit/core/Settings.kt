package com.nuclearfessel.timeit.core

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

// Port of app/lib/models/alert_tone.dart and app/lib/services/settings_store.dart.

/** Shared palette of alert beep sounds for start, end, confirm, and finish cues. */
enum class AlertTone(val label: String) {
    Blip("Blip"),
    Pip("Pip"),
    Chime("Chime"),
    Buzz("Buzz"),
    Chirp("Chirp"),
    Pulse("Pulse");

    val jsonName: String get() = name.lowercase()

    /** Short soft asset for start/end beep trains ("do"). */
    val assetPath: String get() = "sounds/tone_$jsonName.wav"

    /** Longer louder asset for confirm/finish ("DOOOO"). */
    val emphasisAssetPath: String get() = "sounds/tone_${jsonName}_emphasis.wav"

    fun assetPathFor(emphasis: Boolean): String = if (emphasis) emphasisAssetPath else assetPath

    companion object {
        fun fromName(name: String?, fallback: AlertTone): AlertTone =
            entries.firstOrNull { it.jsonName == name } ?: fallback
    }
}

/** App chrome theme. Never follows the OS: Light or Dark only. */
enum class AppAppearance(val label: String) {
    Light("Light"),
    Dark("Dark");

    val jsonName: String get() = name.lowercase()

    companion object {
        fun fromName(name: String?): AppAppearance =
            entries.firstOrNull { it.jsonName == name } ?: Dark
    }
}

const val MAX_BEEP_COUNT = 5

data class Settings(
    val appearance: AppAppearance = AppAppearance.Dark,
    /** Master switch for all workout beeps (start, end/countdown, complete). */
    val alertSounds: Boolean = true,
    /** How many start-of-phase beeps (0-5), one per second. */
    val startBeepCount: Int = 1,
    /** How many countdown beeps leading into the end of each phase (0-5). */
    val endBeepCount: Int = 3,
    val startTone: AlertTone = AlertTone.Pip,
    val endTone: AlertTone = AlertTone.Blip,
    /** Sound on the count after start beeps and after end beeps (shared). */
    val confirmTone: AlertTone = AlertTone.Chirp,
    val finishTone: AlertTone = AlertTone.Chime,
    /** When true, other apps' audio is ducked for the whole running workout. */
    val lowerMusicDuringWorkout: Boolean = false,
    /** Haptic feedback on phase / countdown / complete cues. */
    val vibrateOnAlert: Boolean = false,
    /** When true, Delete removes a timer immediately (no confirm dialog). */
    val deleteWithoutConfirmation: Boolean = false,
    /** When true, trailing rest at the end of a workout is omitted. */
    val skipLastRest: Boolean = true,
    /** When true, the screen stays awake while a workout run is in progress. */
    val keepScreenOnDuringWorkout: Boolean = false,
) {
    /**
     * True when a workout would actually play start or end beeps. "Lower music" only
     * applies then: with Alert sounds off, or both beep sliders at 0, nothing is
     * audible to make room for, so other audio is left alone.
     */
    val hasAudibleBeeps: Boolean get() = alertSounds && (startBeepCount > 0 || endBeepCount > 0)
}

/**
 * Small synchronous key-value store. Android backs it with SharedPreferences and
 * iOS with UserDefaults. The platform adapter maps keys onto the Flutter app's
 * existing storage (the `flutter.` prefix) so upgraded installs keep their data.
 */
interface KeyValueStore {
    fun getString(key: String): String?
    fun getBoolean(key: String): Boolean?
    fun getInt(key: String): Int?
    fun putString(key: String, value: String)
    fun putBoolean(key: String, value: Boolean)
    fun putInt(key: String, value: Int)
}

/** In-memory store for tests and previews. */
class MemoryKeyValueStore : KeyValueStore {
    val values = mutableMapOf<String, Any>()
    override fun getString(key: String) = values[key] as? String
    override fun getBoolean(key: String) = values[key] as? Boolean
    override fun getInt(key: String) = values[key] as? Int
    override fun putString(key: String, value: String) { values[key] = value }
    override fun putBoolean(key: String, value: Boolean) { values[key] = value }
    override fun putInt(key: String, value: Int) { values[key] = value }
}

class SettingsRepository(private val store: KeyValueStore) {
    private val _state = MutableStateFlow(Settings())
    val state: StateFlow<Settings> = _state.asStateFlow()

    var loaded: Boolean = false
        private set

    val current: Settings get() = _state.value

    fun load() {
        _state.value = Settings(
            appearance = AppAppearance.fromName(store.getString(APPEARANCE)),
            alertSounds = store.getBoolean(ALERT_SOUNDS) ?: true,
            startBeepCount = (store.getInt(START_BEEPS) ?: 1).coerceIn(0, MAX_BEEP_COUNT),
            endBeepCount = (store.getInt(END_BEEPS) ?: 3).coerceIn(0, MAX_BEEP_COUNT),
            startTone = AlertTone.fromName(store.getString(START_TONE), AlertTone.Pip),
            endTone = AlertTone.fromName(store.getString(END_TONE), AlertTone.Blip),
            confirmTone = AlertTone.fromName(store.getString(CONFIRM_TONE), AlertTone.Chirp),
            finishTone = AlertTone.fromName(store.getString(FINISH_TONE), AlertTone.Chime),
            lowerMusicDuringWorkout = store.getBoolean(LOWER_MUSIC) ?: false,
            vibrateOnAlert = store.getBoolean(VIBRATE) ?: false,
            deleteWithoutConfirmation = store.getBoolean(DELETE_WITHOUT_CONFIRM) ?: false,
            skipLastRest = store.getBoolean(SKIP_LAST_REST) ?: true,
            keepScreenOnDuringWorkout = store.getBoolean(KEEP_SCREEN_ON) ?: false,
        )
        loaded = true
    }

    fun setAppearance(value: AppAppearance) {
        if (current.appearance == value) return
        _state.value = current.copy(appearance = value)
        store.putString(APPEARANCE, value.jsonName)
    }

    fun setAlertSounds(value: Boolean) {
        _state.value = current.copy(alertSounds = value)
        store.putBoolean(ALERT_SOUNDS, value)
    }

    fun setStartBeepCount(value: Int) {
        val next = value.coerceIn(0, MAX_BEEP_COUNT)
        if (current.startBeepCount == next) return
        _state.value = current.copy(startBeepCount = next)
        store.putInt(START_BEEPS, next)
    }

    fun setEndBeepCount(value: Int) {
        val next = value.coerceIn(0, MAX_BEEP_COUNT)
        if (current.endBeepCount == next) return
        _state.value = current.copy(endBeepCount = next)
        store.putInt(END_BEEPS, next)
    }

    fun setStartTone(value: AlertTone) {
        if (current.startTone == value) return
        _state.value = current.copy(startTone = value)
        store.putString(START_TONE, value.jsonName)
    }

    fun setEndTone(value: AlertTone) {
        if (current.endTone == value) return
        _state.value = current.copy(endTone = value)
        store.putString(END_TONE, value.jsonName)
    }

    fun setConfirmTone(value: AlertTone) {
        if (current.confirmTone == value) return
        _state.value = current.copy(confirmTone = value)
        store.putString(CONFIRM_TONE, value.jsonName)
    }

    fun setFinishTone(value: AlertTone) {
        if (current.finishTone == value) return
        _state.value = current.copy(finishTone = value)
        store.putString(FINISH_TONE, value.jsonName)
    }

    fun setLowerMusicDuringWorkout(value: Boolean) {
        _state.value = current.copy(lowerMusicDuringWorkout = value)
        store.putBoolean(LOWER_MUSIC, value)
    }

    fun setVibrateOnAlert(value: Boolean) {
        _state.value = current.copy(vibrateOnAlert = value)
        store.putBoolean(VIBRATE, value)
    }

    fun setDeleteWithoutConfirmation(value: Boolean) {
        _state.value = current.copy(deleteWithoutConfirmation = value)
        store.putBoolean(DELETE_WITHOUT_CONFIRM, value)
    }

    fun setSkipLastRest(value: Boolean) {
        _state.value = current.copy(skipLastRest = value)
        store.putBoolean(SKIP_LAST_REST, value)
    }

    fun setKeepScreenOnDuringWorkout(value: Boolean) {
        _state.value = current.copy(keepScreenOnDuringWorkout = value)
        store.putBoolean(KEEP_SCREEN_ON, value)
    }

    companion object {
        // Same keys as the Flutter app (app/lib/services/settings_store.dart).
        const val APPEARANCE = "timeit.settings.appearance.v1"
        const val ALERT_SOUNDS = "timeit.settings.alert_sounds.v1"
        const val START_BEEPS = "timeit.settings.start_beeps.v1"
        const val END_BEEPS = "timeit.settings.end_beeps.v1"
        const val LOWER_MUSIC = "timeit.settings.lower_music.v1"
        const val VIBRATE = "timeit.settings.vibrate.v1"
        const val DELETE_WITHOUT_CONFIRM = "timeit.settings.delete_without_confirm.v1"
        const val SKIP_LAST_REST = "timeit.settings.skip_last_rest.v1"
        const val KEEP_SCREEN_ON = "timeit.settings.keep_screen_on.v1"
        const val START_TONE = "timeit.settings.start_tone.v1"
        const val END_TONE = "timeit.settings.end_tone.v1"
        const val CONFIRM_TONE = "timeit.settings.confirm_tone.v1"
        const val FINISH_TONE = "timeit.settings.finish_tone.v1"
    }
}
