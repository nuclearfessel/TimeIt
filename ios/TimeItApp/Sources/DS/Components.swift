import SwiftUI
import TimeItDS

// SwiftUI build of the TimeIt design system. Names, sizes and colors follow the
// Flutter package (packages/timeit_ds), the Compose build and the generated
// tokens, so all three match. Controls are TimeIt's own, not system defaults.

let timeItControlRadius = TimeItPrimitive.radiusMd

/// Press feedback: a translucent overlay clipped to the control's shape.
struct PressOverlayStyle: ButtonStyle {
    let radius: CGFloat
    let press: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(configuration.isPressed ? press : Color.clear)
            )
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

/// The 40x40 container is the icon (and the touch target). A nil action is the disabled look.
struct TimeItIconButton: View {
    @Environment(\.timeIt) private var colors
    let icon: TimeItIcon
    let label: String
    var color: Color?
    var fill: CGFloat = 0
    var weight: Int = 300
    var iconSize: CGFloat = TimeItComponent.iconSize
    var action: (() -> Void)?

    var body: some View {
        Button(action: { action?() }) {
            TimeItGlyph(
                icon: icon, color: action == nil ? colors.mute : (color ?? colors.fg),
                size: iconSize, fill: fill, weight: weight
            )
            .frame(width: TimeItComponent.iconButtonSize, height: TimeItComponent.iconButtonSize)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressOverlayStyle(radius: timeItControlRadius, press: colors.pressOnSurface))
        .disabled(action == nil)
        .accessibilityLabel(label)
    }
}
struct TimeItAppBar<Title: View, Actions: View>: View {
    @Environment(\.timeIt) private var colors
    @ViewBuilder var title: () -> Title
    @ViewBuilder var actions: () -> Actions

    var body: some View {
        HStack(spacing: 0) {
            title().frame(maxWidth: .infinity, alignment: .leading)
            actions()
        }
        .padding(.horizontal, 16)
        .frame(height: TimeItComponent.appBarHeight)
        .background(colors.bg)
    }
}

/// Home app-bar title: brand mark + product name.
struct TimeItBrandTitle: View {
    @Environment(\.timeIt) private var colors

    var body: some View {
        HStack(spacing: 10) {
            Image("TimeItMark")
                .resizable()
                .scaledToFit()
                .frame(width: TimeItComponent.appBarMark, height: TimeItComponent.appBarMark)
                .accessibilityHidden(true)
            TimeItText(text: "TimeIt", style: TimeItTextStyles.header, color: colors.fg)
        }
    }
}

struct TimeItCard<Content: View>: View {
    @Environment(\.timeIt) private var colors
    var padding = EdgeInsets(
        top: TimeItComponent.cardPadding, leading: TimeItComponent.cardPadding,
        bottom: TimeItComponent.cardPadding, trailing: TimeItComponent.cardPadding
    )
    var onTap: (() -> Void)?
    @ViewBuilder var content: () -> Content

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: TimeItComponent.cardRadius, style: .continuous)
        let card = content()
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipShape(shape)
            .background(shape.fill(colors.surface))
            .overlay(shape.stroke(colors.line, lineWidth: TimeItComponent.cardBorderWidth))
        if let onTap {
            Button(action: onTap) { card }
                .buttonStyle(PressOverlayStyle(radius: TimeItComponent.cardRadius, press: colors.pressOnSurface))
        } else {
            card
        }
    }
}

enum TimeItButtonVariant { case filled, outlined, text }

struct TimeItButton: View {
    @Environment(\.timeIt) private var colors
    let label: String
    var variant: TimeItButtonVariant = .filled
    var expanded = false
    var compact = false
    var icon: TimeItIcon?
    var action: (() -> Void)?

    var body: some View {
        let filled = variant == .filled
        let enabled = action != nil
        let shape = RoundedRectangle(cornerRadius: timeItControlRadius, style: .continuous)
        let fg: Color = filled
            ? colors.onAccent.opacity(enabled ? 1 : 0.7)
            : (enabled ? colors.fg : colors.mute)
        Button(action: { action?() }) {
            HStack(spacing: TimeItComponent.buttonGap) {
                if let icon {
                    TimeItGlyph(icon: icon, color: fg, size: 20)
                }
                TimeItText(
                    text: label, style: TimeItTextStyles.button, color: fg,
                    weight: variant == .text ? 500 : nil
                )
            }
            .padding(.horizontal, compact ? 12 : TimeItComponent.buttonPaddingX)
            .padding(.vertical, compact ? 8 : TimeItComponent.buttonPaddingY)
            .frame(minHeight: compact ? 40 : 48)
            .frame(maxWidth: expanded ? .infinity : nil)
            .background(shape.fill(filled ? colors.accent.opacity(enabled ? 1 : 0.4) : Color.clear))
            .overlay(
                shape.stroke(
                    variant == .outlined ? colors.line : Color.clear,
                    lineWidth: TimeItComponent.buttonBorderWidth
                )
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(PressOverlayStyle(
            radius: timeItControlRadius,
            press: filled ? colors.pressOnAccent : colors.pressOnSurface
        ))
        .disabled(!enabled)
    }
}

/// App bar for pushed screens: back button, title, trailing actions.
struct TimeItScreenBar<Actions: View>: View {
    @Environment(\.timeIt) private var colors
    let title: String
    let onBack: () -> Void
    @ViewBuilder var actions: () -> Actions

    var body: some View {
        HStack(spacing: 0) {
            TimeItIconButton(icon: .arrowBack, label: "Back", action: onBack)
            Spacer().frame(width: 16)
            TimeItText(text: title, style: TimeItTextStyles.header, color: colors.fg)
                .frame(maxWidth: .infinity, alignment: .leading)
            actions()
        }
        .padding(.horizontal, 16)
        .frame(height: TimeItComponent.appBarHeight)
        .background(colors.bg)
    }
}
/// Home "New timer" extended floating action button.
struct TimeItFabExtended: View {
    @Environment(\.timeIt) private var colors
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: TimeItComponent.fabGap) {
                TimeItGlyph(icon: .add, color: colors.onAccent)
                TimeItText(text: label, style: TimeItTextStyles.button, color: colors.onAccent)
            }
            .padding(.horizontal, TimeItComponent.fabPaddingX)
            .frame(height: 56)
            .background(
                RoundedRectangle(cornerRadius: timeItControlRadius, style: .continuous).fill(colors.accent)
            )
        }
        .buttonStyle(PressOverlayStyle(radius: timeItControlRadius, press: colors.pressOnAccent))
    }
}

// MARK: Run chrome

enum TimeItOnChromeVariant { case filled, outlined }

/// Run-screen control on a phase-colored field. Filled is an inverted fill
/// (onChrome background, ink label, Hepta); outlined is an outline with an onChrome label.
struct TimeItOnChromeButton: View {
    @Environment(\.timeIt) private var colors
    let label: String
    var variant: TimeItOnChromeVariant = .filled
    var height: CGFloat = TimeItComponent.onChromeHeight
    var action: (() -> Void)?

    var body: some View {
        let enabled = action != nil
        let shape = RoundedRectangle(cornerRadius: timeItControlRadius, style: .continuous)
        Button(action: { action?() }) {
            switch variant {
            case .filled:
                let style = height >= 64
                    ? TimeItTextStyles.onChromePrimaryLarge : TimeItTextStyles.onChromePrimaryCompact
                TimeItText(
                    text: label, style: style,
                    color: enabled ? colors.onChromeInk : colors.onChromeInk.opacity(0.7)
                )
                .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
                .background(shape.fill(enabled ? colors.onChrome : colors.onChrome.opacity(0.4)))
            case .outlined:
                TimeItText(
                    text: label, style: TimeItTextStyles.onChromeSecondary,
                    color: colors.onChrome.opacity(enabled ? 1 : 0.4)
                )
                .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
                .overlay(
                    shape.stroke(colors.onChrome.opacity(0.55), lineWidth: TimeItComponent.onChromeBorderWidth)
                )
            }
        }
        .buttonStyle(PressOverlayStyle(
            radius: timeItControlRadius,
            press: variant == .filled ? colors.onChromeInk.opacity(0.18) : colors.onChrome.opacity(0.14)
        ))
        .disabled(!enabled)
    }
}

/// Run phase bar: white indicator on a translucent white track.
struct TimeItRunProgress: View {
    @Environment(\.timeIt) private var colors
    let value: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(colors.onChrome.opacity(0.2))
                Rectangle()
                    .fill(colors.onChrome)
                    .frame(width: geo.size.width * CGFloat(min(max(value, 0), 1)))
            }
        }
        .frame(height: TimeItComponent.progressRunHeight)
        .clipShape(RoundedRectangle(cornerRadius: timeItControlRadius, style: .continuous))
    }
}
