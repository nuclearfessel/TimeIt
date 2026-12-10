import SwiftUI
import TimeItCore
import TimeItDS

struct HomeView: View {
    @Environment(\.timeIt) private var colors
    @EnvironmentObject private var app: AppModel
    @EnvironmentObject private var overlays: Overlays
    let onRun: (WorkoutTimer) -> Void
    let onSettings: () -> Void
    let onCreate: (TimerKind) -> Void
    let onEdit: (WorkoutTimer) -> Void

    @State private var newSheet = false
    @State private var renaming: WorkoutTimer?
    @State private var deleting: WorkoutTimer?

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                TimeItAppBar {
                    TimeItBrandTitle()
                } actions: {
                    TimeItIconButton(icon: .settings, label: "Settings", fill: 1, action: onSettings)
                }
                if app.timers.isEmpty {
                    EmptyState(onCreate: onCreate)
                } else {
                    ScrollView {
                        ReorderColumn(
                            items: app.timers,
                            key: { $0.id },
                            onMove: { app.timerRepo.reorder(oldIndex: Int32($0), newIndex: Int32($1)) },
                            spacing: 10,
                            shadowRadius: 8
                        ) { timer, _, drag, _ in
                            TimerCard(
                                timer: timer, skipLastRest: app.settings.skipLastRest, drag: drag,
                                onRun: { onRun(timer) },
                                onMenu: { rect in openMenu(timer, rect) }
                            )
                        }
                        .padding(EdgeInsets(top: 8, leading: 16, bottom: 100, trailing: 16))
                    }
                }
            }
            if !app.timers.isEmpty {
                // Flutter: Scaffold FAB margin 16 + Padding(right 16, bottom 12).
                TimeItFabExtended(label: "New timer") { newSheet = true }
                    .padding(.trailing, 32)
                    .padding(.bottom, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.bg.ignoresSafeArea())
        #if DEBUG
        .onAppear { harnessOpen() }
        #endif
        .timeItSheet(isPresented: $newSheet) {
            VStack(spacing: 8) {
                TimeItSheetOption(title: "Simple timer", subtitle: "Standby, work, rest phases and rounds") {
                    newSheet = false
                    onCreate(TimerKind.simple)
                }
                TimeItSheetOption(title: "Advanced timer", subtitle: "Rounds with their own phase stacks") {
                    newSheet = false
                    onCreate(TimerKind.advanced)
                }
            }
        }
        .timeItSheet(
            isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } }),
            style: .materialDefault
        ) {
            if let timer = renaming {
                RenameSheet(
                    initialName: timer.name,
                    onCancel: { renaming = nil },
                    onSave: { raw in
                        renaming = nil
                        let name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                        // A blank name would leave an unlabelled card, so keep the old one.
                        if !name.isEmpty && name != timer.name {
                            app.timerRepo.upsert(timer: IosBridgeKt.renameTimer(timer: timer, name: name))
                        }
                    }
                )
            }
        }
        .timeItDialog(
            isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
            title: "Delete timer?",
            message: "Remove “\(deleting?.name ?? "")”?",
            confirmLabel: "Delete"
        ) {
            if let timer = deleting {
                app.timerRepo.delete(id: timer.id)
            }
            deleting = nil
        }
    }

    #if DEBUG
    /// Opens the overlay named by `-timeit-open` (CI screenshots only).
    private func harnessOpen() {
        guard let what = ScreenshotHarness.open else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            guard let timer = app.timers.first else { return }
            switch what {
            case "menu": openMenu(timer, CGRect(x: 330, y: 138, width: 40, height: 40))
            case "newtimer": newSheet = true
            case "rename": renaming = timer
            case "delete": deleting = timer
            default: break
            }
        }
    }
    #endif

    private func openMenu(_ timer: WorkoutTimer, _ rect: CGRect) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        overlays.menu = MenuState(
            ownerId: "timer-\(timer.id)",
            anchor: rect,
            below: false,
            matchWidth: nil,
            entries: [
                MenuEntry(label: "Edit timer", color: nil) { onEdit(timer) },
                MenuEntry(label: "Rename timer", color: nil) { renaming = timer },
                MenuEntry(label: "Duplicate timer", color: nil) {
                    app.timerRepo.insertAfter(afterId: timer.id, timer: timer.duplicate())
                },
                MenuEntry(label: "Delete timer", color: colors.error) { requestDelete(timer) },
            ]
        )
    }

    private func requestDelete(_ timer: WorkoutTimer) {
        if app.settings.deleteWithoutConfirmation {
            app.timerRepo.delete(id: timer.id)
        } else {
            deleting = timer
        }
    }
}

private struct RenameSheet: View {
    @Environment(\.timeIt) private var colors
    let initialName: String
    let onCancel: () -> Void
    let onSave: (String) -> Void
    @State private var text: String

    init(initialName: String, onCancel: @escaping () -> Void, onSave: @escaping (String) -> Void) {
        self.initialName = initialName
        self.onCancel = onCancel
        self.onSave = onSave
        _text = State(initialValue: initialName)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TimeItText(text: "Rename timer", style: TimeItTextStyles.header, color: colors.fg, size: 20)
            Spacer().frame(height: 12)
            TimeItTextField(
                text: $text, label: "Name", autofocus: true, selectAllOnFocus: true,
                onSubmit: { onSave(text) }
            )
            Spacer().frame(height: 16)
            HStack(spacing: 12) {
                TimeItButton(label: "Cancel", variant: .outlined, expanded: true, action: onCancel)
                TimeItButton(label: "Save", expanded: true) { onSave(text) }
            }
        }
        .padding(EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16))
    }
}

private struct TimerCard: View {
    @Environment(\.timeIt) private var colors
    let timer: WorkoutTimer
    let skipLastRest: Bool
    let drag: ReorderDrag
    let onRun: () -> Void
    let onMenu: (CGRect) -> Void

    @State private var moreFrame: CGRect = .zero
    @State private var cardFrame: CGRect = .zero
    @State private var touch: CGPoint = .zero
    @State private var pressed = false

    private var summary: String {
        let total = FormatKt.formatSeconds(seconds: timer.totalSeconds(skipLastRest: skipLastRest))
        if timer.kind == TimerKind.simple {
            return "Simple · \(timer.simpleSteps.count) phases · \(timer.rounds) rounds · \(total)"
        }
        let runs = timer.advancedRounds.reduce(0) { $0 + Int($1.repeats) }
        return "Advanced · \(timer.advancedRoundCount) rounds · \(runs) runs · \(total)"
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TimeItComponent.cardRadius, style: .continuous)
        ZStack {
            // The whole card is the run button; the handle and More sit on top of it.
            Button(action: onRun) { Color.clear.contentShape(Rectangle()) }
                .buttonStyle(PressOverlayStyle(radius: TimeItComponent.cardRadius, press: colors.pressOnSurface))
                .accessibilityLabel(timer.name)
            HStack(spacing: 0) {
                // Drag handle: 40x40 container, same glyph as the editor's.
                TimeItGlyph(icon: .dragHandle, color: colors.mute)
                    .frame(width: TimeItComponent.iconButtonSize, height: TimeItComponent.iconButtonSize)
                    .contentShape(Rectangle())
                    .gesture(drag.gesture)
                Spacer().frame(width: 8)
                VStack(alignment: .leading, spacing: 4) {
                    TimeItText(text: timer.name, style: TimeItTextStyles.title, color: colors.fg)
                    TimeItText(text: summary, style: TimeItTextStyles.subtitle, color: colors.mute)
                }
                .allowsHitTesting(false)
                Spacer(minLength: 0)
                TimeItIconButton(icon: .moreVert, label: "More", weight: 700) { onMenu(moreFrame) }
                    .captureGlobalFrame($moreFrame)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 14)
        }
        .frame(maxWidth: .infinity)
        .background(shape.fill(colors.surface))
        .overlay(shape.stroke(colors.line, lineWidth: TimeItComponent.cardBorderWidth))
        .clipShape(shape)
        .captureGlobalFrame($cardFrame)
        // Long-press opens the menu at the press point.
        .simultaneousGesture(
            DragGesture(minimumDistance: 0, coordinateSpace: .global).onChanged { touch = $0.startLocation }
        )
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.5).onEnded { _ in
                // A press on the drag handle is a reorder, not a menu request.
                if touch.x - cardFrame.minX < 56 { return }
                onMenu(CGRect(x: touch.x, y: touch.y, width: 0, height: 0))
            }
        )
    }
}

private struct EmptyState: View {
    @Environment(\.timeIt) private var colors
    let onCreate: (TimerKind) -> Void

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
            TimeItButton(label: "Create timer", expanded: true) { onCreate(TimerKind.simple) }
            Spacer().frame(height: 12)
            TimeItButton(label: "Create advanced timer", variant: .outlined, expanded: true) {
                onCreate(TimerKind.advanced)
            }
        }
        .padding(.horizontal, TimeItComponent.emptyPadX)
        .padding(.vertical, TimeItComponent.emptyPadY)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
