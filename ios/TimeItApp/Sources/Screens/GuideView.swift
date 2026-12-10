import SwiftUI
import TimeItCore
import TimeItDS

private struct ScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

/// In-app user guide. The words come from the shared GuideContent so Android shows the same text.
struct GuideView: View {
    @Environment(\.timeIt) private var colors
    @EnvironmentObject private var overlays: Overlays
    let onBack: () -> Void

    @State private var offset: CGFloat = 0
    @State private var jumpFrame: CGRect = .zero
    @State private var snack: String?

    private var showBackToTop: Bool { offset >= 120 }

    var body: some View {
        let sections = IosBridgeKt.guideSections()
        ZStack(alignment: .bottomTrailing) {
            VStack(spacing: 0) {
                TimeItScreenBar(title: "User guide", onBack: onBack) {}
                ScrollViewReader { proxy in
                    VStack(spacing: 0) {
                        jumpBar(proxy: proxy)
                        ScrollView {
                            VStack(alignment: .leading, spacing: 0) {
                                Color.clear.frame(height: 0).id("top")
                                TimeItText(
                                    text: IosBridgeKt.guideTitle(), style: TimeItTextStyles.header,
                                    color: colors.fg, size: 28
                                )
                                Spacer().frame(height: 8)
                                GuideBodyText(text: IosBridgeKt.guideIntro(), color: colors.mute)
                                Spacer().frame(height: 16)
                                PhaseLegend()
                                Spacer().frame(height: 28)
                                ForEach(Array(sections.enumerated()), id: \.offset) { _, section in
                                    SectionView(section: section, onLink: openUrl)
                                        .id(section.id)
                                }
                            }
                            .padding(EdgeInsets(
                                top: 12, leading: 16,
                                bottom: 32 + (showBackToTop ? 64 : 0), trailing: 16
                            ))
                            .background(
                                GeometryReader { geo in
                                    Color.clear.preference(
                                        key: ScrollOffsetKey.self,
                                        value: -geo.frame(in: .named("guideScroll")).minY
                                    )
                                }
                            )
                        }
                        .coordinateSpace(name: "guideScroll")
                        .onPreferenceChange(ScrollOffsetKey.self) { offset = $0 }
                        .overlay(alignment: .bottomTrailing) {
                            if showBackToTop {
                                BackToTopButton {
                                    withAnimation(.timingCurve(0.33, 1, 0.68, 1, duration: 0.32)) {
                                        proxy.scrollTo("top", anchor: .top)
                                    }
                                }
                                .padding(.trailing, 20)
                                .padding(.bottom, 20)
                            }
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(colors.bg.ignoresSafeArea())
        .timeItSnackbar(message: $snack)
    }

    private func jumpBar(proxy: ScrollViewProxy) -> some View {
        let shape = RoundedRectangle(cornerRadius: TimeItPrimitive.radiusMd, style: .continuous)
        let open = overlays.menu?.ownerId == "guide-jump"
        return VStack(spacing: 0) {
            HStack(spacing: 12) {
                TimeItText(
                    text: "On this page", style: TimeItTextStyles.body, color: colors.mute,
                    size: 11.5, weight: 600, tracking: 0.7
                )
                Button(action: { toggleJump(proxy) }) {
                    HStack(spacing: 0) {
                        TimeItText(text: "Jump to section", style: TimeItTextStyles.body, color: colors.fg)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        TimeItGlyph(icon: .expandMore, color: colors.mute)
                    }
                    .padding(.leading, 12)
                    .padding(.trailing, 8)
                    .frame(height: 44)
                    .background(shape.fill(mixColors(colors.bg, colors.surface, 0.12)))
                    .overlay(shape.stroke(open ? colors.phaseWork.opacity(0.7) : colors.line, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressOverlayStyle(radius: TimeItPrimitive.radiusMd, press: colors.pressOnSurface))
                .captureGlobalFrame($jumpFrame)
            }
            .padding(EdgeInsets(top: 10, leading: 16, bottom: 12, trailing: 16))
            Rectangle().fill(colors.line).frame(height: 1)
        }
        .background(colors.surface)
    }

    private func toggleJump(_ proxy: ScrollViewProxy) {
        if overlays.menu?.ownerId == "guide-jump" {
            overlays.menu = nil
            return
        }
        overlays.menu = MenuState(
            ownerId: "guide-jump", anchor: jumpFrame, below: true, matchWidth: jumpFrame.width,
            entries: IosBridgeKt.guideJumps().map { jump in
                MenuEntry(label: jump.label, color: nil) {
                    withAnimation(.timingCurve(0.33, 1, 0.68, 1, duration: 0.32)) {
                        proxy.scrollTo(jump.id, anchor: UnitPoint(x: 0.5, y: 0.02))
                    }
                }
            }
        )
    }

    private func openUrl(_ url: String) {
        guard let u = URL(string: url) else { return }
        UIApplication.shared.open(u) { ok in
            if !ok { snack = "Could not open link." }
        }
    }
}

private struct GuideBodyText: View {
    let text: String
    var color: Color

    var body: some View {
        TimeItText(
            text: text, style: TimeItTextStyles.body, color: color,
            size: 14, weight: 500, lineHeight: 1.45, tracking: 0.25
        )
    }
}

/// Bold lead followed by a regular detail, as one wrapped paragraph.
private struct LeadText: View {
    @Environment(\.timeIt) private var colors
    let lead: String
    let detail: String

    var body: some View {
        (
            Text(lead)
                .font(FontBook.font(family: .body, weight: 700, size: 14))
            + Text(detail)
                .font(FontBook.font(family: .body, weight: 500, size: 14))
        )
        .tracking(0.25)
        .foregroundColor(colors.fg)
        .lineSpacing(14 * (1.45 - 1.25))
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct PhaseLegend: View {
    @Environment(\.timeIt) private var colors

    var body: some View {
        HStack(spacing: 16) {
            ForEach(Array(IosBridgeKt.phaseTypes().enumerated()), id: \.offset) { _, type in
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 3).fill(colors.phaseColor(type)).frame(width: 12, height: 12)
                    TimeItText(
                        text: type.label, style: TimeItTextStyles.body, color: colors.mute,
                        size: 13, weight: 600, tracking: 0.25
                    )
                }
            }
            Spacer(minLength: 0)
        }
    }
}

private struct SectionView: View {
    @Environment(\.timeIt) private var colors
    let section: GuideSection
    let onLink: (String) -> Void

    var body: some View {
        let tint = colors.phaseColor(section.phase)
        VStack(alignment: .leading, spacing: 0) {
            RoundedRectangle(cornerRadius: 2).fill(tint).frame(height: 3)
            Spacer().frame(height: 12)
            TimeItText(
                text: section.phaseLabel.uppercased(), style: TimeItTextStyles.body, color: tint,
                size: 11, weight: 700, tracking: 1.2
            )
            Spacer().frame(height: 4)
            TimeItText(text: section.title, style: TimeItTextStyles.header, color: colors.fg, size: 22)
            Spacer().frame(height: 12)
            ForEach(Array(section.blocks.enumerated()), id: \.offset) { _, block in
                BlockView(block: block, onLink: onLink)
            }
        }
        .padding(.bottom, 36)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct BlockView: View {
    @Environment(\.timeIt) private var colors
    let block: GuideBlock
    let onLink: (String) -> Void

    var body: some View {
        switch block.kind {
        case GuideKind.space:
            Spacer().frame(height: CGFloat(block.height))
        case GuideKind.body:
            GuideBodyText(text: block.text, color: colors.fg)
                .frame(maxWidth: .infinity, alignment: .leading)
        case GuideKind.subhead:
            TimeItText(text: block.text, style: TimeItTextStyles.header, color: colors.fg, size: 17)
                .padding(.bottom, 8)
        case GuideKind.bullets:
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(block.items.enumerated()), id: \.offset) { _, item in
                    BulletRow { GuideBodyText(text: item, color: colors.fg) }
                }
            }
        case GuideKind.numbered:
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(block.items.enumerated()), id: \.offset) { i, item in
                    HStack(alignment: .top, spacing: 0) {
                        TimeItText(
                            text: "\(i + 1).", style: TimeItTextStyles.body, color: colors.mute,
                            size: 14, weight: 700, lineHeight: 1.45, tracking: 0.25
                        )
                        .frame(width: 22, alignment: .leading)
                        GuideBodyText(text: item, color: colors.fg)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.bottom, 8)
                }
            }
        case GuideKind.bullet:
            BulletRow { LeadText(lead: block.text, detail: block.detail) }
        case GuideKind.phaseBullet:
            HStack(alignment: .top, spacing: 10) {
                RoundedRectangle(cornerRadius: 3)
                    .fill(block.phase.map { colors.phaseColor($0) } ?? colors.mute)
                    .frame(width: 12, height: 12)
                    .padding(.top, 3)
                LeadText(lead: block.text, detail: block.detail)
            }
            .padding(.bottom, 8)
        case GuideKind.shot:
            ShotView(block: block)
        case GuideKind.link:
            Button(action: { onLink(block.url) }) {
                TimeItText(text: block.text, style: TimeItTextStyles.body, color: colors.color(colors.p.colorLink), weight: 500)
                    .padding(.horizontal, 4)
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressOverlayStyle(radius: timeItControlRadius, press: colors.pressOnSurface))
            .frame(maxWidth: .infinity, alignment: .leading)
        case GuideKind.miniStrip:
            MiniStrip()
        case GuideKind.legend:
            PhaseLegend()
        default:
            EmptyView()
        }
    }
}

private struct BulletRow<Content: View>: View {
    @Environment(\.timeIt) private var colors
    @ViewBuilder let content: () -> Content

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Circle().fill(colors.mute).frame(width: 5, height: 5).padding(.top, 7)
            content().frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.bottom, 8)
    }
}

private struct MiniStrip: View {
    @Environment(\.timeIt) private var colors
    private let chips: [(String, PhaseType)] = [
        ("R1 Standby", PhaseType.standby), ("R1 Work", PhaseType.work), ("R1 Rest", PhaseType.rest),
        ("R2 Work", PhaseType.work), ("R2 Rest", PhaseType.rest),
    ]

    var body: some View {
        // Wraps like Flutter's Wrap: fixed rows are enough for five chips on a phone width.
        WrapLayout(spacing: 6) {
            ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in
                TimeItText(
                    text: chip.0, style: TimeItTextStyles.body, color: .white,
                    size: 12, weight: 700, tracking: 0.25
                )
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: TimeItPrimitive.radiusMd, style: .continuous)
                        .fill(colors.phaseColor(chip.1))
                )
            }
        }
    }
}

/// Minimal flow layout (iOS 16 Layout protocol).
private struct WrapLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0, maxW: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > 0 && x + s.width > width {
                y += rowH + spacing
                x = 0
                rowH = 0
            }
            x += s.width + spacing
            rowH = Swift.max(rowH, s.height)
            maxW = Swift.max(maxW, x - spacing)
        }
        return CGSize(width: maxW, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for v in subviews {
            let s = v.sizeThatFits(.unspecified)
            if x > bounds.minX && x + s.width > bounds.maxX {
                y += rowH + spacing
                x = bounds.minX
                rowH = 0
            }
            v.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            x += s.width + spacing
            rowH = Swift.max(rowH, s.height)
        }
    }
}

private struct ShotView: View {
    @Environment(\.timeIt) private var colors
    let block: GuideBlock

    var body: some View {
        let name = "Guide-" + block.asset + (block.themed ? (colors.dark ? "-dark" : "-light") : "")
        let aspect: CGFloat = block.wide ? 2772.0 / 1272.0 : 1272.0 / 2752.0
        let maxWidth: CGFloat = block.wide ? 560 : 280
        let shape = RoundedRectangle(cornerRadius: TimeItPrimitive.radiusMd, style: .continuous)
        VStack(spacing: 8) {
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
                .aspectRatio(aspect, contentMode: .fit)
                .background(colors.surface)
                .clipShape(shape)
                .overlay(shape.stroke(colors.line, lineWidth: 1))
                .frame(maxWidth: maxWidth)
                .frame(maxWidth: .infinity)
                .accessibilityLabel(block.text)
            TimeItText(
                text: block.text, style: TimeItTextStyles.body, color: colors.mute,
                alignment: .center, size: 12, weight: 500, lineHeight: 1.35, tracking: 0.25
            )
            .frame(maxWidth: .infinity)
        }
    }
}

private struct BackToTopButton: View {
    @Environment(\.timeIt) private var colors
    let action: () -> Void

    var body: some View {
        // Ink fill + white label + work border in both themes, like the site.
        let ink = Color(argb: TimeItColors.light.colorFg)
        let shape = RoundedRectangle(cornerRadius: timeItControlRadius, style: .continuous)
        Button(action: action) {
            TimeItText(
                text: "Back to top", style: TimeItTextStyles.button, color: colors.onChrome,
                size: 14, weight: 700, tracking: 0.3
            )
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(shape.fill(ink))
            .overlay(shape.stroke(colors.phaseWork, lineWidth: 2))
            .shadow(color: Color.black.opacity(0.28), radius: 8, x: 0, y: 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressOverlayStyle(radius: timeItControlRadius, press: colors.pressOnAccent))
    }
}
