import SwiftUI
import TimeItCore

@main
struct TimeItApp: App {
    @StateObject private var model = AppModel()

    init() {
        FontBook.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(model)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var app: AppModel
    /// Id of the timer being run, or nil for Home.
    @State private var runId: String?

    var body: some View {
        let scheme = app.isDark ? TimeItScheme.darkScheme : TimeItScheme.light
        let running = app.timers.first { $0.id == runId }
        ZStack {
            scheme.bg.ignoresSafeArea()
            if let running {
                RunView(timer: running, app: app) { runId = nil }
                    .id(running.id)
            } else {
                HomeView { runId = $0.id }
            }
        }
        .environment(\.timeIt, scheme)
        .preferredColorScheme(app.isDark ? .dark : .light)
    }
}
