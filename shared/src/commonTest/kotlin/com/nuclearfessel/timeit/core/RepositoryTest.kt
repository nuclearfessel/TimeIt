package com.nuclearfessel.timeit.core

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class RepositoryTest {
    @Test
    fun upsertReplacesTheSameIdAndListsUniqueIds() {
        val repo = TimerRepository(MemoryKeyValueStore()).apply { load() }
        val t1 = WorkoutTimer.newSimple().copy(name = "A")
        val t2 = WorkoutTimer(
            id = t1.id,
            name = "A-replaced",
            kind = TimerKind.Simple,
            simpleSteps = listOf(IntervalStep(PhaseType.Work, 10)),
        )
        repo.upsert(t1)
        repo.upsert(t2)
        assertEquals(1, repo.timers.value.size)
        assertEquals("A-replaced", repo.timers.value.single().name)
        repo.upsert(WorkoutTimer.newSimple().copy(name = "B"))
        assertEquals(repo.timers.value.size, repo.timers.value.map { it.id }.toSet().size)
    }

    @Test
    fun keepsTheUserOrder() {
        val kv = MemoryKeyValueStore()
        val repo = TimerRepository(kv).apply { load() }
        val a = WorkoutTimer.newSimple().copy(name = "A")
        val b = WorkoutTimer.newSimple().copy(name = "B")
        val c = WorkoutTimer.newSimple().copy(name = "C")
        repo.upsert(a); repo.upsert(b); repo.upsert(c)
        fun names() = repo.timers.value.map { it.name }
        assertEquals(listOf("C", "B", "A"), names()) // newest on top

        repo.upsert(a.copy(name = "A2")) // editing keeps the place
        assertEquals(listOf("C", "B", "A2"), names())

        repo.reorder(0, 2) // drag C to the bottom
        assertEquals(listOf("B", "A2", "C"), names())

        repo.insertAfter(repo.timers.value.first().id, b.duplicate()) // duplicate lands below
        assertEquals(listOf("B", "B copy", "A2", "C"), names())

        val reloaded = TimerRepository(kv).apply { load() } // order survives a reload
        assertEquals(names(), reloaded.timers.value.map { it.name })
    }

    @Test
    fun firstLoadSortsByLastEditedOnceThenKeepsOrder() {
        // Data written by the Flutter app before manual ordering existed.
        val older = WorkoutTimer.newSimple().copy(name = "Older", updatedAt = parseInstant("2026-01-01T00:00:00.000")!!)
        val newer = WorkoutTimer.newSimple().copy(name = "Newer", updatedAt = parseInstant("2026-06-01T00:00:00.000")!!)
        val kv = MemoryKeyValueStore()
        kv.putString(
            TimerRepository.KEY,
            kotlinx.serialization.json.JsonArray(listOf(older.toJson(), newer.toJson())).toString(),
        )
        val repo = TimerRepository(kv).apply { load() }
        assertEquals(listOf("Newer", "Older"), repo.timers.value.map { it.name })
        assertEquals(true, kv.getBoolean(TimerRepository.MANUAL_ORDER_KEY))

        repo.reorder(0, 1)
        val again = TimerRepository(kv).apply { load() }
        assertEquals(listOf("Older", "Newer"), again.timers.value.map { it.name })
    }

    @Test
    fun deleteRemovesAndPersists() {
        val kv = MemoryKeyValueStore()
        val repo = TimerRepository(kv).apply { load() }
        val a = WorkoutTimer.newSimple()
        repo.upsert(a)
        repo.delete(a.id)
        assertTrue(TimerRepository(kv).apply { load() }.timers.value.isEmpty())
    }

    @Test
    fun settingsPersistTonesAndPrefs() {
        val kv = MemoryKeyValueStore()
        val settings = SettingsRepository(kv).apply { load() }
        assertTrue(settings.current.skipLastRest)
        assertFalse(settings.current.deleteWithoutConfirmation)
        assertEquals(AlertTone.Pip, settings.current.startTone)
        assertEquals(AlertTone.Blip, settings.current.endTone)
        assertEquals(AlertTone.Chirp, settings.current.confirmTone)
        assertEquals(AlertTone.Chime, settings.current.finishTone)
        assertEquals(AppAppearance.Dark, settings.current.appearance)

        settings.setStartTone(AlertTone.Buzz)
        settings.setEndTone(AlertTone.Chirp)
        settings.setConfirmTone(AlertTone.Pulse)
        settings.setFinishTone(AlertTone.Pulse)
        settings.setSkipLastRest(false)
        settings.setDeleteWithoutConfirmation(true)
        settings.setVibrateOnAlert(true)
        settings.setStartBeepCount(4)
        settings.setEndBeepCount(9) // clamps to 5
        settings.setAppearance(AppAppearance.Light)

        val again = SettingsRepository(kv).apply { load() }.current
        assertEquals(AlertTone.Buzz, again.startTone)
        assertEquals(AlertTone.Chirp, again.endTone)
        assertEquals(AlertTone.Pulse, again.confirmTone)
        assertEquals(AlertTone.Pulse, again.finishTone)
        assertFalse(again.skipLastRest)
        assertTrue(again.deleteWithoutConfirmation)
        assertTrue(again.vibrateOnAlert)
        assertEquals(4, again.startBeepCount)
        assertEquals(5, again.endBeepCount)
        assertEquals(AppAppearance.Light, again.appearance)
    }
}
