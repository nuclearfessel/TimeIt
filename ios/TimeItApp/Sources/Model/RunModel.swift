import SwiftUI
import TimeItCore

/// Drives one run on the shared TimerEngine and republishes its state.
final class RunModel: ObservableObject {
    private let output: IosCueOutput
    private let cues: CueController
    let engine: TimerEngine
    private var watcher: FlowWatcher<AnyObject>?

    @Published private(set) var state: EngineState

    init(timer: WorkoutTimer, app: AppModel) {
        let repo = app.settingsRepo
        let output = IosCueOutput()
        let cues = CueController(settings: { repo.current }, output: output)
        self.output = output
        let engine = TimerEngine(
            scope: IosBridgeKt.mainScope(),
            clock: SystemMonotonicClock(),
            settings: { repo.current },
            cues: cues
        )
        engine.load(steps: timer.expand(skipLastRest: repo.current.skipLastRest))
        self.cues = cues
        self.engine = engine
        self.state = engine.state.value as! EngineState

        watcher = FlowWatcher<AnyObject>(flow: engine.state, scope: IosBridgeKt.mainScope()) { [weak self] value in
            if let s = value as? EngineState { self?.state = s }
        }
    }

    func nextStep() -> IntervalStep? {
        engine.stepAt(i: state.index + 1)
    }

    /// Re-evaluates the duck hold after the "Lower music" setting changes.
    func cuesSettingsChanged() {
        cues.onSettingsChanged()
    }

    func shutDown() {
        watcher?.cancel()
        watcher = nil
        engine.dispose()
        output.release()
    }
}
