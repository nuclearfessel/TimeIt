import SwiftUI
import TimeItCore

@main
struct TimeItApp: App {
    @StateObject private var model = AppModel()

    init() {
        #if DEBUG
        ScreenshotHarness.resetIfRequested()
        #endif
        FontBook.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView().environmentObject(model)
        }
    }
}

private enum Route: Equatable {
    case home, settings, editor, guide
}

struct RootView: View {
    @EnvironmentObject private var app: AppModel
    @StateObject private var overlays = Overlays()
    @State private var route: Route = .home
    /// Id of the timer being run, or nil.
    @State private var runId: String?
    @State private var editor: EditorModel?

    var body: some View {
        let scheme = app.isDark ? TimeItScheme.darkScheme : TimeItScheme.light
        let running = app.timers.first { $0.id == runId }
        ZStack {
            scheme.bg.ignoresSafeArea()
            if let running {
                RunView(timer: running, app: app) { runId = nil }
                    .id(running.id)
            } else {
                switch route {
                case .home:
                    HomeView(
                        onRun: { runId = $0.id },
                        onSettings: { route = .settings },
                        onCreate: { kind in
                            let timer = kind == TimerKind.simple
                                ? IosBridgeKt.makeSimpleTimer() : IosBridgeKt.makeAdvancedTimer()
                            editor = EditorModel(timer: timer, isNew: true)
                            route = .editor
                        },
                        onEdit: { timer in
                            editor = EditorModel(timer: timer, isNew: false)
                            route = .editor
                        }
                    )
                case .settings:
                    SettingsView(onBack: { route = .home }, onGuide: { route = .guide })
                case .guide:
                    GuideView(onBack: { route = .settings })
                case .editor:
                    if let editor {
                        EditorView(
                            model: editor,
                            onSave: { saved in
                                app.timerRepo.upsert(timer: saved)
                                self.editor = nil
                                route = .home
                            },
                            onBack: {
                                self.editor = nil
                                route = .home
                            }
                        )
                    }
                }
            }
            MenuHost()
        }
        .environmentObject(overlays)
        #if DEBUG
        .onAppear { applyHarness() }
        #endif
        .environment(\.timeIt, scheme)
        .preferredColorScheme(app.isDark ? .dark : .light)
    }

    #if DEBUG
    /// Opens the screen named by `-timeit-route` (CI screenshots only).
    private func applyHarness() {
        ScreenshotHarness.prepare(app)
        switch ScreenshotHarness.route {
        case "settings": route = .settings
        case "guide": route = .guide
        case "editor-simple":
            editor = EditorModel(timer: IosBridgeKt.makeSimpleTimer(), isNew: true)
            route = .editor
        case "editor-advanced":
            editor = EditorModel(timer: IosBridgeKt.makeAdvancedTimer(), isNew: true)
            route = .editor
        case "run":
            DispatchQueue.main.async { runId = app.timers.first?.id }
        default: break
        }
    }
    #endif
}