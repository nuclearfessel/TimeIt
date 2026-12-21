import SwiftUI
import UIKit
import TimeItDS

// Menus, bottom sheets, dialogs, the outlined text field and the snackbar.
// Same geometry and colors as the Compose build (`Overlays.kt`).

// MARK: Menu

struct MenuEntry {
    let label: String
    var color: Color?
    let action: () -> Void
}

struct MenuState {
    /// Identifies who opened the menu, so a dropdown can show its open state.
    let ownerId: String
    /// Window (global) rect the menu is anchored to.
    let anchor: CGRect
    /// Below the anchor (dropdown) or starting at its top (long-press point, More button).
    let below: Bool
    /// When set, the menu is exactly this wide (dropdown); otherwise content width in 56 pt steps.
    var matchWidth: CGFloat?
    let entries: [MenuEntry]
}

/// App-wide overlay state. Only the menu lives here: it is anchored in window
/// coordinates and must draw above scrolling content. Sheets and dialogs are
/// per-screen modifiers.
final class Overlays: ObservableObject {
    @Published var menu: MenuState?
}


private struct MenuSurface: View {
    @Environment(\.timeIt) private var colors
    let entries: [MenuEntry]
    var width: CGFloat?
    /// True for the invisible copy used only to measure the natural width: plain text rows,
    /// no buttons, so nothing in it can be tapped or read by assistive technology.
    var measuring = false
    let onPick: (MenuEntry) -> Void

    private func row(_ entry: MenuEntry) -> some View {
        TimeItText(text: entry.label, style: TimeItTextStyles.body, color: entry.color ?? colors.fg)
            .padding(.horizontal, TimeItDomain.menuItemPaddingX)
            .frame(
                maxWidth: width == nil ? nil : .infinity,
                minHeight: TimeItDomain.menuItemMinHeight,
                alignment: .leading
            )
            .contentShape(Rectangle())
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TimeItPrimitive.radiusMd, style: .continuous)
        VStack(spacing: 0) {
            ForEach(Array(entries.enumerated()), id: \.offset) { _, entry in
                if measuring {
                    row(entry)
                } else {
                    Button(action: { onPick(entry) }) { row(entry) }
                        .buttonStyle(PressOverlayStyle(radius: 0, press: colors.pressOnSurface))
                }
            }
        }
        .padding(.vertical, TimeItDomain.menuPaddingY)
        .frame(width: width)
        .background(shape.fill(colors.surfaceElevated))
        .overlay(shape.stroke(colors.line, lineWidth: 1))
        .clipShape(shape)
        .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 3)
    }
}

/// Draws the open menu above everything (mounted once, at the root).
struct MenuHost: View {
    @EnvironmentObject private var overlays: Overlays
    @State private var size: CGSize = .zero
    @State private var natural: CGSize = .zero

    var body: some View {
        if let state = overlays.menu {
            GeometryReader { geo in
                let screen = geo.size
                let steppedWidth = state.matchWidth ?? Self.stepped(natural.width)
                let margin: CGFloat = 8
                let a = state.anchor
                let x = Swift.max(margin, Swift.min(a.minX, screen.width - margin - size.width))
                let rawY = state.below ? a.maxY : a.minY
                let y = rawY + size.height > screen.height - margin
                    ? Swift.max(margin, screen.height - margin - size.height)
                    : rawY
                ZStack(alignment: .topLeading) {
                    Color.black.opacity(0.001)
                        .contentShape(Rectangle())
                        .onTapGesture { overlays.menu = nil }
                    // Natural-width measurement (hidden).
                    MenuSurface(entries: state.entries, width: nil, measuring: true, onPick: { _ in })
                        .fixedSize()
                        .background(GeometryReader { g in Color.clear.onAppear { natural = g.size }.onChange(of: g.size) { natural = $0 } })
                        .opacity(0)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    MenuSurface(entries: state.entries, width: steppedWidth) { entry in
                        overlays.menu = nil
                        entry.action()
                    }
                    .background(GeometryReader { g in Color.clear.onAppear { size = g.size }.onChange(of: g.size) { size = $0 } })
                    .offset(x: x, y: y)
                    .opacity(size == .zero || natural == .zero ? 0 : 1)
                }
                .frame(width: screen.width, height: screen.height, alignment: .topLeading)
            }
            .ignoresSafeArea()
        }
    }

    /// Content width rounded up to a 56 pt step, 112 minimum and 280 maximum (Flutter's popup menu).
    private static func stepped(_ intrinsic: CGFloat) -> CGFloat {
        let s = (intrinsic / 56).rounded(.up) * 56
        return Swift.min(Swift.max(s, 112), 280)
    }
}

// MARK: Sheet

enum SheetStyle { case timeIt, materialDefault }

private struct TopRounded: Shape {
    let radius: CGFloat
    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(
            roundedRect: rect, byRoundingCorners: [.topLeft, .topRight],
            cornerRadii: CGSize(width: radius, height: radius)
        ).cgPath)
    }
}

private struct SheetLayer<Content: View>: View {
    @Environment(\.timeIt) private var colors
    @Binding var isPresented: Bool
    let title: String?
    let style: SheetStyle
    let showHandle: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        let p = colors.p
        ZStack(alignment: .bottom) {
            if isPresented {
                Rectangle()
                    .fill(style == .timeIt ? colors.color(p.sheetColorScrim) : colors.color(p.colorScrim))
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture { isPresented = false }
                    .transition(.opacity)
                sheet
                    .transition(.move(edge: .bottom))
            }
        }
        .animation(.easeOut(duration: 0.25), value: isPresented)
    }

    private var sheet: some View {
        let p = colors.p
        let radius = style == .timeIt ? TimeItComponent.sheetRadius : 28
        let bg = style == .timeIt ? colors.color(p.sheetColorBackground) : colors.surface
        return VStack(spacing: 0) {
            if style == .timeIt {
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: timeItControlRadius, style: .continuous)
                        .fill(colors.color(p.sheetColorHandle))
                        .frame(width: TimeItComponent.sheetHandleWidth, height: TimeItComponent.sheetHandleHeight)
                    if let title {
                        Spacer().frame(height: TimeItComponent.sheetGap + 8)
                        TimeItText(text: title, style: TimeItTextStyles.header, color: colors.color(p.sheetColorTitle))
                            .padding(.horizontal, 8)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Spacer().frame(height: title == nil ? 16 : TimeItComponent.sheetGap)
                    content()
                }
                .padding(EdgeInsets(top: 12, leading: 8, bottom: 20, trailing: 8))
            } else {
                if showHandle {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(colors.fg.opacity(0.4))
                        .frame(width: 32, height: 4)
                        .frame(maxWidth: .infinity, minHeight: 48)
                }
                content()
            }
        }
        .frame(maxWidth: 640)
        .frame(maxWidth: .infinity)
        .background(TopRounded(radius: radius).fill(bg).ignoresSafeArea(edges: .bottom))
        // Swallow taps so they do not reach the scrim.
        .contentShape(Rectangle())
        .onTapGesture {}
    }
}

extension View {
    /// Modal bottom sheet. Attach it to a screen's root view.
    func timeItSheet<Content: View>(
        isPresented: Binding<Bool>,
        title: String? = nil,
        style: SheetStyle = .timeIt,
        showHandle: Bool = true,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        overlay(
            SheetLayer(isPresented: isPresented, title: title, style: style, showHandle: showHandle, content: content)
        )
    }
}

/// Card-style option row inside a sheet.
struct TimeItSheetOption: View {
    @Environment(\.timeIt) private var colors
    let title: String
    var subtitle: String?
    let action: () -> Void

    var body: some View {
        let p = colors.p
        TimeItCard(
            padding: EdgeInsets(top: 14, leading: 16, bottom: 14, trailing: 16),
            onTap: action
        ) {
            VStack(alignment: .leading, spacing: 6) {
                TimeItText(
                    text: title, style: TimeItTextStyles.sheetTitle,
                    color: colors.color(p.sheetOptionColorTitle)
                )
                if let subtitle {
                    TimeItText(
                        text: subtitle, style: TimeItTextStyles.subtitle,
                        color: colors.color(p.sheetOptionColorSubtitle)
                    )
                }
            }
        }
    }
}

// MARK: Dialog

private struct DialogLayer: View {
    @Environment(\.timeIt) private var colors
    @Binding var isPresented: Bool
    let title: String
    let message: String
    let confirmLabel: String
    let onConfirm: () -> Void

    var body: some View {
        let p = colors.p
        ZStack {
            if isPresented {
                Rectangle()
                    .fill(colors.color(p.dialogColorScrim))
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture { isPresented = false }
                    .transition(.opacity)
                VStack(alignment: .leading, spacing: 0) {
                    TimeItText(text: title, style: TimeItTextStyles.header, color: colors.color(p.dialogColorTitle))
                    Spacer().frame(height: 16)
                    TimeItText(
                        text: message, style: TimeItTextStyles.body, color: colors.color(p.dialogColorBody),
                        size: 14
                    )
                    Spacer().frame(height: 24)
                    HStack(spacing: 8) {
                        Spacer(minLength: 0)
                        TimeItButton(label: "Cancel", variant: .text, compact: true) { isPresented = false }
                        TimeItButton(label: confirmLabel, variant: .text, compact: true) {
                            // Confirm first: dismissing clears the caller's pending item.
                            onConfirm()
                            isPresented = false
                        }
                    }
                }
                .padding(TimeItComponent.dialogPadding)
                .frame(minWidth: 280, maxWidth: 560, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: TimeItComponent.dialogRadius, style: .continuous)
                        .fill(colors.color(p.dialogColorBackground))
                )
                .padding(.horizontal, 40)
                .transition(.opacity)
            }
        }
        .animation(.easeOut(duration: 0.15), value: isPresented)
    }
}

extension View {
    /// Confirm dialog: title, message, Cancel + confirm text buttons.
    func timeItDialog(
        isPresented: Binding<Bool>,
        title: String,
        message: String,
        confirmLabel: String,
        onConfirm: @escaping () -> Void
    ) -> some View {
        overlay(
            DialogLayer(
                isPresented: isPresented, title: title, message: message,
                confirmLabel: confirmLabel, onConfirm: onConfirm
            )
        )
    }
}

// MARK: Text field

/// Outlined text field with a floating label that sits in a gap of the border
/// (12 pt padding, 1 pt border, 2 pt accent border when focused).
struct TimeItTextField: View {
    @Environment(\.timeIt) private var colors
    @Binding var text: String
    var label: String?
    var hint: String?
    var style: TimeItTextStyle = TimeItTextStyles.body
    var size: CGFloat?
    var autofocus = false
    var selectAllOnFocus = false
    var enabled = true
    var keyboard: UIKeyboardType = .default
    var fillColor: Color?
    var onSubmit: (() -> Void)?

    @FocusState private var focused: Bool

    var body: some View {
        let fontSize = size ?? style.size
        let lineH = fontSize * (style.lineHeight ?? 1.43)
        let fieldH = lineH + TimeItComponent.fieldPaddingY * 2
        let floated = focused || !text.isEmpty
        let labelSize = TimeItTextStyles.body.size
        let floatScale: CGFloat = 0.75
        let labelH = labelSize * 1.3
        // Flutter reserves no space for the label overhang (it straddles the top border).
        let topInset: CGFloat = 0
        let labelWidth = label.map { FontBook.measure($0, stem: "PlusJakartaSans-Medium", size: labelSize * floatScale) } ?? 0
        let gapW: CGFloat = floated ? labelWidth + 8 : 0
        let labelX = TimeItComponent.fieldPaddingX
        let shape = RoundedRectangle(cornerRadius: TimeItPrimitive.radiusMd, style: .continuous)
        let borderW = focused ? TimeItComponent.fieldBorderWidth * 2 : TimeItComponent.fieldBorderWidth
        let borderColor = focused ? colors.accent : colors.line.opacity(enabled ? 1 : 0.5)

        ZStack(alignment: .topLeading) {
            TextField("", text: $text)
                .font(FontBook.font(family: style.family, weight: style.weight, size: fontSize))
                .foregroundColor(colors.fg)
                .tint(colors.accent)
                .keyboardType(keyboard)
                .submitLabel(.done)
                .autocorrectionDisabled(keyboard != .default)
                .focused($focused)
                .disabled(!enabled)
                .onSubmit { onSubmit?() }
                .accessibilityLabel(label ?? "")
                .frame(height: lineH)
                .padding(.horizontal, TimeItComponent.fieldPaddingX)
                .frame(height: fieldH)
            if let hint, text.isEmpty, floated {
                TimeItText(text: hint, style: style, color: colors.mute, size: fontSize)
                    .padding(.horizontal, TimeItComponent.fieldPaddingX)
                    .frame(height: fieldH)
                    .allowsHitTesting(false)
            }
            if let label {
                TimeItText(
                    text: label, style: TimeItTextStyles.body,
                    color: focused ? colors.accent : colors.fg.opacity(0.8)
                )
                .fixedSize()
                .scaleEffect(floated ? floatScale : 1, anchor: .topLeading)
                .offset(x: labelX, y: floated ? -(labelH * floatScale) / 2 : (fieldH - labelH) / 2)
                .allowsHitTesting(false)
            }
        }
        .frame(height: fieldH, alignment: .topLeading)
        .background(shape.fill(fillColor ?? Color.clear))
        .overlay(
            shape.strokeBorder(borderColor, lineWidth: borderW)
                .mask(
                    Rectangle().fill(Color.black)
                        .overlay(alignment: .topLeading) {
                            Rectangle().fill(Color.black)
                                .frame(width: gapW, height: 8)
                                .offset(x: labelX - 4, y: -4)
                                .blendMode(.destinationOut)
                        }
                        .compositingGroup()
                )
        )
        .contentShape(Rectangle())
        .onTapGesture { if enabled { focused = true } }
        .padding(.top, topInset)
        .animation(.easeOut(duration: 0.15), value: floated)
        .onAppear {
            if autofocus {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { focused = true }
            }
        }
        .onChange(of: focused) { isFocused in
            if isFocused && selectAllOnFocus {
                DispatchQueue.main.async {
                    UIApplication.shared.sendAction(#selector(UIResponder.selectAll(_:)), to: nil, from: nil, for: nil)
                }
            }
        }
    }
}

// MARK: Snackbar

private struct SnackbarLayer: View {
    @Environment(\.timeIt) private var colors
    @Binding var message: String?

    var body: some View {
        let p = colors.p
        ZStack(alignment: .bottom) {
            Color.clear.allowsHitTesting(false)
            if let shown = message {
                TimeItText(text: shown, style: TimeItTextStyles.body, color: colors.color(p.snackbarColorLabel))
                    .padding(.horizontal, TimeItComponent.snackbarPaddingX)
                    .padding(.vertical, TimeItComponent.snackbarPaddingY)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .background(colors.color(p.snackbarColorBackground).ignoresSafeArea(edges: .bottom))
                    .transition(.move(edge: .bottom))
            }
        }
        .animation(.easeOut(duration: 0.25), value: message)
        .task(id: message) {
            guard message != nil else { return }
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            if !Task.isCancelled { message = nil }
        }
    }
}

extension View {
    /// Fixed-to-bottom snackbar (full width, 4 s).
    func timeItSnackbar(message: Binding<String?>) -> some View {
        overlay(SnackbarLayer(message: message))
    }
}

// MARK: Frame capture

extension View {
    /// Keeps [frame] equal to this view's frame in window coordinates (for anchoring menus).
    func captureGlobalFrame(_ frame: Binding<CGRect>) -> some View {
        background(
            GeometryReader { geo in
                Color.clear
                    .onAppear { frame.wrappedValue = geo.frame(in: .global) }
                    .onChange(of: geo.frame(in: .global)) { frame.wrappedValue = $0 }
            }
        )
    }
}
