import SwiftUI
import TimeItCore
import TimeItDS

struct SettingsView: View {
    @Environment(\.timeIt) private var colors
    @EnvironmentObject private var app: AppModel
    let onBack: () -> Void
    let onGuide: () -> Void

    var body: some View {
        let s = app.settings
        let repo = app.settingsRepo
        let tones = IosBridgeKt.alertTones()
        VStack(spacing: 0) {
            TimeItScreenBar(title: "Settings", onBack: onBack) {}
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    SectionLabel("Appearance")
                    Spacer().frame(height: 8)
                    TimeItText(text: "Theme", style: TimeItTextStyles.sheetTitle, color: colors.fg)
                    Spacer().frame(height: 4)
                    TimeItText(
                        text: "Light and Dark are set here. TimeIt does not follow the system theme.",
                        style: TimeItTextStyles.subtitle, color: colors.mute
                    )
                    Spacer().frame(height: 12)
                    TimeItSegmented(
                        segments: [
                            TimeItSegment(value: AppAppearance.light, label: "Light", icon: .lightMode),
                            TimeItSegment(value: AppAppearance.dark, label: "Dark", icon: .darkMode),
                        ],
                        selected: s.appearance,
                        onSelect: { repo.setAppearance(value: $0) }
                    )
                    Spacer().frame(height: 28)
                    SectionLabel("Sound")
                    Spacer().frame(height: 4)
                    SwitchRow(
                        title: "Lower music during workout",
                        subtitle: "Other audio, especially music, stays quieter the whole time a workout is running",
                        value: s.lowerMusicDuringWorkout
                    ) { repo.setLowerMusicDuringWorkout(value: $0) }
                    SwitchRow(
                        title: "Alert sounds",
                        subtitle: "Start beeps, end beeps, confirm, and workout complete",
                        value: s.alertSounds
                    ) { repo.setAlertSounds(value: $0) }
                    Spacer().frame(height: 8)
                    TimeItSlider(
                        title: "Start beeps",
                        subtitle: "One beep per second at the start of each phase",
                        value: Int(s.startBeepCount), min: 0, max: 5, enabled: s.alertSounds,
                        onChange: { repo.setStartBeepCount(value: Int32($0)) }
                    )
                    Spacer().frame(height: 4)
                    ToneDropdown(
                        title: "Start sound", subtitle: "Short soft “do” at the start of each phase",
                        value: s.startTone, tones: tones, enabled: s.alertSounds
                    ) {
                        repo.setStartTone(value: $0)
                        app.previewCues.playTone(tone: $0, emphasis: false, volume: 0.55)
                    }
                    Spacer().frame(height: 12)
                    TimeItSlider(
                        title: "End beeps",
                        subtitle: "How many short “do”s leading into the end of each phase",
                        value: Int(s.endBeepCount), min: 0, max: 5, enabled: s.alertSounds,
                        onChange: { repo.setEndBeepCount(value: Int32($0)) }
                    )
                    Spacer().frame(height: 4)
                    ToneDropdown(
                        title: "End sound", subtitle: "Short soft “do” for the end-of-phase train",
                        value: s.endTone, tones: tones, enabled: s.alertSounds
                    ) {
                        repo.setEndTone(value: $0)
                        app.previewCues.playTone(tone: $0, emphasis: false, volume: 0.55)
                    }
                    Spacer().frame(height: 12)
                    ToneDropdown(
                        title: "Confirm sound", subtitle: "“DOOOO” after start beeps and after end beeps each phase",
                        value: s.confirmTone, tones: tones, enabled: s.alertSounds
                    ) {
                        repo.setConfirmTone(value: $0)
                        app.previewCues.playTone(tone: $0, emphasis: true, volume: 1.0)
                    }
                    Spacer().frame(height: 12)
                    ToneDropdown(
                        title: "Finish sound", subtitle: "Final cue after the last phase confirm (all rounds done)",
                        value: s.finishTone, tones: tones, enabled: s.alertSounds
                    ) {
                        repo.setFinishTone(value: $0)
                        app.previewCues.playTone(tone: $0, emphasis: true, volume: 1.0)
                    }
                    Spacer().frame(height: 8)
                    SwitchRow(
                        title: "Vibrate on alert",
                        subtitle: "Haptic pulse with start beeps, end beeps, confirm, and complete",
                        value: s.vibrateOnAlert
                    ) { repo.setVibrateOnAlert(value: $0) }
                    Spacer().frame(height: 28)
                    SectionLabel("Timers")
                    Spacer().frame(height: 4)
                    SwitchRow(
                        title: "Keep screen on",
                        subtitle: "While a workout is running or paused, don’t let the phone sleep",
                        value: s.keepScreenOnDuringWorkout
                    ) { repo.setKeepScreenOnDuringWorkout(value: $0) }
                    SwitchRow(
                        title: "Skip last rest",
                        subtitle: "End the workout after the last work — omit a trailing rest",
                        value: s.skipLastRest
                    ) { repo.setSkipLastRest(value: $0) }
                    SwitchRow(
                        title: "Delete without confirmation",
                        subtitle: "Remove a timer immediately — skip the Delete timer? dialog",
                        value: s.deleteWithoutConfirmation
                    ) { repo.setDeleteWithoutConfirmation(value: $0) }
                    Spacer().frame(height: 28)
                    SectionLabel("About")
                    Spacer().frame(height: 8)
                    AboutCard(dark: s.appearance == AppAppearance.dark, onGuide: onGuide)
                    Spacer().frame(height: 24)
                }
                .padding(EdgeInsets(top: 8, leading: 16, bottom: 0, trailing: 16))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.bg.ignoresSafeArea())
    }
}

private struct SectionLabel: View {
    @Environment(\.timeIt) private var colors
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        TimeItText(text: text, style: TimeItTextStyles.section, color: colors.fg)
    }
}

private struct SwitchRow: View {
    let title: String
    let subtitle: String
    let value: Bool
    let onChange: (Bool) -> Void

    var body: some View {
        TimeItListRow(title: title, subtitle: subtitle, onClick: { onChange(!value) }) {
            TimeItSwitch(value: value, onChange: onChange)
        }
    }
}

private struct ToneDropdown: View {
    let title: String
    let subtitle: String
    let value: AlertTone
    let tones: [AlertTone]
    let enabled: Bool
    let onChange: (AlertTone) -> Void

    var body: some View {
        TimeItDropdown(
            title: title, subtitle: subtitle, value: value, items: tones,
            itemLabel: { $0.label }, enabled: enabled, onChange: onChange
        )
    }
}

private struct AboutCard: View {
    @Environment(\.timeIt) private var colors
    let dark: Bool
    let onGuide: () -> Void

    private var version: String? {
        let raw = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        return raw?.components(separatedBy: "-").first
    }

    var body: some View {
        TimeItCard(padding: EdgeInsets(top: 16, leading: 16, bottom: 12, trailing: 16)) {
            VStack(alignment: .leading, spacing: 0) {
                Image(dark ? "TimeItWordmarkDark" : "TimeItWordmarkLight")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 36, alignment: .leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel("TimeIt")
                Spacer().frame(height: 12)
                TimeItText(
                    text: (version ?? "").isEmpty ? "Workout interval timer" : "Workout interval timer · v\(version ?? "")",
                    style: TimeItTextStyles.subtitle, color: colors.mute
                )
                Spacer().frame(height: 4)
                TimeItText(
                    text: "Simple and advanced rounds — create and delete your own timers.",
                    style: TimeItTextStyles.subtitle, color: colors.mute
                )
                Spacer().frame(height: 8)
                TimeItButton(label: "User guide", variant: .text, compact: true, icon: .guide, action: onGuide)
            }
        }
    }
}
