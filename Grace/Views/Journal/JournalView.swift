import SwiftUI

// MARK: - Journal View

struct JournalView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme
    @State private var showingNewEntry: Bool = false
    @State private var showingNewRequest: Bool = false
    @State private var selectedSegment: Int = 0  // 0=Journal, 1=Requests
    @State private var editingEntry: JournalEntry? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                (colorScheme == .dark ? Color.graceNight : Color(hex: "#FBF4E8"))
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    JournalNavHeader(
                        selectedSegment: $selectedSegment,
                        theme: theme,
                        onAdd: {
                            if selectedSegment == 0 {
                                showingNewEntry = true
                            } else {
                                if appState.isPremium {
                                    showingNewRequest = true
                                } else {
                                    appState.showingPaywall = true
                                    GraceHaptics.light()
                                }
                            }
                        }
                    )

                    if selectedSegment == 0 {
                        JournalEntriesTab(editingEntry: $editingEntry)
                    } else {
                        if appState.isPremium {
                            PrayerRequestsTab()
                        } else {
                            PremiumFeatureLockedView(
                                icon: "bubble.left.and.bubble.right.fill",
                                title: "Prayer Requests",
                                description: "Track your prayers and celebrate answered ones with Grace Premium.",
                                theme: theme
                            ) {
                                appState.showingPaywall = true
                            }
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingNewEntry) {
                NewJournalEntryView()
                    .environmentObject(appState)
                    .environmentObject(lm)
            }
            .sheet(isPresented: $showingNewRequest) {
                NewPrayerRequestView()
                    .environmentObject(appState)
                    .environmentObject(lm)
            }
            .sheet(item: $editingEntry) { entry in
                NewJournalEntryView(existingEntry: entry)
                    .environmentObject(appState)
                    .environmentObject(lm)
            }
        }
    }
}

// MARK: - Journal Nav Header

struct JournalNavHeader: View {
    @Binding var selectedSegment: Int
    let theme: AccentTheme
    let onAdd: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(lm.t("journal.title"))
                        .font(GraceFont.title(26))
                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    Text(lm.t("journal.subtitle"))
                        .font(GraceFont.caption(12))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                }
                Spacer()
                Button(action: onAdd) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(theme.gradient))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            // Segment
            HStack(spacing: 0) {
                let segments = [lm.t("journal.reflections"), lm.t("journal.requests")]
                ForEach(segments.indices, id: \.self) { i in
                    Button {
                        withAnimation(.spring(response: 0.3)) { selectedSegment = i }
                        GraceHaptics.light()
                    } label: {
                        Text(segments[i])
                            .font(GraceFont.label(14))
                            .foregroundColor(selectedSegment == i
                                             ? (colorScheme == .dark ? .white : Color.graceBrown)
                                             : (colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.45)))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                    }
                    .buttonStyle(.plain)
                }
            }
            .background(
                GeometryReader { geo in
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(theme.primary)
                        .frame(width: geo.size.width / 2, height: geo.size.height)
                        .offset(x: selectedSegment == 0 ? 0 : geo.size.width / 2)
                        .opacity(0.15)
                        .animation(.spring(response: 0.3), value: selectedSegment)
                }
            )
            .padding(.horizontal, 20)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.06) : Color.graceBrown.opacity(0.06))
                    .padding(.horizontal, 20)
            )
        }
    }
}

// MARK: - Journal Entries Tab

struct JournalEntriesTab: View {
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme
    @Binding var editingEntry: JournalEntry?

    var body: some View {
        if appState.journalEntries.isEmpty {
            EmptyJournalState(theme: theme)
        } else {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    // Gratitude streak card
                    GratitudeStreakCard(entryCount: appState.journalEntries.count, theme: theme)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                    // Mood distribution
                    if appState.journalEntries.count >= 3 {
                        MoodSummaryCard(entries: appState.journalEntries, theme: theme)
                            .padding(.horizontal, 20)
                    }

                    // Entries by date group
                    ForEach(groupedEntries.keys.sorted(by: >), id: \.self) { dateKey in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(dateKey)
                                .font(GraceFont.caption(12))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.45))
                                .padding(.horizontal, 24)

                            ForEach(groupedEntries[dateKey] ?? []) { entry in
                                FullJournalEntryCard(entry: entry) {
                                    editingEntry = entry
                                } onDelete: {
                                    appState.deleteJournalEntry(entry)
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }

                    Spacer().frame(height: 40)
                }
                .padding(.top, 4)
            }
        }
    }

    var groupedEntries: [String: [JournalEntry]] {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM d, yyyy"
        let grouped = Dictionary(grouping: appState.journalEntries) { entry in
            formatter.string(from: entry.date)
        }
        return grouped
    }
}

// MARK: - Full Journal Entry Card

struct FullJournalEntryCard: View {
    let entry: JournalEntry
    let onEdit: () -> Void
    let onDelete: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager
    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: {
                withAnimation(.spring(response: 0.35)) { isExpanded.toggle() }
                GraceHaptics.light()
            }) {
                HStack(alignment: .top, spacing: 14) {
                    // Mood circle
                    ZStack {
                        Circle()
                            .fill(entry.mood.color.opacity(0.15))
                            .frame(width: 42, height: 42)
                        Text(entry.mood.emoji)
                            .font(.system(size: 20))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            if !entry.title.isEmpty {
                                Text(entry.title)
                                    .font(GraceFont.heading(16))
                                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                                    .lineLimit(1)
                            } else {
                                Text(entry.date, style: .time)
                                    .font(GraceFont.heading(15))
                                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                            }
                            Spacer()
                            Text(entry.date, style: .time)
                                .font(GraceFont.caption(11))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.35) : Color.graceBrown.opacity(0.4))
                        }
                        Text(entry.mood.localizedName(lm))
                            .font(GraceFont.caption(12))
                            .foregroundColor(entry.mood.color)
                        if !isExpanded {
                            Text(entry.content)
                                .font(GraceFont.caption(13))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.55) : Color.graceBrown.opacity(0.6))
                                .lineLimit(2)
                                .lineSpacing(3)
                                .padding(.top, 2)
                        }
                    }
                }
                .padding(16)
            }
            .buttonStyle(.plain)

            if isExpanded {
                Divider()
                    .padding(.horizontal, 16)

                VStack(alignment: .leading, spacing: 12) {
                    Text(entry.content)
                        .font(GraceFont.bodySerif(16))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.85) : Color.graceBrown.opacity(0.85))
                        .lineSpacing(6)
                        .padding(.horizontal, 16)

                    if !entry.gratitudeItems.isEmpty {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(lm.t("journal.gratitude"))
                                .font(GraceFont.caption(11))
                                .foregroundColor(.graceGold)
                                .textCase(.uppercase)
                                .tracking(0.8)
                            ForEach(entry.gratitudeItems, id: \.self) { item in
                                HStack(spacing: 8) {
                                    Image(systemName: "heart.fill")
                                        .font(.system(size: 10))
                                        .foregroundColor(.graceGold.opacity(0.7))
                                    Text(item)
                                        .font(GraceFont.body(14))
                                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : Color.graceBrown.opacity(0.7))
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }

                    if !entry.linkedVerseRef.isEmpty {
                        HStack(spacing: 8) {
                            Image(systemName: "book.closed.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.graceSkyBlue)
                            Text("\(entry.linkedVerseRef): \"\(entry.linkedVerseText)\"")
                                .font(GraceFont.italic(13))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.6) : Color.graceBrown.opacity(0.6))
                                .lineSpacing(3)
                        }
                        .padding(.horizontal, 16)
                    }

                    // Actions
                    HStack {
                        Button(lm.t("journal.edit")) { onEdit() }
                            .font(GraceFont.label(13))
                            .foregroundColor(.graceAmber)
                        Spacer()
                        Button {
                            withAnimation { onDelete() }
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 14))
                                .foregroundColor(.red.opacity(0.6))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 14)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .warmCard(cornerRadius: 20)
    }
}

// MARK: - Gratitude Streak Card

struct GratitudeStreakCard: View {
    let entryCount: Int
    let theme: AccentTheme
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text(lm.t("journal.reflection_title"))
                    .font(GraceFont.heading(16))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                Text(String(format: lm.t("journal.entry_count"), entryCount))
                    .font(GraceFont.caption(13))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.55))
                Text(lm.t("journal.encourage"))
                    .font(GraceFont.caption(12))
                    .foregroundColor(theme.primary.opacity(0.8))
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(theme.primary.opacity(0.12))
                    .frame(width: 56, height: 56)
                Text("\(entryCount)")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(theme.primary)
            }
        }
        .padding(18)
        .warmCard(cornerRadius: 20)
    }
}

// MARK: - Mood Summary

struct MoodSummaryCard: View {
    let entries: [JournalEntry]
    let theme: AccentTheme
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var moodCounts: [(mood: PrayerMood, count: Int)] {
        PrayerMood.allCases.compactMap { mood in
            let count = entries.filter { $0.mood == mood }.count
            return count > 0 ? (mood, count) : nil
        }
        .sorted { $0.count > $1.count }
        .prefix(4)
        .map { $0 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(lm.t("journal.mood_overview"))
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .tracking(1.0)
                .foregroundColor(theme.primary)

            HStack(spacing: 10) {
                ForEach(moodCounts, id: \.mood) { item in
                    VStack(spacing: 6) {
                        Text(item.mood.emoji)
                            .font(.system(size: 22))
                        Text("\(item.count)")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                        Text(item.mood.localizedName(lm))
                            .font(GraceFont.caption(10))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .warmCard(cornerRadius: 18)
    }
}

// MARK: - Empty Journal State

struct EmptyJournalState: View {
    let theme: AccentTheme
    @EnvironmentObject var lm: LanguageManager
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "book.fill")
                .font(.system(size: 52))
                .foregroundColor(theme.primary.opacity(0.3))
            VStack(spacing: 8) {
                Text(lm.t("journal.begin_story"))
                    .font(GraceFont.title(22))
                    .foregroundColor(.secondary)
                Text(lm.t("journal.no_entries_sub"))
                    .font(GraceFont.body(15))
                    .foregroundColor(.secondary.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            Spacer()
        }
        .padding(.horizontal, 40)
    }
}

// MARK: - Prayer Requests Tab

struct PrayerRequestsTab: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme

    var activePrayers: [PrayerRequest] { appState.prayerRequests.filter { !$0.isAnswered } }
    var answeredPrayers: [PrayerRequest] { appState.prayerRequests.filter { $0.isAnswered } }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                if appState.prayerRequests.isEmpty {
                    EmptyRequestsState(theme: theme)
                        .padding(.top, 60)
                } else {
                    // Active requests
                    if !activePrayers.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text(lm.t("journal.active_req"))
                                .font(GraceFont.heading(18))
                                .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                                .padding(.horizontal, 20)

                            ForEach(activePrayers) { request in
                                PrayerRequestCard(request: request, theme: theme) {
                                    appState.markPrayerRequestAnswered(request)
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        .padding(.top, 16)
                    }

                    // Answered prayers
                    if !answeredPrayers.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(lm.t("journal.answered"))
                                    .font(GraceFont.heading(18))
                                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.green)
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 24)

                            ForEach(answeredPrayers) { request in
                                AnsweredPrayerCard(request: request)
                                    .padding(.horizontal, 20)
                            }
                        }
                    }
                }
                Spacer().frame(height: 40)
            }
        }
    }
}

struct PrayerRequestCard: View {
    let request: PrayerRequest
    let theme: AccentTheme
    let onMarkAnswered: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(request.title)
                    .font(GraceFont.heading(16))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                Spacer()
                Text(request.createdAt, style: .date)
                    .font(GraceFont.caption(11))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.35) : Color.graceBrown.opacity(0.4))
            }
            if !request.details.isEmpty {
                Text(request.details)
                    .font(GraceFont.body(14))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.65) : Color.graceBrown.opacity(0.65))
                    .lineSpacing(3)
            }
            Button(action: onMarkAnswered) {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 14))
                    Text(lm.t("journal.mark_answered"))
                        .font(GraceFont.label(13))
                }
                .foregroundColor(theme.primary)
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(theme.primary.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(theme.primary.opacity(0.25), lineWidth: 0.8)
                        )
                )
            }
        }
        .padding(16)
        .warmCard(cornerRadius: 20)
    }
}

struct AnsweredPrayerCard: View {
    let request: PrayerRequest
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(.green)
            VStack(alignment: .leading, spacing: 3) {
                Text(request.title)
                    .font(GraceFont.body(15))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.7) : Color.graceBrown.opacity(0.7))
                    .strikethrough(true, color: .green.opacity(0.5))
                if let answeredAt = request.answeredAt {
                    Text("\(lm.t("journal.answered_at")) \(answeredAt, style: .relative)")
                        .font(GraceFont.caption(11))
                        .foregroundColor(.green.opacity(0.7))
                }
            }
            Spacer()
        }
        .padding(14)
        .warmCard(cornerRadius: 16)
    }
}

struct EmptyRequestsState: View {
    let theme: AccentTheme
    @EnvironmentObject var lm: LanguageManager
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hands.sparkles")
                .font(.system(size: 48))
                .foregroundColor(theme.primary.opacity(0.3))
            Text(lm.t("journal.no_requests"))
                .font(GraceFont.heading(18))
                .foregroundColor(.secondary)
            Text(lm.t("journal.no_requests_sub"))
                .font(GraceFont.body(15))
                .foregroundColor(.secondary.opacity(0.7))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
        .padding(.horizontal, 40)
    }
}

// MARK: - New Journal Entry View

struct NewJournalEntryView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.appTheme) var theme

    var existingEntry: JournalEntry? = nil

    @State private var title: String = ""
    @State private var content: String = ""
    @State private var mood: PrayerMood = .peaceful
    @State private var gratitudeItems: [String] = []
    @State private var newGratitudeItem: String = ""
    @State private var linkedVerseRef: String = ""
    @State private var linkedVerseText: String = ""
    @State private var selectedPrompt: String? = nil
    @FocusState private var contentFocused: Bool

    var journalPrompts: [String] {[
        lm.t("journal.prompt1"),
        lm.t("journal.prompt2"),
        lm.t("journal.prompt3"),
        lm.t("journal.prompt4"),
        lm.t("journal.prompt5"),
        lm.t("journal.prompt6"),
        lm.t("journal.prompt7"),
        lm.t("journal.prompt8"),
    ]}

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {

                    // Title
                    TextField(lm.t("journal.entry_title"), text: $title)
                        .font(GraceFont.heading(20))
                        .padding(.horizontal, 20)
                        .padding(.top, 10)

                    // Mood selector
                    VStack(alignment: .leading, spacing: 10) {
                        Text(lm.t("journal.how_feeling"))
                            .font(GraceFont.caption(12))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 20)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(PrayerMood.allCases, id: \.self) { m in
                                    Button {
                                        withAnimation(.spring(response: 0.3)) { mood = m }
                                        GraceHaptics.light()
                                    } label: {
                                        VStack(spacing: 4) {
                                            Text(m.emoji)
                                                .font(.system(size: 24))
                                            Text(m.localizedName(lm))
                                                .font(GraceFont.caption(11))
                                                .foregroundColor(mood == m ? m.color : .secondary)
                                        }
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 10)
                                        .background(
                                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                .fill(mood == m ? m.color.opacity(0.15) : Color.clear)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                        .strokeBorder(mood == m ? m.color.opacity(0.5) : Color.gray.opacity(0.2), lineWidth: mood == m ? 1.2 : 0.5)
                                                )
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }

                    // Prompt suggestion
                    VStack(alignment: .leading, spacing: 10) {
                        Text(lm.t("journal.writing_prompts"))
                            .font(GraceFont.caption(12))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 20)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(journalPrompts, id: \.self) { prompt in
                                    Button {
                                        selectedPrompt = prompt
                                        if content.isEmpty { content = "" }
                                        contentFocused = true
                                        GraceHaptics.light()
                                    } label: {
                                        Text(prompt)
                                            .font(GraceFont.caption(13))
                                            .foregroundColor(selectedPrompt == prompt ? theme.primary : .secondary)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                    .fill(selectedPrompt == prompt ? theme.primary.opacity(0.12) : Color.gray.opacity(0.08))
                                                    .overlay(
                                                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                                                            .strokeBorder(selectedPrompt == prompt ? theme.primary.opacity(0.4) : Color.gray.opacity(0.15), lineWidth: 0.8)
                                                    )
                                            )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }

                    // Content editor
                    VStack(alignment: .leading, spacing: 8) {
                        if let prompt = selectedPrompt {
                            Text(prompt)
                                .font(GraceFont.italic(14))
                                .foregroundColor(theme.primary.opacity(0.7))
                                .padding(.horizontal, 20)
                        }

                        ZStack(alignment: .topLeading) {
                            if content.isEmpty {
                                Text(lm.t("journal.pour_heart"))
                                    .font(GraceFont.bodySerif(17))
                                    .foregroundColor(.secondary.opacity(0.4))
                                    .padding(.horizontal, 20)
                                    .padding(.top, 6)
                            }
                            TextEditor(text: $content)
                                .font(GraceFont.bodySerif(17))
                                .frame(minHeight: 220)
                                .padding(.horizontal, 14)
                                .focused($contentFocused)
                                .scrollContentBackground(.hidden)
                        }
                        .padding(.horizontal, 6)
                    }

                    Divider().padding(.horizontal, 20)

                    // Gratitude section
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.graceGold)
                                .font(.system(size: 13))
                            Text(lm.t("journal.gratitude_list"))
                                .font(GraceFont.heading(16))
                            Spacer()
                        }
                        .padding(.horizontal, 20)

                        ForEach(gratitudeItems.indices, id: \.self) { idx in
                            HStack {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(.graceGold.opacity(0.6))
                                Text(gratitudeItems[idx])
                                    .font(GraceFont.body(15))
                                Spacer()
                                Button { gratitudeItems.remove(at: idx) } label: {
                                    Image(systemName: "minus.circle.fill")
                                        .foregroundColor(.red.opacity(0.5))
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        HStack {
                            TextField("I'm grateful for...", text: $newGratitudeItem)
                                .font(GraceFont.body(15))
                                .submitLabel(.done)
                                .onSubmit {
                                    if !newGratitudeItem.isEmpty {
                                        gratitudeItems.append(newGratitudeItem)
                                        newGratitudeItem = ""
                                    }
                                }
                            Button {
                                if !newGratitudeItem.isEmpty {
                                    gratitudeItems.append(newGratitudeItem)
                                    newGratitudeItem = ""
                                    GraceHaptics.light()
                                }
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(theme.primary)
                                    .font(.system(size: 22))
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    Spacer().frame(height: 40)
                }
            }
            .navigationTitle(existingEntry == nil ? "New Reflection" : "Edit Reflection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(lm.t("pray.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(lm.t("journal.save_entry")) {
                        saveEntry()
                        GraceHaptics.success()
                        dismiss()
                    }
                    .disabled(content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .tint(theme.primary)
                }
            }
        }
        .onAppear {
            if let entry = existingEntry {
                title = entry.title
                content = entry.content
                mood = entry.mood
                gratitudeItems = entry.gratitudeItems
                linkedVerseRef = entry.linkedVerseRef
                linkedVerseText = entry.linkedVerseText
            }
        }
    }

    func saveEntry() {
        if var entry = existingEntry {
            entry.title = title
            entry.content = content
            entry.mood = mood
            entry.gratitudeItems = gratitudeItems
            entry.linkedVerseRef = linkedVerseRef
            entry.linkedVerseText = linkedVerseText
            appState.updateJournalEntry(entry)
        } else {
            let entry = JournalEntry(
                title: title,
                content: content,
                mood: mood,
                gratitudeItems: gratitudeItems,
                linkedVerseRef: linkedVerseRef,
                linkedVerseText: linkedVerseText
            )
            appState.addJournalEntry(entry)
        }
    }
}

// MARK: - New Prayer Request View

struct NewPrayerRequestView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.appTheme) var theme
    @State private var title: String = ""
    @State private var details: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section(lm.t("journal.request_section")) {
                    TextField(lm.t("journal.request_placeholder"), text: $title)
                        .font(GraceFont.body(16))
                }
                Section(lm.t("journal.details_section")) {
                    TextEditor(text: $details)
                        .font(GraceFont.body(15))
                        .frame(minHeight: 120)
                }
                Section {
                    Text(lm.t("journal.request_verse"))
                        .font(GraceFont.italic(14))
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                }
            }
            .navigationTitle(lm.t("journal.new_request"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(lm.t("reminder.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(lm.t("journal.add_request_btn")) {
                        let req = PrayerRequest(title: title, details: details)
                        appState.addPrayerRequest(req)
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                    .tint(theme.primary)
                }
            }
        }
    }
}

// MARK: - Premium Feature Locked View

struct PremiumFeatureLockedView: View {
    let icon: String
    let title: String
    let description: String
    let theme: AccentTheme
    let onUnlock: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        VStack(spacing: 28) {
            Spacer()
            ZStack {
                Circle()
                    .fill(theme.gradient.opacity(0.12))
                    .frame(width: 90, height: 90)
                Image(systemName: icon)
                    .font(.system(size: 38))
                    .foregroundStyle(theme.gradient.opacity(0.4))
            }
            VStack(spacing: 10) {
                Text(title)
                    .font(GraceFont.heading(20))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                Text(description)
                    .font(GraceFont.body(15))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 32)
            }
            Button(action: onUnlock) {
                HStack(spacing: 8) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 14, weight: .semibold))
                    Text(lm.t("premium.unlock"))
                        .font(GraceFont.body(15))
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(
                    Capsule()
                        .fill(theme.gradient)
                )
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }
}
