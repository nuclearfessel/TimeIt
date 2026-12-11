package com.nuclearfessel.timeit

import android.app.Application
import android.content.Context
import android.content.SharedPreferences
import com.nuclearfessel.timeit.audio.AndroidCueOutput
import com.nuclearfessel.timeit.core.KeyValueStore
import com.nuclearfessel.timeit.core.SettingsRepository
import com.nuclearfessel.timeit.core.TimerRepository

/**
 * Reads and writes the same SharedPreferences file and keys the Flutter app
 * used (`FlutterSharedPreferences`, keys prefixed `flutter.`), so a native
 * build installed over the Flutter one finds the user's timers and settings.
 * Flutter stores ints as longs.
 */
class FlutterCompatKeyValueStore(context: Context) : KeyValueStore {
    private val prefs: SharedPreferences =
        context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

    private fun k(key: String) = "flutter.$key"

    override fun getString(key: String): String? =
        if (prefs.contains(k(key))) prefs.getString(k(key), null) else null

    override fun getBoolean(key: String): Boolean? =
        if (prefs.contains(k(key))) prefs.getBoolean(k(key), false) else null

    override fun getInt(key: String): Int? =
        if (prefs.contains(k(key))) prefs.getLong(k(key), 0L).toInt() else null

    override fun putString(key: String, value: String) {
        prefs.edit().putString(k(key), value).apply()
    }

    override fun putBoolean(key: String, value: Boolean) {
        prefs.edit().putBoolean(k(key), value).apply()
    }

    override fun putInt(key: String, value: Int) {
        prefs.edit().putLong(k(key), value.toLong()).apply()
    }
}

class TimeItApplication : Application() {
    /** Draft being edited by the editor screen. Held here so it survives screen recreation. */
    var editorDraft: com.nuclearfessel.timeit.core.EditorDraft? = null
    lateinit var settings: SettingsRepository
        private set
    lateinit var timers: TimerRepository
        private set
    /** Plays tone previews from Settings. */
    lateinit var previewCues: AndroidCueOutput
        private set

    override fun onCreate() {
        super.onCreate()
        val store = FlutterCompatKeyValueStore(this)
        settings = SettingsRepository(store).apply { load() }
        timers = TimerRepository(store).apply { load() }
        previewCues = AndroidCueOutput(this)
    }
}
