package com.nuclearfessel.timeit.core

// The in-app user guide, as data. Ported from app/lib/screens/guide_screen.dart so
// the Android and iOS guides show the same words in the same order.

enum class GuideKind { Body, Subhead, Bullets, Numbered, Bullet, PhaseBullet, Shot, Link, MiniStrip, Legend, Space }

class GuideBlock(
    val kind: GuideKind,
    val text: String = "",
    val detail: String = "",
    val items: List<String> = emptyList(),
    val phase: PhaseType? = null,
    val height: Int = 0,
    /** Screenshot name without theme suffix or extension, e.g. `01-home`. */
    val asset: String = "",
    val themed: Boolean = false,
    val wide: Boolean = false,
    val url: String = "",
)

class GuideSection(
    val id: String,
    /** Small colored label above the title (Standby / Work / Rest). */
    val phaseLabel: String,
    val phase: PhaseType,
    val title: String,
    val blocks: List<GuideBlock>,
)

class GuideJump(val id: String, val label: String)

private class SectionBuilder {
    val blocks = mutableListOf<GuideBlock>()
    fun body(text: String) = blocks.add(GuideBlock(GuideKind.Body, text = text))
    fun subhead(text: String) = blocks.add(GuideBlock(GuideKind.Subhead, text = text))
    fun bullets(vararg items: String) = blocks.add(GuideBlock(GuideKind.Bullets, items = items.toList()))
    fun numbered(vararg items: String) = blocks.add(GuideBlock(GuideKind.Numbered, items = items.toList()))
    fun bullet(lead: String, detail: String) = blocks.add(GuideBlock(GuideKind.Bullet, text = lead, detail = detail))
    fun phaseBullet(phase: PhaseType, label: String, detail: String) =
        blocks.add(GuideBlock(GuideKind.PhaseBullet, text = label, detail = detail, phase = phase))
    fun shot(asset: String, caption: String, themed: Boolean = false, wide: Boolean = false) =
        blocks.add(GuideBlock(GuideKind.Shot, text = caption, asset = asset, themed = themed, wide = wide))
    fun link(label: String, url: String) = blocks.add(GuideBlock(GuideKind.Link, text = label, url = url))
    fun miniStrip() = blocks.add(GuideBlock(GuideKind.MiniStrip))
    fun space(height: Int) = blocks.add(GuideBlock(GuideKind.Space, height = height))
}

private fun section(
    id: String,
    phaseLabel: String,
    phase: PhaseType,
    title: String,
    build: SectionBuilder.() -> Unit,
): GuideSection = GuideSection(id, phaseLabel, phase, title, SectionBuilder().apply(build).blocks)

object GuideContent {
    const val TITLE = "Using TimeIt"
    const val INTRO =
        "Create your own workout timers — simple rounds or advanced rounds with their own phase " +
            "stacks — and run them with full-screen phase colors and alert sounds."

    val jumps: List<GuideJump> = listOf(
        GuideJump("start", "Start"),
        GuideJump("simple", "Simple"),
        GuideJump("advanced", "Advanced"),
        GuideJump("run", "Run"),
        GuideJump("sounds", "Sounds"),
        GuideJump("settings", "Settings"),
        GuideJump("install", "Install"),
    )

    val sections: List<GuideSection> = listOf(
        section("start", "Standby", PhaseType.Standby, "Get started") {
            numbered(
                "Open TimeIt. Your saved timers appear on the home screen.",
                "If the list is empty, create a simple or advanced timer — the empty home shows both actions with equal weight.",
                "Tap a timer to run it. Use the More (⋮) button on a timer for its menu, or long-press the timer.",
                "Drag a timer by its handle (≡, left side) to rearrange your list.",
            )
            space(12)
            body("TimeIt does not ship pre-built exercises. You create and delete your own timers and sets.")
            space(16)
            shot("01-home", "Home lists your timers. Tap one to run it; drag the handle to reorder.", themed = true)
            space(14)
            subhead("Timer menu")
            body("Press the More (⋮) button on a timer, or long-press the timer, to open a menu right on top of it:")
            space(10)
            bullets(
                "Edit timer — open the editor",
                "Rename timer — change just the name (a blank name keeps the old one)",
                "Duplicate timer — make a copy named “… copy”, placed directly under the original",
                "Delete timer — remove it (asks first unless Delete without confirmation is on)",
            )
            space(16)
            shot("09-home-menu", "The timer menu — Edit, Rename, Duplicate, Delete.", themed = true)
            space(14)
            subhead("Rearranging timers")
            body(
                "Press and drag the handle on the left of a timer to move it up or down. Your order is saved and " +
                    "kept: new timers are added at the top, editing a timer leaves it where it is, and a duplicate " +
                    "lands under its original.",
            )
        },
        section("simple", "Work", PhaseType.Work, "Simple timers") {
            body("A simple timer is the classic interval shape:")
            space(10)
            phaseBullet(PhaseType.Standby, "Standby", " — optional get-ready time before the first work bout")
            phaseBullet(PhaseType.Work, "Work", " — effort interval")
            phaseBullet(PhaseType.Rest, "Rest", " — recovery between rounds")
            bullet("Rounds", " — how many work bouts to run")
            space(12)
            body(
                "Build the phase stack (standby / work / rest), then set Rounds with − / + or by tapping the value " +
                    "for a short scroll wheel (1–99). You can also type a number with the normal keyboard in that " +
                    "sheet. Tap a phase duration for a minutes + seconds wheel (up to 99 min and 60 sec), with an " +
                    "optional “type total seconds” field. By default a trailing rest after the last work is omitted " +
                    "(Skip last rest in Settings). Save with a name you will recognize later.",
            )
            space(12)
            body(
                "New phases start with sensible defaults: Standby 10 s, Work 30 s and Rest 30 s. Change any of " +
                    "them with the duration wheel. A new simple timer starts with that stack and 8 rounds.",
            )
            space(16)
            shot("05-editor-simple", "Simple editor — grouped phases, Add phase chips, and rounds −/+.", themed = true)
        },
        section("advanced", "Rest", PhaseType.Rest, "Advanced timers") {
            body("Advanced mode is a list of rounds. Each round has its own phase stack:")
            space(10)
            bullets(
                "Add rounds with the Add round button at the bottom right (the same floating button spot as New timer on Home); each round can differ from the others",
                "Set Times (1–99) so that round’s stack runs that many times before the next round",
                "Inside a round, use Add phase chips (Standby / Work / Rest)",
                "Set each phase duration with the same min/sec wheels (or typed total seconds)",
                "Drag to reorder phases within a round",
                "Tap a round’s name to rename it (empty name falls back to Round 1, 2, 3…)",
                "Drag rounds up or down to reorder them — untitled rounds renumber automatically",
                "Duplicate or delete a round; rounds run in order from first to last",
            )
            space(12)
            body(
                "New rounds and phases use the same defaults as simple timers (Standby 10 s, Work 30 s, Rest 30 s); " +
                    "a new advanced timer starts with three rounds.",
            )
            space(12)
            body(
                "Delete any phase you do not need. Keep at least one phase with a duration greater than zero across " +
                    "your rounds.",
            )
            space(12)
            body(
                "Example: Round 1 might be a short standby once; Round 2 work → rest with Times set to 2; Round 3 a " +
                    "different standby/work/rest stack. Same idea as Simple’s rounds, but each round can have a " +
                    "different stack and its own repeat count.",
            )
            space(14)
            miniStrip()
            space(16)
            shot(
                "06-editor-advanced",
                "Advanced editor — rounds with Times, Add phase chips, and the Add round button.",
                themed = true,
            )
        },
        section("run", "Work", PhaseType.Work, "Running a workout") {
            numbered(
                "Open a timer from home.",
                "Tap Start. The screen fills with the current phase color.",
                "Use Pause / Resume, Skip to jump ahead, or Reset to return to the first phase.",
                "When the sequence finishes, the screen shows Done and you can restart.",
            )
            space(12)
            body(
                "In both portrait and landscape, the run screen puts large digits on top, then what’s up next and " +
                    "Start / Pause / Skip / Reset underneath. There is no phase stack list on the run screen.",
            )
            space(12)
            body(
                "In the editors, if phases or rounds run past the viewport, drag toward the top or bottom edge to " +
                    "scroll while reordering.",
            )
            space(16)
            shot("02-run-portrait", "Portrait run screen.")
            space(16)
            shot(
                "08-run-landscape",
                "Landscape — same vertical layout as portrait: timer, then up next and controls.",
                wide = true,
            )
        },
        section("sounds", "Standby", PhaseType.Standby, "Sounds") {
            body("By default TimeIt plays:")
            space(10)
            bullets(
                "Start of each phase — soft “do” beeps (0–5), then a louder longer confirm (do do do DOOOO)",
                "End of each phase — the same pattern with end beeps + confirm",
                "All rounds done — after the last phase confirm, a separate finish sound",
            )
            space(12)
            body(
                "Each cue uses one of six tones: Blip, Pip, Chime, Buzz, Chirp, or Pulse. Start/end use the short " +
                    "soft take; confirm/finish use a longer, higher-intensity take. Pick tones in Settings; changing " +
                    "a dropdown plays a preview at that cue’s intensity. Turn Alert sounds off to silence them. " +
                    "Vibrate on alert adds a haptic pulse on the same cues and still works if alert sounds are off. " +
                    "Lower music during workout is for other audio, especially music — that stays quieter the whole " +
                    "time a workout is running (pause/stop restores full volume); leave it off and music/podcasts " +
                    "stay at full volume.",
            )
        },
        section("settings", "Rest", PhaseType.Rest, "Settings") {
            body("Open Settings from the gear on the home screen.")
            space(14)
            subhead("Appearance")
            body(
                "Choose Light or Dark. TimeIt does not follow the system theme — the choice is yours and stays " +
                    "until you change it.",
            )
            space(16)
            shot("04-settings", "Settings — appearance, sound tones, and timer preferences.", themed = true)
            space(14)
            subhead("Sound")
            bullets(
                "Lower music during workout — for other audio, especially music, that is quieter while a workout is running; off keeps full volume",
                "Alert sounds — master on/off for start, end, confirm, and finish cues",
                "Start beeps — count 0–5, plus Start sound dropdown (six tones)",
                "End beeps — count 0–5, plus End sound dropdown",
                "Confirm sound — louder, longer cue after the beep train",
                "Finish sound — louder, longer cue when the workout completes",
                "Vibrate on alert — haptic pulse with start / end / confirm / finish cues",
            )
            space(14)
            subhead("Timers")
            bullets(
                "Keep screen on — while a workout is running or paused, don’t let the phone sleep (off by default)",
                "Skip last rest — end after the last work; omit a trailing rest (on by default)",
                "Delete without confirmation — Delete timer in the timer menu removes a timer immediately, without asking",
            )
            space(14)
            subhead("About")
            body("The About card shows the TimeIt wordmark and version. Tap User guide to open this guide in the app.")
        },
        section("install", "Work", PhaseType.Work, "Install") {
            body(
                "Android release builds are on GitHub Releases (.apk for direct install, .aab for Play upload), " +
                    "named TimeIt-IntervalTimer-<version>.apk / .aab.",
            )
            space(4)
            link("Open GitHub Releases", "https://github.com/nuclearfessel/TimeIt/releases")
            space(12)
            body(
                "iOS builds go to TestFlight via GitHub Actions when a release is published (App Store Connect). " +
                    "Apple still processes each build after upload.",
            )
            space(12)
            body(
                "Install or update: on both Android and iOS, installing TimeIt checks whether the app is already " +
                    "on the device. If it is, the package updates in place (same app id, data kept). If it is not, " +
                    "it installs fresh. From this repo, run scripts/install-device.ps1 (Windows) or " +
                    "scripts/install-device.sh (macOS/Linux) with a connected device — the script detects the " +
                    "existing install and chooses update vs install automatically.",
            )
            space(12)
            body("Source and issue tracking live in the TimeIt repository.")
            space(4)
            link("Open TimeIt on GitHub", "https://github.com/nuclearfessel/TimeIt")
        },
    )
}
