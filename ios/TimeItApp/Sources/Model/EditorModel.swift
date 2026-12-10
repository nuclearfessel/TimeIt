import SwiftUI
import TimeItCore

/// Wraps the shared EditorDraft and republishes its timer to SwiftUI.
final class EditorModel: ObservableObject {
    let draft: EditorDraft
    @Published private(set) var timer: WorkoutTimer
    private var watcher: FlowWatcher<AnyObject>?

    init(timer: WorkoutTimer, isNew: Bool) {
        let draft = EditorDraft(initial: timer, isNew: isNew)
        self.draft = draft
        self.timer = draft.current
        watcher = FlowWatcher<AnyObject>(flow: draft.timer, scope: IosBridgeKt.mainScope()) { [weak self] value in
            if let t = value as? WorkoutTimer { self?.timer = t }
        }
    }

    var isNew: Bool { draft.isNew }

    deinit { watcher?.cancel() }
}
