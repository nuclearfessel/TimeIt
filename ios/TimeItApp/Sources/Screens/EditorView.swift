import SwiftUI
import TimeItCore
import TimeItDS

private enum EditorSheet {
    case pickPhase(onPick: (PhaseType) -> Void)
    case duration(title: String, initial: Int, onSet: (Int) -> Void)
    case rounds(initial: Int, handle: Bool, onSet: (Int) -> Void)
    case roundName(index: Int)
}

private struct IndexedStep {
    let index: Int
    let step: IntervalStep
}

struct EditorView: View {
    @Environment(\.timeIt) private var colors
    @EnvironmentObject private var app: AppModel
    @ObservedObject var model: EditorModel
    let onSave: (WorkoutTimer) -> Void
    let onBack: () -> Void

    @StateObject private var auto = AutoScrollHost()
    @State private var name: String
    @State private var sheet: EditorSheet?
    @State private var snack: String?
    @State private var keyboardUp = false

    init(model: EditorModel, onSave: @escaping (WorkoutTimer) -> Void, onBack: @escaping () -> Void) {
        self.model = model
        self.onSave = onSave
        self.onBack = onBack
        _name = State(initialValue: model.timer.name)
    }

    private var draft: EditorDraft { model.draft }

    var body: some View {
        let timer = model.timer
        let skipLastRest = app.settings.skipLastRest
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                TimeItScreenBar(title: model.isNew ? "New timer" : "Edit timer", onBack: onBack) {
                    TimeItButton(label: "Save", variant: .text, compact: true) { save() }
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        TimeItTextField(
                            text: $name, label: "Name", style: TimeItTextStyles.header, size: 22
                        )
                        .onChange(of: name) { draft.setName(name: $0) }
                        Spacer().frame(height: 16)
                        MaterialBodyText(
                            text: timer.kind == TimerKind.simple ? "Simple" : "Advanced",
                            color: colors.mute
                        )
                        Spacer().frame(height: 12)
                        if timer.kind == TimerKind.simple {
                            SimpleFields(model: model, openSheet: { sheet = $0 })
                        } else {
                            AdvancedFields(model: model, openSheet: { sheet = $0 })
                        }
                        Spacer().frame(height: 24)
                        MaterialBodyText(
                            text: "Total \(FormatKt.formatSeconds(seconds: timer.totalSeconds(skipLastRest: skipLastRest)))",
                            color: colors.mute
                        )
                    }
                    .padding(EdgeInsets(top: 8, leading: 16, bottom: 24, trailing: 16))
                    .background(ScrollViewFinder(host: auto))
                }
            }
            if timer.kind == TimerKind.advanced && !keyboardUp {
                TimeItFabExtended(label: "Add round") { draft.addRound() }
                    .padding(.trailing, 32)
                    .padding(.bottom, 28)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.bg.ignoresSafeArea())
        .environment(\.autoScroll, auto)
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            keyboardUp = true
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            keyboardUp = false
        }
        .timeItSheet(
            isPresented: Binding(get: { sheet != nil }, set: { if !$0 { sheet = nil } }),
            style: .materialDefault,
            showHandle: showHandle
        ) {
            sheetContent
        }
        .timeItSnackbar(message: $snack)
        #if DEBUG
        .onAppear { harnessOpen() }
        #endif
    }

    #if DEBUG
    /// Opens the overlay named by `-timeit-open` (CI screenshots only).
    private func harnessOpen() {
        guard let what = ScreenshotHarness.open else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            switch what {
            case "phase": sheet = .pickPhase(onPick: { _ in })
            case "duration": sheet = .duration(title: "Work", initial: 30, onSet: { _ in })
            case "rounds": sheet = .rounds(initial: 3, handle: false, onSet: { _ in })
            case "roundname": sheet = .roundName(index: 0)
            case "snack": snack = "Add at least one phase."
            default: break
            }
        }
    }
    #endif

    private var showHandle: Bool {
        switch sheet {
        case .pickPhase: return false
        case .rounds(_, let handle, _): return handle
        default: return true
        }
    }

    @ViewBuilder
    private var sheetContent: some View {
        switch sheet {
        case .pickPhase(let onPick):
            PhasePickerSheet { type in
                sheet = nil
                onPick(type)
            }
        case .duration(let title, let initial, let onSet):
            DurationSheet(title: title, initialSeconds: initial, onDismiss: { sheet = nil }) { seconds in
                sheet = nil
                onSet(seconds)
            }
        case .rounds(let initial, _, let onSet):
            RoundsSheet(initial: initial, onDismiss: { sheet = nil }) { value in
                sheet = nil
                onSet(value)
            }
        case .roundName(let index):
            if index < model.timer.advancedRounds.count {
                let round = model.timer.advancedRounds[index]
                RoundNameSheet(
                    initialName: round.name, placeholder: "Round \(index + 1)",
                    onDismiss: { sheet = nil }
                ) { value in
                    sheet = nil
                    draft.renameRound(index: Int32(index), name: value)
                }
            }
        case nil:
            EmptyView()
        }
    }

    private func save() {
        let outcome = IosBridgeKt.validateDraft(draft: draft)
        if let timer = outcome.timer {
            onSave(timer)
        } else {
            snack = outcome.message
        }
    }
}

// MARK: Simple

private struct SimpleFields: View {
    @Environment(\.timeIt) private var colors
    @ObservedObject var model: EditorModel
    let openSheet: (EditorSheet) -> Void

    var body: some View {
        let draft = model.draft
        let timer = model.timer
        let steps = timer.simpleSteps
        MaterialBodyText(
            text: "Build the phase stack for each round. Standby before the first work runs once; rounds repeat from the first work phase.",
            color: colors.mute, lineHeight: 1.35
        )
        Spacer().frame(height: 12)
        if !steps.isEmpty {
            PhaseStackCard {
                ReorderColumn(
                    items: steps.enumerated().map { IndexedStep(index: $0.offset, step: $0.element) },
                    key: { "simple-step-\($0.index)-\($0.step.type.name)-\($0.step.seconds)" },
                    onMove: { draft.reorderSimple(oldIndex: Int32($0), newIndex: Int32($1)) }
                ) { item, _, drag, _ in
                    TimeItPhaseRow(
                        type: item.step.type,
                        durationLabel: FormatKt.formatSeconds(seconds: item.step.seconds),
                        drag: drag,
                        showDividerBelow: item.index < steps.count - 1,
                        onPhaseTap: {
                            openSheet(.pickPhase { draft.setSimpleType(index: Int32(item.index), type: $0) })
                        },
                        onDurationTap: {
                            openSheet(.duration(title: item.step.type.label, initial: Int(item.step.seconds)) {
                                draft.setSimpleSeconds(index: Int32(item.index), seconds: Int32($0))
                            })
                        },
                        onDelete: { draft.deleteSimple(index: Int32(item.index)) }
                    )
                }
            }
            Spacer().frame(height: 8)
        }
        PhaseAddControl { draft.addSimplePhase(type: $0) }
        if steps.isEmpty {
            Spacer().frame(height: 8)
            MaterialBodyText(text: "Add at least one phase.", color: colors.mute, size: 13)
        }
        Spacer().frame(height: 16)
        TimeItStepper(
            label: "Rounds", value: Int(timer.rounds),
            onNudge: { draft.setRounds(rounds: Int32($0)) },
            onPick: {
                openSheet(.rounds(initial: Int(timer.rounds), handle: true) { draft.setRounds(rounds: Int32($0)) })
            }
        )
        Spacer().frame(height: 8)
    }
}

// MARK: Advanced

private struct AdvancedFields: View {
    @Environment(\.timeIt) private var colors
    @ObservedObject var model: EditorModel
    let openSheet: (EditorSheet) -> Void

    var body: some View {
        let draft = model.draft
        let rounds = model.timer.advancedRounds
        MaterialBodyText(
            text: "Each round has its own phase stack and can run up to 99 times. Drag rounds to reorder — numbers update automatically.",
            color: colors.mute, lineHeight: 1.35
        )
        Spacer().frame(height: 12)
        ReorderColumn(
            items: rounds,
            key: { $0.id },
            onMove: { draft.reorderRounds(oldIndex: Int32($0), newIndex: Int32($1)) }
        ) { round, roundIndex, drag, _ in
            RoundCard(round: round, roundIndex: roundIndex, drag: drag, model: model, openSheet: openSheet)
        }
        if rounds.isEmpty {
            MaterialBodyText(
                text: "No rounds yet. Add one to build this timer.", color: colors.mute, lineHeight: 1.35
            )
            Spacer().frame(height: 12)
        }
    }
}

private struct RoundCard: View {
    @Environment(\.timeIt) private var colors
    let round: TimerRound
    let roundIndex: Int
    let drag: ReorderDrag
    @ObservedObject var model: EditorModel
    let openSheet: (EditorSheet) -> Void

    var body: some View {
        let draft = model.draft
        let title = round.displayName(number: Int32(roundIndex + 1))
        let steps = round.steps
        let rename = { openSheet(.roundName(index: roundIndex)) }
        VStack(spacing: 0) {
            TimeItCard(padding: EdgeInsets(top: 10, leading: 8, bottom: 12, trailing: 8)) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        TimeItGlyph(icon: .dragHandle, color: colors.mute)
                            .padding(.horizontal, 4)
                            .contentShape(Rectangle())
                            .gesture(drag.gesture)
                        Button(action: rename) {
                            TimeItText(
                                text: title, style: TimeItTextStyles.header, color: colors.fg,
                                size: 18, lineLimit: 1
                            )
                            .padding(.vertical, 6)
                            .padding(.horizontal, 4)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PressOverlayStyle(radius: timeItControlRadius, press: colors.pressOnSurface))
                        TimeItIconButton(icon: .edit, label: "Rename round", action: rename)
                        Spacer().frame(width: 8)
                        TimeItIconButton(icon: .copy, label: "Duplicate round") {
                            draft.duplicateRound(index: Int32(roundIndex))
                        }
                        Spacer().frame(width: 8)
                        TimeItIconButton(icon: .delete, label: "Delete round") {
                            draft.deleteRound(index: Int32(roundIndex))
                        }
                    }
                    TimeItStepper(
                        label: "Times", value: Int(round.repeats),
                        onNudge: { draft.setRepeats(index: Int32(roundIndex), repeats: Int32($0)) },
                        onPick: {
                            openSheet(.rounds(initial: Int(round.repeats), handle: false) {
                                draft.setRepeats(index: Int32(roundIndex), repeats: Int32($0))
                            })
                        },
                        inline: true
                    )
                    .padding(EdgeInsets(top: 0, leading: 8, bottom: 8, trailing: 4))
                    if !steps.isEmpty {
                        PhaseStackCard {
                            ReorderColumn(
                                items: steps.enumerated().map { IndexedStep(index: $0.offset, step: $0.element) },
                                key: { "\(round.id)-step-\($0.index)-\($0.step.type.name)" },
                                onMove: {
                                    draft.reorderPhases(roundIndex: Int32(roundIndex), oldIndex: Int32($0), newIndex: Int32($1))
                                }
                            ) { item, _, h, _ in
                                TimeItPhaseRow(
                                    type: item.step.type,
                                    durationLabel: FormatKt.formatSeconds(seconds: item.step.seconds),
                                    drag: h,
                                    showDividerBelow: item.index < steps.count - 1,
                                    onPhaseTap: {
                                        openSheet(.pickPhase {
                                            draft.setPhaseType(roundIndex: Int32(roundIndex), stepIndex: Int32(item.index), type: $0)
                                        })
                                    },
                                    onDurationTap: {
                                        openSheet(.duration(title: item.step.type.label, initial: Int(item.step.seconds)) {
                                            draft.setPhaseSeconds(
                                                roundIndex: Int32(roundIndex), stepIndex: Int32(item.index), seconds: Int32($0)
                                            )
                                        })
                                    },
                                    onDelete: {
                                        draft.deletePhase(roundIndex: Int32(roundIndex), stepIndex: Int32(item.index))
                                    }
                                )
                            }
                        }
                    }
                    PhaseAddControl { draft.addPhase(roundIndex: Int32(roundIndex), type: $0) }
                        .padding(EdgeInsets(top: 8, leading: 8, bottom: 0, trailing: 4))
                    if steps.isEmpty {
                        MaterialBodyText(text: "Add at least one phase to this round.", color: colors.mute, size: 13)
                            .padding(EdgeInsets(top: 8, leading: 8, bottom: 0, trailing: 4))
                    }
                }
            }
        }
        .padding(.bottom, 12)
    }
}

// MARK: Shared pieces

private struct PhaseStackCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        TimeItCard(padding: EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)) { content() }
    }
}

private struct PhaseAddControl: View {
    @Environment(\.timeIt) private var colors
    let onAdd: (PhaseType) -> Void

    var body: some View {
        HStack(spacing: 6) {
            MaterialBodyText(text: "Add phase", color: colors.fg)
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(Array(IosBridgeKt.phaseTypes().enumerated()), id: \.offset) { _, type in
                TimeItPhaseChip(type: type) { onAdd(type) }
            }
        }
    }
}

// MARK: Sheets

private struct PhasePickerSheet: View {
    @Environment(\.timeIt) private var colors
    let onPick: (PhaseType) -> Void

    var body: some View {
        VStack(spacing: 4) {
            ForEach(Array(IosBridgeKt.phaseTypes().enumerated()), id: \.offset) { _, type in
                Button(action: { onPick(type) }) {
                    HStack(spacing: 14) {
                        Circle().fill(colors.phaseColor(type)).frame(width: 12, height: 12)
                        MaterialBodyText(text: type.label, color: colors.fg, size: 16, lineHeight: 1.2, tracking: 0)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressOverlayStyle(radius: timeItControlRadius, press: colors.pressOnSurface))
            }
        }
        .padding(EdgeInsets(top: 10, leading: 8, bottom: 16, trailing: 8))
    }
}

private struct SheetTitle: View {
    @Environment(\.timeIt) private var colors
    let text: String

    var body: some View {
        TimeItText(text: text, style: TimeItTextStyles.header, color: colors.fg, size: 20)
    }
}

private struct SheetActions: View {
    let onCancel: () -> Void
    let onSet: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Spacer(minLength: 0)
            TimeItButton(label: "Cancel", variant: .text, compact: true, action: onCancel)
            TimeItButton(label: "Set", compact: true, action: onSet)
        }
    }
}

private struct DurationSheet: View {
    @Environment(\.timeIt) private var colors
    let title: String
    let onDismiss: () -> Void
    let onSet: (Int) -> Void
    @State private var minutes: Int
    @State private var seconds: Int
    @State private var text: String

    private static let maxMinutes = 99
    private static let maxSecondsPart = 60

    init(title: String, initialSeconds: Int, onDismiss: @escaping () -> Void, onSet: @escaping (Int) -> Void) {
        self.title = title
        self.onDismiss = onDismiss
        self.onSet = onSet
        let maxTotal = Self.maxMinutes * 60 + Self.maxSecondsPart
        let total = Swift.min(Swift.max(initialSeconds, 0), maxTotal)
        let m = Swift.min(Swift.max(total / 60, 0), Self.maxMinutes)
        _minutes = State(initialValue: m)
        _seconds = State(initialValue: Swift.min(Swift.max(total - m * 60, 0), Self.maxSecondsPart))
        _text = State(initialValue: "\(total)")
    }

    private var total: Int { minutes * 60 + seconds }

    var body: some View {
        VStack(spacing: 0) {
            SheetTitle(text: title)
            Spacer().frame(height: 8)
            HStack(spacing: 0) {
                WheelColumn(unit: "min", count: Self.maxMinutes + 1, selected: minutes) {
                    minutes = $0
                    syncText()
                }
                WheelColumn(unit: "sec", count: Self.maxSecondsPart + 1, selected: seconds) {
                    seconds = $0
                    syncText()
                }
            }
            Spacer().frame(height: 8)
            TimeItTextField(
                text: $text, label: "Or type total seconds", keyboard: .asciiCapable,
                fillColor: mixColors(colors.bg, colors.surface, 0.22),
                onSubmit: { onSet(total) }
            )
            .onChange(of: text) { raw in
                let digits = raw.filter { $0.isNumber }
                if digits != raw { text = digits }
                let maxTotal = Self.maxMinutes * 60 + Self.maxSecondsPart
                if let parsed = Int(digits), parsed != total {
                    let clamped = Swift.min(Swift.max(parsed, 0), maxTotal)
                    minutes = Swift.min(Swift.max(clamped / 60, 0), Self.maxMinutes)
                    seconds = Swift.min(Swift.max(clamped - minutes * 60, 0), Self.maxSecondsPart)
                }
            }
            Spacer().frame(height: 8)
            SheetActions(onCancel: onDismiss) { onSet(total) }
        }
        .padding(EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16))
    }

    private func syncText() {
        if text != "\(total)" { text = "\(total)" }
    }
}

private struct WheelColumn: View {
    @Environment(\.timeIt) private var colors
    let unit: String
    let count: Int
    let selected: Int
    let onSelected: (Int) -> Void

    var body: some View {
        VStack(spacing: 4) {
            MaterialBodyText(text: unit, color: colors.mute, size: 13, lineHeight: 1.43)
            TimeItWheel(count: count, selected: selected, onSelected: onSelected)
        }
        .frame(maxWidth: .infinity)
    }
}

private struct RoundsSheet: View {
    @Environment(\.timeIt) private var colors
    let onDismiss: () -> Void
    let onSet: (Int) -> Void
    @State private var selected: Int
    @State private var text: String

    init(initial: Int, onDismiss: @escaping () -> Void, onSet: @escaping (Int) -> Void) {
        self.onDismiss = onDismiss
        self.onSet = onSet
        let v = Swift.min(Swift.max(initial, 1), 99)
        _selected = State(initialValue: v)
        _text = State(initialValue: "\(v)")
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetTitle(text: "Rounds")
            Spacer().frame(height: 8)
            // The wheel shows 1...99; its index is value - 1.
            TimeItWheel(count: 99, selected: selected - 1, onSelected: { index in
                selected = index + 1
                if text != "\(selected)" { text = "\(selected)" }
            }, labelOffset: 1)
            Spacer().frame(height: 8)
            TimeItTextField(
                text: $text, label: "Or type rounds", keyboard: .asciiCapable,
                fillColor: mixColors(colors.bg, colors.surface, 0.22),
                onSubmit: { onSet(selected) }
            )
            .onChange(of: text) { raw in
                let digits = raw.filter { $0.isNumber }
                if digits != raw { text = digits }
                if let parsed = Int(digits) { selected = Swift.min(Swift.max(parsed, 1), 99) }
            }
            Spacer().frame(height: 8)
            SheetActions(onCancel: onDismiss) { onSet(selected) }
        }
        .padding(EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16))
    }
}

private struct RoundNameSheet: View {
    @Environment(\.timeIt) private var colors
    let placeholder: String
    let onDismiss: () -> Void
    let onSave: (String) -> Void
    @State private var text: String

    init(initialName: String, placeholder: String, onDismiss: @escaping () -> Void, onSave: @escaping (String) -> Void) {
        self.placeholder = placeholder
        self.onDismiss = onDismiss
        self.onSave = onSave
        _text = State(initialValue: initialName)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SheetTitle(text: "Round name")
            Spacer().frame(height: 12)
            TimeItTextField(
                text: $text, label: "Name", hint: placeholder, autofocus: true,
                onSubmit: { onSave(text) }
            )
            Spacer().frame(height: 16)
            TimeItText(text: "Leave blank to use “\(placeholder)”.", style: TimeItTextStyles.subtitle, color: colors.mute)
            Spacer().frame(height: 16)
            HStack(spacing: 12) {
                TimeItButton(label: "Cancel", variant: .outlined, expanded: true, action: onDismiss)
                TimeItButton(label: "Save", expanded: true) { onSave(text) }
            }
        }
        .padding(EdgeInsets(top: 0, leading: 16, bottom: 16, trailing: 16))
    }
}
