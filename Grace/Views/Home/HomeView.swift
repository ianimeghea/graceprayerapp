import SwiftUI

struct HomeView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme
    @State private var selectedPrayer: Prayer? = nil
    @State private var headerAppeared: Bool = false
    @State private var cardsAppeared: Bool = false

    private var localizedGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let base: String
        switch hour {
        case 5..<12:  base = lm.t("greeting.morning")
        case 12..<17: base = lm.t("greeting.afternoon")
        default:      base = lm.t("greeting.evening")
        }
        let name = appState.userProfile.name
        return name.isEmpty ? base : "\(base), \(name)"
    }

    private var todayVerse: BibleVerse { lm.todayVerse() }

    private var suggestedPrayer: Prayer? {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 {
            return lm.prayers(for: .morning).first
        } else if hour < 17 {
            return lm.prayers(for: .guidance).first
        } else {
            return lm.prayers(for: .evening).first
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                (colorScheme == .dark ? Color.graceNight : Color(hex: "#FBF4E8"))
                    .ignoresSafeArea()

                // Warm gradient overlay
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [theme.primary.opacity(0.08), Color.clear]
                        : [theme.secondary.opacity(0.25), Color.clear],
                    startPoint: .top,
                    endPoint: .center
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {

                        // MARK: Header
                        HomeHeaderView(
                            greeting: localizedGreeting,
                            timeIcon: appState.timeOfDayIcon,
                            theme: theme,
                            prayedToday: appState.prayedToday,
                            streak: appState.currentStreak,
                            isPremium: appState.isPremium,
                            prayedTodayLabel: lm.t("home.prayed_today"),
                            streakLabel: lm.t("home.day_streak"),
                            prayerAwaitsLabel: lm.t("home.prayer_awaits")
                        )
                        .offset(y: headerAppeared ? 0 : -20)
                        .opacity(headerAppeared ? 1 : 0)

                        // MARK: Daily Verse Card
                        DailyVerseCard(verse: todayVerse, theme: theme) {
                            withAnimation { appState.selectedTab = 3 }
                        }
                            .padding(.horizontal, 20)
                            .offset(y: cardsAppeared ? 0 : 20)
                            .opacity(cardsAppeared ? 1 : 0)

                        // MARK: Streak + Stats Row
                        HStack(spacing: 14) {
                            if appState.isPremium {
                                StatCard(
                                    icon: "flame.fill",
                                    value: "\(appState.currentStreak)",
                                    label: lm.t("home.stat.streak"),
                                    color: .orange,
                                    theme: theme
                                )
                            } else {
                                Button { appState.showingPaywall = true } label: {
                                    StatCard(
                                        icon: "lock.fill",
                                        value: "—",
                                        label: lm.t("home.stat.streak"),
                                        color: .orange.opacity(0.45),
                                        theme: theme
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                            StatCard(
                                icon: "clock.fill",
                                value: "\(appState.totalPrayerMinutes)",
                                label: lm.t("home.stat.mins"),
                                color: theme.primary,
                                theme: theme
                            )
                            StatCard(
                                icon: "heart.fill",
                                value: "\(appState.prayerSessions.count)",
                                label: lm.t("home.stat.prayers"),
                                color: .graceRose,
                                theme: theme
                            )
                        }
                        .padding(.horizontal, 20)
                        .offset(y: cardsAppeared ? 0 : 20)
                        .opacity(cardsAppeared ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1), value: cardsAppeared)

                        // MARK: Quick Pray
                        if let prayer = suggestedPrayer {
                            QuickPrayCard(prayer: prayer, theme: theme) {
                                selectedPrayer = prayer
                            }
                            .padding(.horizontal, 20)
                            .offset(y: cardsAppeared ? 0 : 20)
                            .opacity(cardsAppeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.15), value: cardsAppeared)
                        }

                        // MARK: Prayer Categories
                        VStack(alignment: .leading, spacing: 14) {
                            SectionHeader(title: lm.t("home.explore_prayers"), actionTitle: lm.t("home.see_all")) {
                                appState.selectedTab = 1
                            }
                            .padding(.horizontal, 20)

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 14) {
                                    ForEach(PrayerCategory.allCases.filter { $0 != .custom }.prefix(8), id: \.self) { category in
                                        PrayCategoryPill(category: category) {
                                            appState.selectedTab = 1
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 4)
                            }
                        }
                        .offset(y: cardsAppeared ? 0 : 20)
                        .opacity(cardsAppeared ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.2), value: cardsAppeared)

                        // MARK: Recent Journal
                        if !appState.journalEntries.isEmpty {
                            VStack(alignment: .leading, spacing: 14) {
                                SectionHeader(title: lm.t("home.recent_reflections"), actionTitle: lm.t("home.journal_link")) {
                                    appState.selectedTab = 2
                                }
                                .padding(.horizontal, 20)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 14) {
                                        ForEach(appState.journalEntries.prefix(3)) { entry in
                                            JournalEntryMiniCard(entry: entry)
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 4)
                                }
                            }
                            .offset(y: cardsAppeared ? 0 : 20)
                            .opacity(cardsAppeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.25), value: cardsAppeared)
                        }

                        // MARK: Prayer Requests
                        if !appState.prayerRequests.filter({ !$0.isAnswered }).isEmpty {
                            ActivePrayerRequestsCard(
                                requests: appState.prayerRequests.filter { !$0.isAnswered },
                                theme: theme
                            ) {
                                appState.selectedTab = 2
                            }
                            .padding(.horizontal, 20)
                            .offset(y: cardsAppeared ? 0 : 20)
                            .opacity(cardsAppeared ? 1 : 0)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.3), value: cardsAppeared)
                        }

                        Spacer().frame(height: 40)
                    }
                    .padding(.top, 8)
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedPrayer) { prayer in
                PrayerPlayerView(prayer: prayer)
            }
            .onAppear {
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.1)) {
                    headerAppeared = true
                }
                withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3)) {
                    cardsAppeared = true
                }
            }
        }
    }
}

// MARK: - Header

struct HomeHeaderView: View {
    let greeting: String
    let timeIcon: String
    let theme: AccentTheme
    let prayedToday: Bool
    let streak: Int
    let isPremium: Bool
    var prayedTodayLabel: String = "Prayed today"
    var streakLabel: String = "day streak 🔥"
    var prayerAwaitsLabel: String = "Your prayer awaits"
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: timeIcon)
                        .font(.system(size: 14))
                        .foregroundColor(theme.primary)
                    Text(Date(), format: .dateTime.weekday(.wide).month().day())
                        .font(GraceFont.caption(13))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.55))
                }
                Text(greeting)
                    .font(GraceFont.title(26))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)

                if prayedToday {
                    HStack(spacing: 5) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.system(size: 12))
                        Text(isPremium ? "\(prayedTodayLabel) · \(streak) \(streakLabel)" : "\(prayedTodayLabel) ✓")
                            .font(GraceFont.caption(12))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.55) : Color.graceBrown.opacity(0.6))
                    }
                } else {
                    HStack(spacing: 5) {
                        Image(systemName: "circle")
                            .foregroundColor(theme.primary.opacity(0.5))
                            .font(.system(size: 12))
                        Text(prayerAwaitsLabel)
                            .font(GraceFont.caption(12))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.55) : Color.graceBrown.opacity(0.6))
                    }
                }
            }
            Spacer()
            // Profile avatar
            ZStack {
                Circle()
                    .fill(theme.gradient)
                    .frame(width: 44, height: 44)
                Image(systemName: "person.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }
}

// MARK: - Daily Verse Card

struct DailyVerseCard: View {
    let verse: BibleVerse
    let theme: AccentTheme
    var onReadMore: (() -> Void)? = nil
    @State private var isExpanded: Bool = false
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Card header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "book.closed.fill")
                        .font(.system(size: 13))
                        .foregroundColor(theme.primary)
                    Text(lm.t("home.verse_of_day"))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .tracking(1.2)
                        .foregroundColor(theme.primary)
                }
                Spacer()
                Text(verse.reference)
                    .font(GraceFont.caption(12))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)

            Divider()
                .background(theme.primary.opacity(0.12))
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 16)

            // Verse text
            Text("\u{201C}\(verse.text)\u{201D}")
                .font(GraceFont.verseText(20))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.9) : Color.graceBrown)
                .lineSpacing(7)
                .padding(.horizontal, 20)
                .lineLimit(isExpanded ? nil : 4)

            // Reference & actions
            HStack {
                Text("— \(verse.reference)")
                    .font(GraceFont.italic(14))
                    .foregroundColor(theme.primary.opacity(0.8))
                Spacer()
                Button {
                    GraceHaptics.light()
                    onReadMore?()
                } label: {
                    HStack(spacing: 4) {
                        Text(lm.t("home.read_more"))
                            .font(GraceFont.caption(12))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundColor(theme.primary.opacity(0.7))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 18)
        }
        .warmCard(cornerRadius: 22)
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [theme.primary.opacity(0.06), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .allowsHitTesting(false)
        )
        .onTapGesture {
            withAnimation(.spring(response: 0.35)) {
                isExpanded.toggle()
            }
            GraceHaptics.light()
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    let theme: AccentTheme
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(color)
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                        Text(label)
                .font(GraceFont.caption(11))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.55))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .warmCard(cornerRadius: 18)
    }
}

// MARK: - Quick Pray Card

struct QuickPrayCard: View {
    let prayer: Prayer
    let theme: AccentTheme
    let action: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        Button(action: action) {
            HStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(theme.gradient)
                        .frame(width: 52, height: 52)
                    Image(systemName: prayer.category.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(lm.t("home.quick_prayer"))
                        .font(GraceFont.caption(11))
                        .foregroundColor(theme.primary)
                        .tracking(0.5)
                        .textCase(.uppercase)
                    Text(prayer.title)
                        .font(GraceFont.heading(18))
                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                        .lineLimit(1)
                    Text("\(prayer.duration) min · \(prayer.category.localizedName(lm))")
                        .font(GraceFont.caption(12))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.55))
                }
                Spacer()
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(theme.gradient)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .warmCard(cornerRadius: 20)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Category Pill

struct PrayCategoryPill: View {
    let category: PrayerCategory
    let action: () -> Void
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Button(action: {
            appState.selectedPrayerCategory = category
            action()
        }) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(category.color.opacity(colorScheme == .dark ? 0.2 : 0.12))
                        .frame(width: 52, height: 52)
                    Image(systemName: category.icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(category.color)
                }
                Text(category.localizedName(lm))
                    .font(GraceFont.caption(11))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : Color.graceBrown.opacity(0.7))
                    .lineLimit(1)
            }
            .frame(width: 70)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    let actionTitle: String
    let action: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme

    var body: some View {
        HStack {
            Text(title)
                .font(GraceFont.heading(18))
                .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
            Spacer()
            Button(action: action) {
                Text(actionTitle)
                    .font(GraceFont.label(13))
                    .foregroundColor(theme.primary)
            }
        }
    }
}

// MARK: - Journal Mini Card

struct JournalEntryMiniCard: View {
    let entry: JournalEntry
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(entry.mood.emoji)
                    .font(.system(size: 18))
                Spacer()
                Text(entry.date, style: .date)
                    .font(GraceFont.caption(10))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.4))
            }
            if !entry.title.isEmpty {
                Text(entry.title)
                    .font(GraceFont.label(14))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    .lineLimit(1)
            }
            Text(entry.content)
                .font(GraceFont.caption(12))
                .foregroundColor(colorScheme == .dark ? .white.opacity(0.55) : Color.graceBrown.opacity(0.6))
                .lineLimit(3)
                .lineSpacing(3)
        }
        .padding(16)
        .frame(width: 200, alignment: .leading)
        .warmCard(cornerRadius: 18)
    }
}

// MARK: - Active Prayer Requests

struct ActivePrayerRequestsCard: View {
    let requests: [PrayerRequest]
    let theme: AccentTheme
    let action: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "hands.sparkles.fill")
                        .font(.system(size: 13))
                        .foregroundColor(theme.primary)
                    Text(lm.t("home.active_prayers"))
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .tracking(1.0)
                        .foregroundColor(theme.primary)
                }
                Spacer()
                Text("\(requests.count)")
                    .font(GraceFont.label(13))
                    .foregroundColor(.white)
                    .frame(width: 22, height: 22)
                    .background(Circle().fill(theme.primary))
            }

            ForEach(requests.prefix(3)) { req in
                HStack(spacing: 10) {
                    Circle()
                        .fill(theme.primary.opacity(0.3))
                        .frame(width: 8, height: 8)
                    Text(req.title)
                        .font(GraceFont.body(14))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.8) : Color.graceBrown.opacity(0.8))
                        .lineLimit(1)
                    Spacer()
                    Text(req.createdAt, style: .relative)
                        .font(GraceFont.caption(11))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.35) : Color.graceBrown.opacity(0.4))
                }
            }

            if requests.count > 3 {
                Button(String(format: lm.t("home.view_all_requests"), requests.count), action: action)
                    .font(GraceFont.label(13))
                    .foregroundColor(theme.primary)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(18)
        .warmCard(cornerRadius: 20)
    }
}
