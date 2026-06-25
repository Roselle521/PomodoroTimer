import SwiftUI
import SwiftData

@main
struct PomodoroTimerApp: App {
    init() {
        // Ensure PersistenceController is initialized early
        _ = PersistenceController.shared
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(PersistenceController.shared.container)
        .windowResizability(.contentSize)
    }
}
