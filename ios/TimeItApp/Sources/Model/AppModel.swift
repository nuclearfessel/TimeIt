import SwiftUI
import TimeItCore

/// Holds the shared repositories and republishes their state to SwiftUI.
final class AppModel: ObservableObject {
    private let store = FlutterCompatStore()
    let settingsRepo: SettingsRepository
    let timerRepo: TimerRepository
    private let scope = IosBridgeKt.mainScope()
    /// Plays tone previews from Settings (separate from a run's cue output).
    lazy var previewCues = IosCueOutput()
    private var watchers: [FlowWatcher<AnyObject>] = []

    @Published private(set) var settings: TimeItCore.Settings
    @Published private(set) var timers: [WorkoutTimer] = []

    init() {
        let settingsRepo = SettingsRepository(store: store)
        settingsRepo.load()
        let timerRepo = IosBridgeKt.createTimerRepository(store: store)
        timerRepo.load()
        self.settingsRepo = settingsRepo
        self.timerRepo = timerRepo
        self.settings = settingsRepo.current
        self.timers = (timerRepo.timers.value as? [WorkoutTimer]) ?? []

        watchers.append(FlowWatcher<AnyObject>(flow: settingsRepo.state, scope: scope) { [weak self] value in
            if let s = value as? TimeItCore.Settings { self?.settings = s }
        })
        watchers.append(FlowWatcher<AnyObject>(flow: timerRepo.timers, scope: scope) { [weak self] value in
            self?.timers = (value as? [WorkoutTimer]) ?? []
        })
    }

    var isDark: Bool { settings.appearance == AppAppearance.dark }
}
