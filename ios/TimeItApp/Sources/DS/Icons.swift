import SwiftUI
import TimeItDS

/// TimeIt icons: Google Material Symbols (Outlined), same glyph names and
/// codepoints as Flutter `TimeItIcons` and Android `TimeItIcon`. Every glyph in
/// the app comes from here; never use other icon sets.
enum TimeItIcon: UInt32 {
    case add = 0xe145
    case remove = 0xe15b
    case close = 0xe5cd
    case settings = 0xe8b8
    case edit = 0xf097
    case delete = 0xe92e
    case copy = 0xe14d
    case dragHandle = 0xe25d
    case lightMode = 0xe518
    case darkMode = 0xe51c
    case guide = 0xea19
    case arrowBack = 0xe5c4
    case expandMore = 0xe5cf
    case chevronRight = 0xe5cc
    case moreHoriz = 0xe5d3
    case moreVert = 0xe5d4
    case play = 0xe037
    case pause = 0xe034
    case skip = 0xe044

    var string: String {
        guard let scalar = UnicodeScalar(rawValue) else { return "" }
        return String(Character(scalar))
    }
}

/// Icons do not follow Dynamic Type, exactly like Flutter's Icon.
struct TimeItGlyph: View {
    let icon: TimeItIcon
    var color: Color
    var size: CGFloat = TimeItComponent.iconSize
    var fill: CGFloat = 0
    var weight: Int = 300

    var body: some View {
        Text(icon.string)
            .font(FontBook.symbols(size: size, fill: fill, weight: weight))
            .foregroundColor(color)
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}
