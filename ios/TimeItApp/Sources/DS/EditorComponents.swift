import SwiftUI
import UIKit
import TimeItCore
import TimeItDS

// Editor building blocks: phase chip and row, stepper, wheel picker.

/// Linear blend of two colors (Flutter/Compose `lerp`).
func mixColors(_ a: Color, _ b: Color, _ t: CGFloat) -> Color {
    var ar: CGFloat = 0, ag: CGFloat = 0, ab: CGFloat = 0, aa: CGFloat = 0
    var br: CGFloat = 0, bg: CGFloat = 0, bb: CGFloat = 0, ba: CGFloat = 0
    UIColor(a).getRed(&ar, green: &ag, blue: &ab, alpha: &aa)
    UIColor(b).getRed(&br, green: &bg, blue: &bb, alpha: &ba)
    return Color(
        .sRGB,
        red: Double(ar + (br - ar) * t), green: Double(ag + (bg - ag) * t),
        blue: Double(ab + (bb - ab) * t), opacity: Double(aa + (ba - aa) * t)
    )
}

extension TimeItScheme {
    func phaseColor(_ type: PhaseType) -> Color {
        if type == PhaseType.standby { return phaseStandby }
        if type == PhaseType.work { return phaseWork }
        return phaseRest
    }
}

/// Add-phase chip in its inactive look: surface with a phase-colored border.
struct TimeItPhaseChip: View {
    @Environment(\.timeIt) private var colors
    let type: PhaseType
    let action: () -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TimeItComponent.chipRadius, style: .continuous)
        Button(action: action) {
            TimeItText(
                text: type.label, style: TimeItTextStyles.body, color: colors.fg,
                size: 14, weight: 600, lineHeight: 1.2, lineLimit: 1
            )
            .fixedSize()
            .padding(.horizontal, TimeItComponent.chipPaddingX)
            .padding(.vertical, TimeItComponent.chipPaddingY)
            .background(shape.fill(colors.surface))
            .overlay(shape.stroke(colors.phaseColor(type), lineWidth: TimeItComponent.chipBorderWidth))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressOverlayStyle(radius: TimeItComponent.chipRadius, press: colors.pressOnSurface))
    }
}

/// One phase in a stack: drag handle, dot + name (tap to change), duration (tap to edit), delete.
struct TimeItPhaseRow: View {
    @Environment(\.timeIt) private var colors
    let type: PhaseType
    let durationLabel: String
    let drag: ReorderDrag
    let showDividerBelow: Bool
    let onPhaseTap: () -> Void
    let onDurationTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        let p = colors.p
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                TimeItGlyph(icon: .dragHandle, color: colors.mute)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                    .gesture(drag.gesture)
                Button(action: onPhaseTap) {
                    HStack(spacing: 10) {
                        Circle().fill(colors.phaseColor(type)).frame(width: 10, height: 10)
                        TimeItText(
                            text: type.label, style: TimeItTextStyles.body,
                            color: colors.color(p.phaseRowColorLabel), lineHeight: 1.1
                        )
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressOverlayStyle(radius: 0, press: colors.pressOnSurface))
                Button(action: onDurationTap) {
                    TimeItText(text: durationLabel, style: TimeItTextStyles.meta, color: colors.color(p.phaseRowColorMeta))
                        .padding(.leading, 12)
                        .padding(.trailing, 8)
                        // Flutter's TextButton keeps its 48pt tap target in layout.
                        .frame(minHeight: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressOverlayStyle(radius: timeItControlRadius, press: colors.pressOnSurface))
                TimeItIconButton(icon: .close, label: "Remove phase", action: onDelete)
            }
            .padding(.horizontal, 4)
            if showDividerBelow {
                Rectangle().fill(colors.line).frame(height: 1)
            }
        }
        .background(colors.surface)
    }
}

/// `-  N  +` control. [inline] is the compact variant used on round cards.
struct TimeItStepper: View {
    @Environment(\.timeIt) private var colors
    let label: String
    let value: Int
    let onNudge: (Int) -> Void
    let onPick: () -> Void
    var inline = false
    var minValue = 1
    var maxValue = 99

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: timeItControlRadius, style: .continuous)
        let fieldFill = mixColors(colors.bg, colors.surface, 0.22)
        let iconSize: CGFloat = inline ? 20 : 22
        let twoDigit = FontBook.measure("00", stem: "HeptaSlab-SemiBold", size: TimeItTextStyles.meta.size)
        let row = HStack(spacing: 0) {
            if !inline { Spacer().frame(width: 8) }
            TimeItText(
                text: label, style: TimeItTextStyles.body, color: colors.fg,
                size: inline ? 14 : nil
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 0) {
                TimeItIconButton(
                    icon: .remove, label: "Decrease", iconSize: iconSize,
                    action: value > minValue ? { onNudge(value - 1) } : nil
                )
                Button(action: onPick) {
                    TimeItText(
                        text: "\(value)", style: TimeItTextStyles.meta, color: colors.fg,
                        alignment: .center
                    )
                    .frame(width: twoDigit)
                    .padding(.horizontal, inline ? 0 : 10)
                    .padding(.vertical, inline ? 0 : 8)
                    .frame(minHeight: inline ? 40 : 0)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressOverlayStyle(radius: timeItControlRadius, press: colors.accent.opacity(0.2)))
                TimeItIconButton(
                    icon: .add, label: "Increase", iconSize: iconSize,
                    action: value < maxValue ? { onNudge(value + 1) } : nil
                )
            }
            .background(shape.fill(fieldFill))
            .overlay(shape.stroke(colors.line, lineWidth: 1))
        }
        if inline {
            row
        } else {
            TimeItCard(padding: EdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)) { row }
        }
    }
}

// MARK: Wheel

/// Draws the wheel items for a fractional center index; animatable so a settle
/// animation moves along the cylinder instead of sliding linearly.
private struct WheelBody: View, Animatable {
    @Environment(\.timeIt) private var colors
    var pos: CGFloat
    let count: Int
    let selected: Int
    let labelOffset: Int

    var animatableData: CGFloat {
        get { pos }
        set { pos = newValue }
    }

    var body: some View {
        let item = TimeItComponent.sheetWheelItem
        let height = TimeItComponent.sheetWheelHeight
        let radius = height * 1.4 / 2
        let first = Swift.max(0, Int(pos.rounded()) - 6)
        let last = Swift.min(count - 1, Int(pos.rounded()) + 6)
        ZStack {
            if first <= last {
                ForEach(first...last, id: \.self) { n in
                    let d = (CGFloat(n) - pos) * item
                    let theta = Swift.min(Swift.max(d / radius, -1.4), 1.4)
                    let isSelected = n == selected
                    TimeItText(
                        text: "\(n + labelOffset)", style: TimeItTextStyles.header,
                        color: isSelected ? colors.fg : colors.mute,
                        size: isSelected ? TimeItDomain.wheelFontSelected : TimeItDomain.wheelFontUnselected
                    )
                    .frame(height: item)
                    .scaleEffect(x: 1, y: cos(theta))
                    .opacity(Double(Swift.min(Swift.max(1 - abs(theta) * 0.35, 0), 1)))
                    .offset(y: radius * sin(theta))
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
        .clipped()
    }
}

/// Wheel picker (item extent 40, 160 high, cylinder diameter 1.4x the height).
/// Selected / unselected sizes come from TimeItDomain wheel fonts.
struct TimeItWheel: View {
    let count: Int
    let selected: Int
    let onSelected: (Int) -> Void
    var labelOffset = 0

    @State private var pos: CGFloat
    @State private var dragStart: CGFloat?

    init(count: Int, selected: Int, onSelected: @escaping (Int) -> Void, labelOffset: Int = 0) {
        self.count = count
        self.selected = selected
        self.onSelected = onSelected
        self.labelOffset = labelOffset
        _pos = State(initialValue: CGFloat(Swift.min(Swift.max(selected, 0), count - 1)))
    }

    var body: some View {
        let item = TimeItComponent.sheetWheelItem
        let maxIndex = CGFloat(count - 1)
        WheelBody(pos: pos, count: count, selected: selected, labelOffset: labelOffset)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        if dragStart == nil { dragStart = pos }
                        let next = Swift.min(Swift.max((dragStart ?? pos) - drag.translation.height / item, 0), maxIndex)
                        var t = Transaction()
                        t.disablesAnimations = true
                        withTransaction(t) { pos = next }
                        report(Int(next.rounded()))
                    }
                    .onEnded { drag in
                        let start = dragStart ?? pos
                        dragStart = nil
                        let projected = start - drag.predictedEndTranslation.height / item
                        let target = Swift.min(Swift.max(projected.rounded(), 0), maxIndex)
                        withAnimation(.easeOut(duration: 0.3)) { pos = target }
                        report(Int(target))
                    }
            )
            .onChange(of: selected) { value in
                // A typed number moves the wheel; scrolling already reports the same value.
                if dragStart == nil && Int(pos.rounded()) != value {
                    var t = Transaction()
                    t.disablesAnimations = true
                    withTransaction(t) { pos = CGFloat(Swift.min(Swift.max(value, 0), count - 1)) }
                }
            }
    }

    private func report(_ index: Int) {
        if index != selected { onSelected(index) }
    }
}
