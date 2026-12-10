import Foundation
import TimeItCore

#if DEBUG
/// Debug-only launch arguments so CI can open a screen on the simulator and
/// capture it (there is no UI-test target yet).
///   -timeit-theme light|dark      set the appearance
///   -timeit-seed                  add two sample timers when the list is empty
///   -timeit-route <name>          home | settings | guide | editor-simple | editor-advanced | run
///   -timeit-open <name>           home: menu | newtimer | rename | delete
///                                 editor: phase | duration | rounds | roundname | snack
enum ScreenshotHarness {
    private static func value(after flag: String) -> String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
        return args[i + 1]
    }

    static var route: String? { value(after: "-timeit-route") }
    static var open: String? { value(after: "-timeit-open") }

    static func prepare(_ app: AppModel) {
        if let theme = value(after: "-timeit-theme") {
            app.settingsRepo.setAppearance(value: theme == "light" ? AppAppearance.light : AppAppearance.dark)
        }
        if ProcessInfo.processInfo.arguments.contains("-timeit-seed"), app.timers.isEmpty {
            let simple = IosBridgeKt.renameTimer(timer: IosBridgeKt.makeSimpleTimer(), name: "Tabata")
            let advanced = IosBridgeKt.renameTimer(timer: IosBridgeKt.makeAdvancedTimer(), name: "Advanced timer")
            app.timerRepo.upsert(timer: simple)
            app.timerRepo.upsert(timer: advanced)
        }
    }
}
#endif
