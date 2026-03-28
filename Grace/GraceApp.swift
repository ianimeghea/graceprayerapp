import SwiftUI

@main
struct GraceApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .environment(\.appTheme, appState.settings.accentTheme)
        }
    }
}
