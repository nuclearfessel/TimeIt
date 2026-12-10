package com.nuclearfessel.timeit.core

import kotlinx.serialization.json.JsonArray
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.JsonPrimitive
import kotlinx.serialization.json.buildJsonObject
import kotlinx.serialization.json.doubleOrNull
import kotlinx.serialization.json.put
import kotlin.time.ExperimentalTime
import kotlin.time.Instant
import kotlin.uuid.ExperimentalUuidApi
import kotlin.uuid.Uuid

// Port of app/lib/models/*.dart. The JSON shape is the v1 shape the shipping
// Flutter app writes (key `timeit.workout_timers.v1`), so installs upgrade in
// place and a rollback to Flutter still reads the data.

enum class PhaseType(val label: String, val defaultSeconds: Int) {
    Standby("Standby", 10),
    Work("Work", 30),
    Rest("Rest", 30);

    /** Name stored in JSON (`standby`, `work`, `rest`). */
    val jsonName: String get() = name.lowercase()

    companion object {
        fun fromName(name: String?): PhaseType =
            entries.firstOrNull { it.jsonName == name } ?: Work
    }
}

enum class TimerKind {
    Simple,
    Advanced;

    val jsonName: String get() = name.lowercase()

    companion object {
        fun fromName(name: String?): TimerKind =
            entries.firstOrNull { it.jsonName == name } ?: Simple
    }
}

data class IntervalStep(val type: PhaseType, val seconds: Int) {
    fun toJson(): JsonObject = buildJsonObject {
        put("type", type.jsonName)
        put("seconds", seconds)
    }

    companion object {
        fun fromJson(json: JsonObject): IntervalStep = IntervalStep(
            type = PhaseType.fromName(json.string("type") ?: "work"),
            seconds = json.int("seconds") ?: 30,
        )
    }
}

/** One round in an advanced timer, with its own phase stack. */
class TimerRound(
    val id: String = newId(),
    val name: String = "",
    val steps: List<IntervalStep> = defaultStack(),
    repeats: Int = 1,
) {
    /** How many times this round's phase stack runs before the next round (1-99). */
    val repeats: Int = repeats.coerceIn(1, 99)

    fun activeSteps(): List<IntervalStep> = steps.filter { it.seconds > 0 }

    /** Custom name when set, otherwise "Round [number]". */
    fun displayName(number: Int): String {
        val trimmed = name.trim()
        return if (trimmed.isEmpty()) "Round $number" else trimmed
    }

    fun copy(
        id: String = this.id,
        name: String = this.name,
        steps: List<IntervalStep> = this.steps,
        repeats: Int = this.repeats,
    ): TimerRound = TimerRound(id, name, steps, repeats)

    fun toJson(): JsonObject = buildJsonObject {
        put("id", id)
        put("name", name)
        put("steps", JsonArray(steps.map { it.toJson() }))
        put("repeats", repeats)
    }

    companion object {
        fun defaultStack(): List<IntervalStep> = listOf(
            IntervalStep(PhaseType.Work, PhaseType.Work.defaultSeconds),
            IntervalStep(PhaseType.Rest, PhaseType.Rest.defaultSeconds),
        )

        fun fromJson(json: JsonObject): TimerRound {
            val steps = json.array("steps")?.map { IntervalStep.fromJson(it.asObject()) }
            val rawRepeats = json.int("repeats") ?: 1
            return TimerRound(
                id = json.string("id") ?: newId(),
                name = json.string("name") ?: "",
                steps = steps ?: defaultStack(),
                repeats = if (rawRepeats < 1) 1 else rawRepeats,
            )
        }
    }
}

/** A user-created interval timer (simple or advanced). */
class WorkoutTimer(
    val id: String = newId(),
    val name: String,
    val kind: TimerKind,
    val standbySeconds: Int = 10,
    val workSeconds: Int = 30,
    val restSeconds: Int = 30,
    /** Simple: how many times to run the phase stack. */
    val rounds: Int = 8,
    /** Simple: editable phase stack (standby / work / rest in any mix). */
    val simpleSteps: List<IntervalStep> = defaultSimpleSteps(standbySeconds, workSeconds, restSeconds),
    /** Advanced: each round has its own phase stack. */
    val advancedRounds: List<TimerRound> = listOf(TimerRound(steps = defaultStack())),
    val updatedAt: Instant = nowInstant(),
) {
    val advancedRoundCount: Int get() = advancedRounds.size

    val advancedPhaseCount: Int get() = advancedRounds.sumOf { it.activeSteps().size }

    /** Keep scalar fields aligned with the simple stack for home summaries. */
    fun withSimpleScalarsFromSteps(): WorkoutTimer {
        val standby = simpleSteps.firstOrNull { it.type == PhaseType.Standby }
        val work = simpleSteps.firstOrNull { it.type == PhaseType.Work }
        val rest = simpleSteps.firstOrNull { it.type == PhaseType.Rest }
        return copy(
            standbySeconds = standby?.seconds ?: 0,
            workSeconds = work?.seconds ?: 40,
            restSeconds = rest?.seconds ?: 0,
        )
    }

    /**
     * Expand into the flat run sequence used by the engine.
     *
     * When [skipLastRest] is true, trailing rest phases at the end of the
     * workout are omitted (simple last round and advanced final round alike).
     */
    fun expand(skipLastRest: Boolean = true): List<IntervalStep> {
        val out = mutableListOf<IntervalStep>()
        if (kind == TimerKind.Simple) {
            val template = simpleSteps.filter { it.seconds > 0 }
            if (template.isEmpty()) return listOf(IntervalStep(PhaseType.Work, 30))
            // Phases before the first work run once (e.g. standby). From the
            // first work onward, the stack repeats for [rounds].
            val firstWork = template.indexOfFirst { it.type == PhaseType.Work }
            val preface = if (firstWork > 0) template.subList(0, firstWork) else emptyList()
            val cycle = if (firstWork >= 0) template.subList(firstWork, template.size) else template
            out.addAll(preface)
            val count = if (rounds < 1) 1 else rounds
            repeat(count) { out.addAll(cycle) }
        } else {
            for (round in advancedRounds) {
                val stack = round.activeSteps()
                if (stack.isEmpty()) continue
                val times = if (round.repeats < 1) 1 else round.repeats.coerceIn(1, 99)
                repeat(times) { out.addAll(stack) }
            }
        }

        if (skipLastRest) {
            while (out.isNotEmpty() && out.last().type == PhaseType.Rest) {
                out.removeAt(out.lastIndex)
            }
        }

        return if (out.isEmpty()) listOf(IntervalStep(PhaseType.Work, 30)) else out.toList()
    }

    fun totalSeconds(skipLastRest: Boolean = true): Int =
        expand(skipLastRest).sumOf { it.seconds }

    fun copy(
        id: String = this.id,
        name: String = this.name,
        kind: TimerKind = this.kind,
        standbySeconds: Int = this.standbySeconds,
        workSeconds: Int = this.workSeconds,
        restSeconds: Int = this.restSeconds,
        rounds: Int = this.rounds,
        simpleSteps: List<IntervalStep> = this.simpleSteps,
        advancedRounds: List<TimerRound> = this.advancedRounds,
        updatedAt: Instant = this.updatedAt,
    ): WorkoutTimer = WorkoutTimer(
        id, name, kind, standbySeconds, workSeconds, restSeconds, rounds,
        simpleSteps, advancedRounds, updatedAt,
    )

    /** Independent copy with a new id and a "copy" name suffix. */
    fun duplicate(): WorkoutTimer = WorkoutTimer(
        name = "$name copy",
        kind = kind,
        standbySeconds = standbySeconds,
        workSeconds = workSeconds,
        restSeconds = restSeconds,
        rounds = rounds,
        simpleSteps = simpleSteps,
        advancedRounds = advancedRounds,
    )

    fun toJson(): JsonObject = buildJsonObject {
        put("id", id)
        put("name", name)
        put("kind", kind.jsonName)
        put("standbySeconds", standbySeconds)
        put("workSeconds", workSeconds)
        put("restSeconds", restSeconds)
        put("rounds", rounds)
        put("simpleSteps", JsonArray(simpleSteps.map { it.toJson() }))
        put("advancedRounds", JsonArray(advancedRounds.map { it.toJson() }))
        put("updatedAt", updatedAt.toString())
    }

    companion object {
        /** Standby, work and rest at their default durations (10 / 30 / 30). */
        fun defaultStack(standby: Boolean = true): List<IntervalStep> = buildList {
            if (standby) {
                add(IntervalStep(PhaseType.Standby, PhaseType.Standby.defaultSeconds))
            }
            add(IntervalStep(PhaseType.Work, PhaseType.Work.defaultSeconds))
            add(IntervalStep(PhaseType.Rest, PhaseType.Rest.defaultSeconds))
        }

        fun defaultSimpleSteps(
            standbySeconds: Int,
            workSeconds: Int,
            restSeconds: Int,
        ): List<IntervalStep> = buildList {
            if (standbySeconds > 0) add(IntervalStep(PhaseType.Standby, standbySeconds))
            add(
                IntervalStep(
                    PhaseType.Work,
                    if (workSeconds < 1) PhaseType.Work.defaultSeconds else workSeconds,
                ),
            )
            if (restSeconds > 0) add(IntervalStep(PhaseType.Rest, restSeconds))
        }

        fun fromJson(json: JsonObject): WorkoutTimer {
            val standby = json.int("standbySeconds") ?: 10
            val work = json.int("workSeconds") ?: 40
            val rest = json.int("restSeconds") ?: 20
            val simpleSteps = json.array("simpleSteps")?.map { IntervalStep.fromJson(it.asObject()) }
            return WorkoutTimer(
                id = json.string("id") ?: newId(),
                name = json.string("name") ?: "Timer",
                kind = TimerKind.fromName(json.string("kind") ?: "simple"),
                standbySeconds = standby,
                workSeconds = work,
                restSeconds = rest,
                rounds = json.int("rounds") ?: 8,
                simpleSteps = simpleSteps ?: defaultSimpleSteps(standby, work, rest),
                advancedRounds = parseAdvancedRounds(json)
                    ?: listOf(TimerRound(steps = defaultStack())),
                updatedAt = parseInstant(json.string("updatedAt")) ?: nowInstant(),
            )
        }

        /** Migrates legacy `steps` + `cycles` into per-round stacks. */
        private fun parseAdvancedRounds(json: JsonObject): List<TimerRound>? {
            json.array("advancedRounds")?.let { rounds ->
                return rounds.map { TimerRound.fromJson(it.asObject()) }
            }
            val steps = json.array("steps")?.map { IntervalStep.fromJson(it.asObject()) }
                ?: return null
            val cycles = json.int("cycles") ?: 1
            val count = if (cycles < 1) 1 else cycles
            return List(count) { TimerRound(steps = steps) }
        }

        fun newSimple(): WorkoutTimer = WorkoutTimer(
            name = "Simple timer",
            kind = TimerKind.Simple,
            standbySeconds = PhaseType.Standby.defaultSeconds,
            workSeconds = PhaseType.Work.defaultSeconds,
            restSeconds = PhaseType.Rest.defaultSeconds,
            rounds = 8,
            simpleSteps = defaultStack(),
        )

        fun newAdvanced(): WorkoutTimer = WorkoutTimer(
            name = "Advanced timer",
            kind = TimerKind.Advanced,
            advancedRounds = listOf(
                TimerRound(steps = defaultStack()),
                TimerRound(steps = defaultStack(standby = false)),
                TimerRound(steps = defaultStack(standby = false)),
            ),
        )
    }
}

// --- helpers -------------------------------------------------------------

@OptIn(ExperimentalUuidApi::class)
internal fun newId(): String = Uuid.random().toString()

@OptIn(ExperimentalTime::class)
internal fun nowInstant(): Instant = kotlin.time.Clock.System.now()

/**
 * Parses an ISO-8601 timestamp. The Flutter app wrote local time without an
 * offset (`2026-12-09T23:38:04.123456`); treat those as UTC. The value is only
 * used to order timers once, so a constant shift keeps the order intact.
 */
@OptIn(ExperimentalTime::class)
internal fun parseInstant(raw: String?): Instant? {
    if (raw.isNullOrBlank()) return null
    val hasZone = raw.endsWith("Z") || Regex("[+-]\\d{2}:?\\d{2}$").containsMatchIn(raw.substringAfter('T', ""))
    return try {
        Instant.parse(if (hasZone) raw else "${raw}Z")
    } catch (_: IllegalArgumentException) {
        null
    }
}

private fun JsonElement.asObject(): JsonObject = this as JsonObject

private fun JsonObject.string(key: String): String? =
    (this[key] as? JsonPrimitive)?.takeIf { it !is JsonNull && it.isString }?.content

private fun JsonObject.int(key: String): Int? =
    (this[key] as? JsonPrimitive)?.takeIf { !it.isString }?.doubleOrNull?.toInt()

private fun JsonObject.array(key: String): JsonArray? = this[key] as? JsonArray
