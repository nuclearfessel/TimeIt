import CoreText
import SwiftUI
import TimeItDS

/// Registers the bundled fonts at launch and resolves their PostScript names,
/// so text styles do not depend on guessed names.
enum FontBook {
    private static var postScript: [String: String] = [:]

    private static let files = [
        "HeptaSlab-Regular", "HeptaSlab-Medium", "HeptaSlab-SemiBold", "HeptaSlab-Bold",
        "PlusJakartaSans-Regular", "PlusJakartaSans-Medium", "PlusJakartaSans-SemiBold", "PlusJakartaSans-Bold",
        "material_symbols_outlined",
    ]

    static func register() {
        for stem in files {
            guard let url = Bundle.main.url(forResource: stem, withExtension: "ttf") else { continue }
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            if let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
               let first = descriptors.first,
               let name = CTFontDescriptorCopyAttribute(first, kCTFontNameAttribute) as? String {
                postScript[stem] = name
            }
        }
    }

    static func name(_ stem: String) -> String { postScript[stem] ?? stem }

    private static func weightName(_ weight: Int) -> String {
        switch weight {
        case ..<450: return "Regular"
        case ..<550: return "Medium"
        case ..<650: return "SemiBold"
        default: return "Bold"
        }
    }

    static func font(family: TimeItFontFamily, weight: Int, size: CGFloat) -> Font {
        let prefix = family == .display ? "HeptaSlab-" : "PlusJakartaSans-"
        return Font.custom(name(prefix + weightName(weight)), fixedSize: size)
    }

    /// Material Symbols Outlined with the variable axes Flutter uses: FILL, wght, GRAD 0, opsz 48.
    static func symbols(size: CGFloat, fill: CGFloat, weight: Int) -> Font {
        let base = CTFontDescriptorCreateWithNameAndSize(name("material_symbols_outlined") as CFString, size)
        let axes: [NSNumber: NSNumber] = [
            NSNumber(value: 0x4649_4C4C): NSNumber(value: Double(fill)), // FILL
            NSNumber(value: 0x7767_6874): NSNumber(value: weight), // wght
            NSNumber(value: 0x4752_4144): NSNumber(value: 0), // GRAD
            NSNumber(value: 0x6F70_737A): NSNumber(value: 48), // opsz
        ]
        let descriptor = CTFontDescriptorCreateCopyWithAttributes(
            base,
            [kCTFontVariationAttribute: axes] as CFDictionary
        )
        return Font(CTFontCreateWithFontDescriptor(descriptor, size, nil))
    }
}

/// A string drawn with a generated token text style.
struct TimeItText: View {
    let text: String
    let style: TimeItTextStyle
    var color: Color
    var alignment: TextAlignment = .leading
    /// Overrides the style size (run digits scale with the screen).
    var size: CGFloat?
    /// Per-use overrides, for the few places the Flutter app tweaks a base style.
    var weight: Int?
    var lineHeight: CGFloat?
    var tracking: CGFloat?
    var lineLimit: Int?

    var body: some View { content() }

    private func content() -> some View {
        let fontSize = size ?? style.size
        var t = Text(text)
            .font(FontBook.font(family: style.family, weight: weight ?? style.weight, size: fontSize))
            .foregroundColor(color)
        // Flutter text that sets no letter spacing / line height inherits Material bodyMedium
        // (0.25 tracking, 1.43 line height); the Flutter app relies on it everywhere.
        t = t.tracking(tracking ?? style.letterSpacing ?? 0.25)
        if style.tabularFigures { t = t.monospacedDigit() }
        // Line height is a multiple of the size; the font's own line height is ~1.25.
        let extra = max(0, fontSize * ((lineHeight ?? style.lineHeight ?? 1.43) - 1.25))
        return t.lineSpacing(extra).multilineTextAlignment(alignment).lineLimit(lineLimit)
    }
}

/// Flutter's default Material body text (what unstyled `Text` uses): Jakarta Medium 14, tracking 0.25, line 20.
struct MaterialBodyText: View {
    let text: String
    var color: Color
    var size: CGFloat = 14
    var lineHeight: CGFloat = 20.0 / 14.0
    var tracking: CGFloat = 0.25
    var lineLimit: Int?
    var alignment: TextAlignment = .leading

    var body: some View {
        TimeItText(
            text: text, style: TimeItTextStyles.body, color: color, alignment: alignment,
            size: size, weight: 500, lineHeight: lineHeight, tracking: tracking, lineLimit: lineLimit
        )
    }
}

extension FontBook {
    /// Width of [text] in the named font stem at [size] (used to cut the field label gap).
    static func measure(_ text: String, stem: String, size: CGFloat) -> CGFloat {
        let font = UIFont(name: name(stem), size: size) ?? UIFont.systemFont(ofSize: size)
        return ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }
}