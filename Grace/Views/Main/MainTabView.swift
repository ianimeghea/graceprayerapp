import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.appTheme) var theme
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem {
                    Label(lm.t("tab.home"), systemImage: appState.selectedTab == 0 ? "house.fill" : "house")
                }
                .tag(0)

            PrayView()
                .tabItem {
                    Label(lm.t("tab.pray"), systemImage: appState.selectedTab == 1 ? "hands.sparkles.fill" : "hands.sparkles")
                }
                .tag(1)

            JournalView()
                .tabItem {
                    Label(lm.t("tab.journal"), systemImage: appState.selectedTab == 2 ? "book.fill" : "book")
                }
                .tag(2)

            ScriptureView()
                .tabItem {
                    Label(lm.t("tab.scripture"), systemImage: appState.selectedTab == 3 ? "book.closed.fill" : "book.closed")
                }
                .tag(3)

            ProfileView()
                .tabItem {
                    Label(lm.t("tab.profile"), systemImage: appState.selectedTab == 4 ? "person.fill" : "person")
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
