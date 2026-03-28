import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.appTheme) var theme
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: appState.selectedTab == 0 ? "house.fill" : "house")
                }
                .tag(0)

            PrayView()
                .tabItem {
                    Label("Pray", systemImage: appState.selectedTab == 1 ? "hands.sparkles.fill" : "hands.sparkles")
                }
                .tag(1)

            JournalView()
                .tabItem {
                    Label("Journal", systemImage: appState.selectedTab == 2 ? "book.fill" : "book")
                }
                .tag(2)

            ScriptureView()
                .tabItem {
                    Label("Scripture", systemImage: appState.selectedTab == 3 ? "book.closed.fill" : "book.closed")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: appState.selectedTab == 4 ? "person.fill" : "person")
                }
                .tag(4)
        }
        .tint(theme.primary)
        .onChange(of: appState.selectedTab) {
            GraceHaptics.selection()
        }
        .onAppear { applyTabBarAppearance() }
        .onChange(of: colorScheme) { applyTabBarAppearance() }
    }

    private func applyTabBarAppearance() {
        let isDark = colorScheme == .dark
        let bg = isDark
            ? UIColor(red: 0.102, green: 0.059, blue: 0.031, alpha: 1)  // #1A0F08
            : UIColor(red: 0.984, green: 0.957, blue: 0.910, alpha: 1)  // #FBF4E8

        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = bg

        // Subtle top separator
        appearance.shadowColor = isDark
            ? UIColor.white.withAlphaComponent(0.06)
            : UIColor.black.withAlphaComponent(0.08)

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}
