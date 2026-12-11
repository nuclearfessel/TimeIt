import SwiftUI
import TimeItCore

@main
struct TimeItApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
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

/// Only the run screen may rotate; every other screen stays portrait.
final class AppDelegate: NSObject, UIApplicationDelegate {
    static var orientationMask: UIInterfaceOrientationMask = .portrait

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        Self.orientationMask
    }

    /// Run screen: portrait and landscape follow the device. Elsewhere: portrait only.
    static func setRunScreen(_ running: Bool) {
        orientationMask = running ? .allButUpsideDown : .portrait
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first else { return }
        scene.windows.first?.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
        if !running {
            scene.requestGeometryUpdate(.iOS(interfaceOrientations: .portrait)) { _ in }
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
        .onChange(of: running != nil) { AppDelegate.setRunScreen($0) }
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