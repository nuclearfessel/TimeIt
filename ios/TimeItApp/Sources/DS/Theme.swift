import SwiftUI
import TimeItDS

/// Colors for the active theme, under the same names as the Compose
/// `TimeItColorScheme` and Flutter `TimeItColorSemantic`.
struct TimeItScheme {
    let dark: Bool
    let p: TimeItPalette

    var bg: Color { Color(argb: p.colorBg) }
    var surface: Color { Color(argb: p.colorSurface) }
    var surfaceElevated: Color { Color(argb: p.colorSurfaceElevated) }
    var line: Color { Color(argb: p.colorLine) }
    var border: Color { Color(argb: p.colorBorder) }
    var fg: Color { Color(argb: p.colorFg) }
    var mute: Color { Color(argb: p.colorMute) }
    var accent: Color { Color(argb: p.colorAccent) }
    var onAccent: Color { Color(argb: p.colorOnAccent) }
    var error: Color { Color(argb: p.colorError) }
    var phaseStandby: Color { Color(argb: p.colorPhaseStandby) }
    var phaseWork: Color { Color(argb: p.colorPhaseWork) }
    var phaseRest: Color { Color(argb: p.colorPhaseRest) }
    var phaseComplete: Color { Color(argb: p.colorPhaseComplete) }
    var pressOnAccent: Color { Color(argb: p.colorOverlayPressOnAccent) }
    var pressOnSurface: Color { Color(argb: p.colorOverlayPressOnSurface) }
    var onChrome: Color { Color(argb: p.colorOnChrome) }
    var onChromeInk: Color { Color(argb: p.colorOnChromeInk) }

    /// Any palette entry as a Color (component tokens such as `sheetColorBackground`).
    func color(_ argb: UInt32) -> Color { Color(argb: argb) }

    static let light = TimeItScheme(dark: false, p: TimeItColors.light)
    static let darkScheme = TimeItScheme(dark: true, p: TimeItColors.dark)
}

private struct TimeItSchemeKey: EnvironmentKey {
    static let defaultValue = TimeItScheme.darkScheme
}

extension EnvironmentValues {
    var timeIt: TimeItScheme {
        get { self[TimeItSchemeKey.self] }
        set { self[TimeItSchemeKey.self] = newValue }
    }
}
