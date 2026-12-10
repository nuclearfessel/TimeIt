import SwiftUI
import TimeItCore
import TimeItDS

struct HomeView: View {
    @Environment(\.timeIt) private var colors
    @EnvironmentObject private var app: AppModel
    let onRun: (WorkoutTimer) -> Void

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                TimeItAppBar {
                    TimeItBrandTitle()
                } actions: {
                    TimeItIconButton(icon: .settings, label: "Settings", fill: 1) {
                        // Settings screen: not built yet.
                    }
                }
                if app.timers.isEmpty {
                    EmptyState()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(app.timers, id: \.id) { timer in
                                TimerCard(timer: timer, skipLastRest: app.settings.skipLastRest) {
                                    onRun(timer)
                                }
                            }
                        }
                        .padding(EdgeInsets(top: 8, leading: 16, bottom: 100, trailing: 16))
                    }
                }
            }
            if !app.timers.isEmpty {
                // Flutter: Scaffold FAB margin 16 + Padding(right 16, bottom 12).
                TimeItFabExtended(label: "New timer") {
                    // New timer sheet: not built yet.
                }
                .padding(.trailing, 32)
                .padding(.bottom, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.bg.ignoresSafeArea())
    }
}

private struct TimerCard: View {
    @Environment(\.timeIt) private var colors
    let timer: WorkoutTimer
    let skipLastRest: Bool
    let onTap: () -> Void

    private var summary: String {
        let total = FormatKt.formatSeconds(seconds: timer.totalSeconds(skipLastRest: skipLastRest))
        if timer.kind == TimerKind.simple {
            return "Simple · \(timer.simpleSteps.count) phases · \(timer.rounds) rounds · \(total)"
        }
        let runs = timer.advancedRounds.reduce(0) { $0 + Int($1.repeats) }
        return "Advanced · \(timer.advancedRoundCount) rounds · \(runs) runs · \(total)"
    }

    var body: some View {
        TimeItCard(
            padding: EdgeInsets(top: 14, leading: 8, bottom: 14, trailing: 8),
            onTap: onTap
        ) {
            HStack(spacing: 0) {
                // Drag handle: 40x40 container, same glyph as the editor's.
                TimeItGlyph(icon: .dragHandle, color: colors.mute)
                    .frame(width: TimeItComponent.iconButtonSize, height: TimeItComponent.iconButtonSize)
                Spacer().frame(width: 8)
                VStack(alignment: .leading, spacing: 4) {
                    TimeItText(text: timer.name, style: TimeItTextStyles.title, color: colors.fg)
                    TimeItText(text: summary, style: TimeItTextStyles.subtitle, color: colors.mute)
                }
                Spacer(minLength: 0)
                TimeItGlyph(icon: .moreVert, color: colors.fg, weight: 700)
                    .frame(width: TimeItComponent.iconButtonSize, height: TimeItComponent.iconButtonSize)
            }
        }
        .accessibilityLabel(timer.name)
    }
}

private struct EmptyState: View {
    @Environment(\.timeIt) private var colors

    var body: some View {
        VStack(spacing: 0) {
            Image("TimeItMark")
                .resizable()
                .scaledToFit()
                .frame(width: TimeItComponent.emptyMark, height: TimeItComponent.emptyMark)
                .accessibilityHidden(true)
            Spacer().frame(height: 18)
            TimeItText(
                text: "Your next routine starts here.",
                style: TimeItTextStyles.emptyHeadline, color: colors.fg, alignment: .center
            )
            Spacer().frame(height: 10)
            TimeItText(
                text: "Create a timer. Simple work/rest rounds, or advanced rounds each with their own phase stack.",
                style: TimeItTextStyles.emptyBody, color: colors.mute, alignment: .center
            )
            Spacer().frame(height: 28)
            TimeItButton(label: "Create timer", expanded: true) {}
            Spacer().frame(height: 12)
            TimeItButton(label: "Create advanced timer", variant: .outlined, expanded: true) {}
        }
        .padding(.horizontal, TimeItComponent.emptyPadX)
        .padding(.vertical, TimeItComponent.emptyPadY)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
