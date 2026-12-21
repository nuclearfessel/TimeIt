import SwiftUI
import TimeItCore
import TimeItDS
import UIKit

/// Run screen: phase-colored field, big digits, up-next strip and controls.
struct RunView: View {
    @Environment(\.timeIt) private var colors
    @EnvironmentObject private var app: AppModel
    @StateObject private var model: RunModel
    let timer: WorkoutTimer
    let onClose: () -> Void

    init(timer: WorkoutTimer, app: AppModel, onClose: @escaping () -> Void) {
        self.timer = timer
        self.onClose = onClose
        _model = StateObject(wrappedValue: RunModel(timer: timer, app: app))
    }

    private var state: EngineState { model.state }
    private var finished: Bool { state.status == EngineStatus.finished }

    private var background: Color {
        if finished { return colors.phaseComplete }
        guard let phase = state.phase else { return colors.bg }
        if phase == PhaseType.standby { return colors.phaseStandby }
        if phase == PhaseType.work { return colors.phaseWork }
        return colors.phaseRest
    }

    private var keepAwake: Bool {
        app.settings.keepScreenOnDuringWorkout &&
            (state.status == EngineStatus.running || state.status == EngineStatus.paused)
    }

    var body: some View {
        let onBg = colors.onChrome
        let hasNext = !finished && state.index + 1 < state.totalSteps
        VStack(spacing: 0) {
            TimerPane(
                title: timer.name,
                phaseLabel: finished ? "Done" : (state.phase?.label.uppercased() ?? ""),
                digits: FormatKt.formatDuration(totalSeconds: Int32(state.remainingMs / 1000)),
                progress: finished ? 1 : state.phaseProgress,
                stepSummary: finished
                    ? "Workout complete"
                    : "Step \(state.index + 1) of \(state.totalSteps) · "
                        + "\(FormatKt.formatDuration(totalSeconds: Int32(state.totalRemainingMs / 1000))) left",
                showProgress: !finished,
                onClose: onClose,
                onBg: onBg
            )
            Spacer().frame(height: TimeItSemantic.spaceInsetSm)
            UpNext(next: hasNext ? model.nextStep() : nil, onBg: onBg)
            Spacer().frame(height: TimeItSemantic.spaceInsetSm)
            Controls(
                status: state.status,
                onReset: { model.engine.stop() },
                onPrimary: {
                    if finished {
                        model.engine.stop()
                        model.engine.start()
                    } else {
                        model.engine.toggle()
                    }
                },
                onSkip: finished ? nil : { model.engine.skip() }
            )
        }
        .padding(EdgeInsets(
            top: TimeItPrimitive.space2,
            leading: TimeItSemantic.spaceInsetSm,
            bottom: TimeItSemantic.spaceInsetSm,
            trailing: TimeItSemantic.spaceInsetSm
        ))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(background.ignoresSafeArea())
        .preferredColorScheme(.dark) // light status bar over the phase color
        .onChange(of: keepAwake) { UIApplication.shared.isIdleTimerDisabled = $0 }
        .onChange(of: app.settings.lowerMusicDuringWorkout) { _ in model.cuesSettingsChanged() }
        .onChange(of: app.settings.hasAudibleBeeps) { _ in model.cuesSettingsChanged() }
        .onChange(of: announcement) { message in
            if let message { UIAccessibility.post(notification: .announcement, argument: message) }
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            model.shutDown()
        }
    }

    /// Spoken status for screen readers on every phase / status change.
    private var announcement: String? {
        if state.status == EngineStatus.finished { return "Workout complete" }
        if state.status == EngineStatus.idle { return nil }
        return "\(state.phase?.label ?? "Phase"), \(state.remainingMs / 1000) seconds"
    }
}

private struct TimerPane: View {
    let title: String
    let phaseLabel: String
    let digits: String
    let progress: Double
    let stepSummary: String
    let showProgress: Bool
    let onClose: () -> Void
    let onBg: Color

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                TimeItIconButton(icon: .close, label: "Close", color: onBg, action: onClose)
                TimeItText(
                    text: title, style: TimeItTextStyles.runMeta, color: onBg.opacity(0.9), alignment: .center
                )
                .lineLimit(1)
                .frame(maxWidth: .infinity)
                Spacer().frame(width: 48)
            }
            GeometryReader { geo in
                let digitSize = min(max(geo.size.width / 3.8, 40), 96)
                let tight = geo.size.height < 220
                let gap: CGFloat = tight ? 6 : 12
                let inner = geo.size.width - 16
                ScaleToFit(available: geo.size) {
                    VStack(spacing: 0) {
                        TimeItText(
                            text: phaseLabel,
                            style: tight ? TimeItTextStyles.phaseLabelTight : TimeItTextStyles.phaseLabel,
                            color: onBg.opacity(0.92)
                        )
                        Spacer().frame(height: gap)
                        TimeItText(
                            text: digits,
                            style: tight ? TimeItTextStyles.digitsSm : TimeItTextStyles.digits,
                            color: onBg, alignment: .center, size: digitSize
                        )
                        .lineLimit(1)
                        Spacer().frame(height: tight ? 8 : 16)
                        if showProgress {
                            TimeItRunProgress(value: progress).frame(width: inner)
                        }
                        Spacer().frame(height: gap)
                        TimeItText(
                            text: stepSummary, style: TimeItTextStyles.runMeta,
                            color: onBg.opacity(0.85), alignment: .center
                        )
                    }
                    .frame(maxWidth: inner)
                }
            }
        }
    }
}

/// Flutter `FittedBox(fit: scaleDown)`: measures the content at its natural
/// size, then scales it down uniformly to fit, centered.
private struct ScaleToFit<Content: View>: View {
    let available: CGSize
    @ViewBuilder var content: () -> Content
    @State private var natural: CGSize = .zero

    var body: some View {
        let scale: CGFloat = natural.width > 0 && natural.height > 0
            ? min(1, available.width / natural.width, available.height / natural.height)
            : 1
        // Measure with onAppear/onChange (not a preference) and never hide the content:
        // if measuring fails it simply shows at natural size instead of vanishing.
        content()
            .fixedSize()
            .background(
                GeometryReader { g in
                    Color.clear
                        .onAppear { natural = g.size }
                        .onChange(of: g.size) { natural = $0 }
                }
            )
            .scaleEffect(scale)
            .frame(width: available.width, height: available.height)
    }
}

private struct UpNext: View {
    @Environment(\.timeIt) private var colors
    let next: IntervalStep?
    let onBg: Color

    var body: some View {
        let text = next.map {
            "Up next: \($0.type.label) · \(FormatKt.formatSeconds(seconds: $0.seconds))"
        } ?? "Up next: "
        TimeItText(
            text: text, style: TimeItTextStyles.runMeta,
            color: onBg.opacity(next == nil ? 0 : 0.9), alignment: .center
        )
        .padding(.horizontal, TimeItSemantic.spaceInsetSm)
        .padding(.vertical, TimeItSemantic.spaceInsetSm)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: timeItControlRadius, style: .continuous)
                .fill(next == nil ? Color.clear : colors.onChromeInk.opacity(0.18))
        )
    }
}

private struct Controls: View {
    let status: EngineStatus
    let onReset: () -> Void
    let onPrimary: () -> Void
    let onSkip: (() -> Void)?

    private var label: String {
        if status == EngineStatus.finished { return "Restart" }
        if status == EngineStatus.running { return "Pause" }
        if status == EngineStatus.paused { return "Resume" }
        return "Start"
    }

    var body: some View {
        let h = TimeItComponent.onChromeHeightWide
        let gap = TimeItComponent.onChromeGapWide
        // Reset : Start : Skip = 1 : 2 : 1.
        GeometryReader { geo in
            let unit = (geo.size.width - gap * 2) / 4
            HStack(spacing: gap) {
                TimeItOnChromeButton(label: "Reset", variant: .outlined, height: h, action: onReset)
                    .frame(width: unit)
                TimeItOnChromeButton(label: label, height: h, action: onPrimary)
                    .frame(width: unit * 2)
                TimeItOnChromeButton(label: "Skip", variant: .outlined, height: h, action: onSkip)
                    .frame(width: unit)
            }
        }
        .frame(height: h)
    }
}
