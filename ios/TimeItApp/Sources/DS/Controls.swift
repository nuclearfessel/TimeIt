import SwiftUI
import TimeItDS

// Switch, list row, segmented control, slider and dropdown. Same geometry as
// the Compose build (`Controls.kt`), which mirrors Flutter's Material 3 metrics.

// MARK: Switch

/// 52x32 pill switch: thumb is always on-chrome; track is accent when on, line when off.
struct TimeItSwitch: View {
    @Environment(\.timeIt) private var colors
    let value: Bool
    let onChange: ((Bool) -> Void)?
    @GestureState private var pressed = false

    var body: some View {
        let t: CGFloat = value ? 1 : 0
        let thumb: CGFloat = pressed ? 28 : 16 + 8 * t
        let w = TimeItComponent.switchWidth
        let h = TimeItComponent.switchHeight
        let centerX = 16 + (w - 32) * t
        ZStack(alignment: .topLeading) {
            Capsule().fill(value ? colors.accent : colors.line)
            Circle()
                .fill(colors.onChrome)
                .frame(width: thumb, height: thumb)
                .offset(x: centerX - thumb / 2, y: (h - thumb) / 2)
        }
        .frame(width: w, height: h)
        .animation(.easeInOut(duration: 0.2), value: value)
        .animation(.easeInOut(duration: 0.1), value: pressed)
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .updating($pressed) { _, state, _ in state = true }
                .onEnded { drag in
                    guard let onChange else { return }
                    if abs(drag.translation.width) < 12 && abs(drag.translation.height) < 12 {
                        onChange(!value)
                    }
                }
        )
        .accessibilityElement()
        .accessibilityAddTraits(.isButton)
        .accessibilityValue(value ? "On" : "Off")
    }
}

// MARK: List row

/// Title + optional subtitle + trailing slot (ListTile geometry).
struct TimeItListRow<Trailing: View>: View {
    @Environment(\.timeIt) private var colors
    let title: String
    var subtitle: String?
    var onClick: (() -> Void)?
    @ViewBuilder var trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 16) {
            let texts = VStack(alignment: .leading, spacing: 0) {
                // ListTile titles inherit Material bodyLarge: tracking 0.5 (subtitle: bodyMedium, 0.25).
                TimeItText(text: title, style: TimeItTextStyles.body, color: colors.color(colors.p.listRowColorTitle), tracking: 0.5)
                if let subtitle {
                    TimeItText(
                        text: subtitle, style: TimeItTextStyles.subtitle,
                        color: colors.color(colors.p.listRowColorSubtitle)
                    )
                }
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: subtitle != nil ? 72 : TimeItComponent.listRowMinHeight, alignment: .leading)
            .contentShape(Rectangle())
            if let onClick {
                Button(action: onClick) { texts }
                    .buttonStyle(PressOverlayStyle(radius: 0, press: colors.pressOnSurface))
            } else {
                texts
            }
            trailing()
        }
    }
}

// MARK: Segmented

struct TimeItSegment<T: Equatable> {
    let value: T
    let label: String
    var icon: TimeItIcon?
}

/// Two-or-more segment control with a pill that slides to the selection (340 ms, cubic 0.22/1/0.36/1).
struct TimeItSegmented<T: Equatable>: View {
    @Environment(\.timeIt) private var colors
    let segments: [TimeItSegment<T>]
    let selected: T
    let onSelect: (T) -> Void

    var body: some View {
        let index = max(0, segments.firstIndex { $0.value == selected } ?? 0)
        let shape = RoundedRectangle(cornerRadius: TimeItPrimitive.radiusMd, style: .continuous)
        GeometryReader { geo in
            let segW = geo.size.width / CGFloat(max(segments.count, 1))
            ZStack(alignment: .topLeading) {
                labels(color: colors.fg)
                Rectangle()
                    .fill(colors.accent)
                    .frame(width: segW, height: 40)
                    .offset(x: segW * CGFloat(index))
                labels(color: colors.onAccent)
                    .mask(
                        Rectangle()
                            .frame(width: segW, height: 40)
                            .offset(x: segW * CGFloat(index))
                            .frame(width: geo.size.width, height: 40, alignment: .leading)
                    )
                HStack(spacing: 0) {
                    ForEach(Array(segments.enumerated()), id: \.offset) { i, segment in
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture { if i != index { onSelect(segment.value) } }
                            .accessibilityElement()
                            .accessibilityLabel(segment.label)
                            .accessibilityValue(i == index ? "Selected" : "Not selected")
                            .accessibilityAddTraits(.isButton)
                    }
                }
            }
            .animation(.timingCurve(0.22, 1, 0.36, 1, duration: 0.34), value: index)
        }
        .frame(height: 40)
        .background(colors.surface)
        .clipShape(shape)
        .overlay(shape.stroke(colors.line, lineWidth: TimeItComponent.buttonBorderWidth))
    }

    private func labels(color: Color) -> some View {
        HStack(spacing: 0) {
            ForEach(Array(segments.enumerated()), id: \.offset) { _, segment in
                HStack(spacing: 8) {
                    if let icon = segment.icon {
                        TimeItGlyph(icon: icon, color: color, size: 18)
                    }
                    TimeItText(text: segment.label, style: TimeItTextStyles.subtitle, color: color)
                }
                .frame(maxWidth: .infinity, minHeight: 40, maxHeight: 40)
            }
        }
    }
}

// MARK: Slider

/// Title + value readout on top, stepped slider below. Integer steps.
struct TimeItSlider: View {
    @Environment(\.timeIt) private var colors
    let title: String
    var subtitle: String?
    let value: Int
    let min: Int
    let max: Int
    let enabled: Bool
    let onChange: (Int) -> Void
    /// True while a finger is down: shows the value bubble above the thumb.
    @GestureState private var pressed = false

    var body: some View {
        let p = colors.p
        let titleColor = enabled ? colors.color(p.listRowColorTitle) : colors.color(p.listRowColorSubtitle)
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: 2) {
                    TimeItText(text: title, style: TimeItTextStyles.body, color: titleColor)
                    if let subtitle {
                        TimeItText(
                            text: subtitle, style: TimeItTextStyles.subtitle,
                            color: colors.color(p.listRowColorSubtitle)
                        )
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                // Fixed width so the value changing from 1 to 5 never re-wraps the subtitle.
                TimeItText(text: "\(value)", style: TimeItTextStyles.value, color: titleColor)
                    .frame(width: 32, alignment: .trailing)
            }
            track
        }
        .opacity(enabled ? 1 : 0.45)
    }

    private var track: some View {
        let steps = Swift.max(max - min, 1)
        let inset: CGFloat = 24
        return GeometryReader { geo in
            let left = inset
            let right = geo.size.width - inset
            let cy = geo.size.height / 2
            let fraction = CGFloat(value - min) / CGFloat(steps)
            let thumbX = left + (right - left) * fraction
            let trackH = TimeItComponent.sliderTrackHeight
            ZStack(alignment: .topLeading) {
                Capsule()
                    .fill(colors.color(colors.p.sliderColorInactive))
                    .frame(width: right - left, height: trackH)
                    .offset(x: left, y: cy - trackH / 2)
                Capsule()
                    .fill(colors.color(colors.p.sliderColorActive))
                    .frame(width: Swift.max(thumbX - left, 0), height: trackH)
                    .offset(x: left, y: cy - trackH / 2)
                ForEach(0...steps, id: \.self) { i in
                    let x = left + (right - left) * CGFloat(i) / CGFloat(steps)
                    Circle()
                        .fill((x <= thumbX ? colors.onAccent : colors.fg).opacity(0.38))
                        .frame(width: 2, height: 2)
                        .offset(x: x - 1, y: cy - 1)
                }
                Circle()
                    .fill(colors.color(colors.p.sliderColorThumb))
                    .frame(width: 20, height: 20)
                    .offset(x: thumbX - 10, y: cy - 10)
                if pressed && enabled {
                    // Teardrop bubble above the thumb: accent fill, on-accent number.
                    let br: CGFloat = 16
                    let centerY = cy - 10 - 6 - br
                    ZStack {
                        Circle().fill(colors.color(colors.p.sliderColorActive))
                            .frame(width: br * 2, height: br * 2)
                        SliderBubbleTail()
                            .fill(colors.color(colors.p.sliderColorActive))
                            .frame(width: br * 1.24, height: cy - 12 - (centerY + br * 0.78))
                            .offset(y: (cy - 12 - (centerY + br * 0.78)) / 2 + br * 0.78)
                        TimeItText(text: "\(value)", style: TimeItTextStyles.subtitle, color: colors.onAccent)
                    }
                    .frame(width: br * 2, height: br * 2)
                    .offset(x: thumbX - br, y: centerY - br)
                    .allowsHitTesting(false)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).updating($pressed) { _, state, _ in
                    state = true
                }.onChanged { drag in
                    guard enabled else { return }
                    let span = Swift.max(right - left, 1)
                    let f = Swift.min(Swift.max((drag.location.x - left) / span, 0), 1)
                    let next = min + Int((f * CGFloat(steps)).rounded())
                    if next != value { onChange(next) }
                }
            )
        }
        .frame(height: 48)
        .accessibilityElement()
        .accessibilityLabel(title)
        .accessibilityValue("\(value)")
        .accessibilityAdjustableAction { direction in
            guard enabled else { return }
            switch direction {
            case .increment: if value < max { onChange(value + 1) }
            case .decrement: if value > min { onChange(value - 1) }
            @unknown default: break
            }
        }
    }
}

/// Downward-pointing triangle that joins the slider bubble to its thumb.
private struct SliderBubbleTail: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

// MARK: Dropdown

/// Labelled outlined field that opens a menu of [items] (menu is drawn by the overlay host).
struct TimeItDropdown<T: Equatable>: View {
    @Environment(\.timeIt) private var colors
    @EnvironmentObject private var overlays: Overlays
    let title: String
    var subtitle: String?
    let value: T
    let items: [T]
    let itemLabel: (T) -> String
    let enabled: Bool
    let onChange: (T) -> Void

    @State private var frame: CGRect = .zero

    var body: some View {
        let p = colors.p
        let titleColor = enabled ? colors.color(p.dropdownColorLabel) : colors.color(p.listRowColorSubtitle)
        let shape = RoundedRectangle(cornerRadius: TimeItPrimitive.radiusMd, style: .continuous)
        let open = overlays.menu?.ownerId == ownerId
        VStack(alignment: .leading, spacing: 0) {
            TimeItText(text: title, style: TimeItTextStyles.body, color: titleColor)
            if let subtitle {
                Spacer().frame(height: 2)
                TimeItText(
                    text: subtitle, style: TimeItTextStyles.subtitle,
                    color: colors.color(p.listRowColorSubtitle)
                )
            }
            Spacer().frame(height: 8)
            Button(action: toggle) {
                HStack(spacing: 0) {
                    TimeItText(text: itemLabel(value), style: TimeItTextStyles.body, color: titleColor)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    TimeItGlyph(icon: .expandMore, color: titleColor)
                        .rotationEffect(.degrees(open ? 180 : 0))
                        .frame(width: 40, height: 40)
                }
                .padding(.leading, 16)
                .padding(.trailing, 8)
                .frame(height: 56)
                .contentShape(Rectangle())
                .overlay(shape.stroke(open ? colors.accent : colors.line, lineWidth: 1))
            }
            .buttonStyle(PressOverlayStyle(radius: TimeItPrimitive.radiusMd, press: colors.pressOnSurface))
            .disabled(!enabled)
            .background(
                GeometryReader { geo in
                    Color.clear
                        .onAppear { frame = geo.frame(in: .global) }
                        .onChange(of: geo.frame(in: .global)) { frame = $0 }
                }
            )
        }
        .opacity(enabled ? 1 : 0.45)
    }

    private var ownerId: String { "dropdown-\(title)" }

    private func toggle() {
        if overlays.menu?.ownerId == ownerId {
            overlays.menu = nil
            return
        }
        // Re-read the frame at tap time so a scrolled page still anchors correctly.
        overlays.menu = MenuState(
            ownerId: ownerId,
            anchor: frame,
            below: true,
            matchWidth: frame.width,
            entries: items.map { item in
                MenuEntry(label: itemLabel(item), color: nil) { onChange(item) }
            }
        )
    }
}
