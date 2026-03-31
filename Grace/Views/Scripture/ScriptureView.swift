import SwiftUI

struct ScriptureView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme
    @State private var selectedTheme: VerseTheme? = nil
    @State private var searchText: String = ""
    @State private var showingSaved: Bool = false
    @State private var selectedVerse: BibleVerse? = nil

    var filteredVerses: [BibleVerse] {
        var verses = lm.localizedVerses()
        if showingSaved {
            // Match saved verses by UUID against the localised set
            let savedIDs = Set(appState.savedVerses.map { $0.id })
            verses = lm.localizedVerses().filter { savedIDs.contains($0.id) }
        }
        if let t = selectedTheme {
            verses = verses.filter { $0.theme == t }
        }
        if !searchText.isEmpty {
            verses = verses.filter {
                $0.text.localizedCaseInsensitiveContains(searchText) ||
                $0.reference.localizedCaseInsensitiveContains(searchText) ||
                $0.book.localizedCaseInsensitiveContains(searchText)
            }
        }
        return verses
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (colorScheme == .dark ? Color.graceNight : Color(hex: "#FBF4E8"))
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    ScriptureNavHeader(
                        searchText: $searchText,
                        showingSaved: $showingSaved,
                        savedCount: appState.savedVerses.count,
                        theme: theme
                    )

                    // Today's verse highlight
                    if !showingSaved && selectedTheme == nil && searchText.isEmpty {
                        TodayVerseHighlight(verse: lm.todayVerse(), theme: theme) {
                            selectedVerse = lm.todayVerse()
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 4)
                    }

                    // Theme filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            CategoryFilterChip(
                                label: showingSaved ? lm.t("scripture.saved_verses") : lm.t("scripture.all_verses"),
                                icon: showingSaved ? "bookmark.fill" : "sparkles",
                                color: theme.primary,
                                isSelected: selectedTheme == nil
                            ) {
                                withAnimation(.spring(response: 0.3)) { selectedTheme = nil }
                            }
                            ForEach(VerseTheme.allCases, id: \.self) { vTheme in
                                CategoryFilterChip(
                                    label: vTheme.localizedName(lm),
                                    icon: vTheme.icon,
                                    color: vTheme.color,
                                    isSelected: selectedTheme == vTheme
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedTheme = selectedTheme == vTheme ? nil : vTheme
                                    }
                                    GraceHaptics.light()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                    }

                    if filteredVerses.isEmpty {
                        EmptyScriptureState(
                            showingSaved: showingSaved,
                            theme: theme,
                            onBrowse: { showingSaved = false }
                        )
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: 14) {
                                ForEach(filteredVerses) { verse in
                                    VerseCard(
                                        verse: verse,
                                        isSaved: appState.isVerseSaved(verse),
                                        theme: theme,
                                        onTap: {
                                            selectedVerse = verse
                                        },
                                        onToggleSave: {
                                            appState.toggleSavedVerse(verse)
                                        }
                                    )
                                    .padding(.horizontal, 20)
                                }
                                Spacer().frame(height: 40)
                            }
                            .padding(.top, 8)
                        }
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(item: $selectedVerse) { verse in
                VerseDetailView(verse: verse)
                    .environmentObject(appState)
                    .environmentObject(lm)
            }
        }
    }
}

// MARK: - Scripture Nav Header

struct ScriptureNavHeader: View {
    @Binding var searchText: String
    @Binding var showingSaved: Bool
    let savedCount: Int
    let theme: AccentTheme
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(lm.t("scripture.title"))
                        .font(GraceFont.title(26))
                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    Text(lm.t("scripture.subtitle"))
                        .font(GraceFont.caption(12))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                }
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.3)) { showingSaved.toggle() }
                    GraceHaptics.light()
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: showingSaved ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 14))
                        if savedCount > 0 {
                            Text("\(savedCount)")
                                .font(GraceFont.label(12))
                        }
                    }
                    .foregroundColor(showingSaved ? theme.primary : (colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.5)))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(showingSaved ? theme.primary.opacity(0.12) : Color.clear)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(showingSaved ? theme.primary.opacity(0.3) : Color.gray.opacity(0.2), lineWidth: 0.8)
                            )
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            // Search bar
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.4))
                TextField(lm.t("scripture.search"), text: $searchText)
                    .font(GraceFont.body(15))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    .focused($focused)
                if !searchText.isEmpty {
                    Button { searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.3) : Color.graceBrown.opacity(0.3))
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(colorScheme == .dark ? Color.white.opacity(0.08) : Color.graceBrown.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(focused ? theme.primary.opacity(0.5) : Color.clear, lineWidth: 1)
                    )
            )
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Today's Verse Highlight

struct TodayVerseHighlight: View {
    let verse: BibleVerse
    let theme: AccentTheme
    let onTap: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "sun.horizon.fill")
                            .font(.system(size: 11))
                        Text(lm.t("scripture.today"))
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(1.2)
                    }
                    .foregroundColor(.white.opacity(0.85))
                    Spacer()
                    Text(verse.reference)
                        .font(GraceFont.caption(12))
                        .foregroundColor(.white.opacity(0.65))
                }

                Text("\u{201C}\(verse.text)\u{201D}")
                    .font(GraceFont.verseText(18))
                    .foregroundColor(.white.opacity(0.95))
                    .lineSpacing(6)
                    .lineLimit(4)

                HStack {
                    HStack(spacing: 5) {
                        Image(systemName: verse.theme.icon)
                            .font(.system(size: 10))
                        Text(verse.theme.localizedName(lm))
                            .font(GraceFont.caption(11))
                    }
                    .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Text(lm.t("scripture.tap_read"))
                        .font(GraceFont.caption(11))
                        .foregroundColor(.white.opacity(0.45))
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(LinearGradient(colors: [theme.primary, theme.primary.opacity(0.7)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .shadow(color: theme.primary.opacity(0.4), radius: 16, x: 0, y: 6)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Verse Card

struct VerseCard: View {
    let verse: BibleVerse
    let isSaved: Bool
    let theme: AccentTheme
    let onTap: () -> Void
    let onToggleSave: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 0) {
                    HStack(spacing: 6) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(verse.theme.color.opacity(0.15))
                                .frame(width: 30, height: 30)
                            Image(systemName: verse.theme.icon)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(verse.theme.color)
                        }
                        Text(verse.theme.localizedName(lm))
                            .font(GraceFont.caption(12))
                            .foregroundColor(verse.theme.color)
                    }
                    Spacer()
                    Button(action: onToggleSave) {
                        Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                            .font(.system(size: 16))
                            .foregroundColor(isSaved ? theme.primary : (colorScheme == .dark ? .white.opacity(0.3) : Color.graceBrown.opacity(0.3)))
                    }
                    .buttonStyle(.plain)
                }

                Text("\u{201C}\(verse.text)\u{201D}")
                    .font(GraceFont.bodySerif(16))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.88) : Color.graceBrown.opacity(0.88))
                    .lineSpacing(5)
                    .lineLimit(4)

                Text("— \(verse.reference)")
                    .font(GraceFont.italic(14))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
            }
            .padding(18)
            .warmCard(cornerRadius: 20)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Verse Detail View

struct VerseDetailView: View {
    let verse: BibleVerse
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme
    @State private var appeared: Bool = false
    @State private var note: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                (colorScheme == .dark ? Color.graceNight : Color(hex: "#FBF4E8"))
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        // Theme badge
                        HStack {
                            Spacer()
                            HStack(spacing: 7) {
                                Image(systemName: verse.theme.icon)
                                    .font(.system(size: 12))
                                Text(verse.theme.localizedName(lm))
                                    .font(GraceFont.label(13))
                            }
                            .foregroundColor(verse.theme.color)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(
                                Capsule()
                                    .fill(verse.theme.color.opacity(0.12))
                                    .overlay(Capsule().strokeBorder(verse.theme.color.opacity(0.3), lineWidth: 0.8))
                            )
                            Spacer()
                        }
                        .padding(.top, 20)

                        // Large verse display
                        VStack(spacing: 16) {
                            Text("\u{201C}\(verse.text)\u{201D}")
                                .font(.system(size: 24, weight: .light, design: .serif))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.92) : Color.graceBrown)
                                .multilineTextAlignment(.center)
                                .lineSpacing(9)
                                .padding(.horizontal, 28)
                                .offset(y: appeared ? 0 : 20)
                                .opacity(appeared ? 1 : 0)

                            Text("— \(verse.reference)")
                                .font(GraceFont.italic(17))
                                .foregroundColor(theme.primary)
                                .offset(y: appeared ? 0 : 20)
                                .opacity(appeared ? 1 : 0)
                        }

                        // Actions
                        HStack(spacing: 16) {
                            ActionButton(
                                icon: appState.isVerseSaved(verse) ? "bookmark.fill" : "bookmark",
                                label: appState.isVerseSaved(verse) ? lm.t("scripture.saved") : lm.t("scripture.save"),
                                color: appState.isVerseSaved(verse) ? theme.primary : .gray
                            ) {
                                appState.toggleSavedVerse(verse)
                            }

                            ShareLink(item: "\u{201C}\(verse.text)\u{201D}\n— \(verse.reference)") {
                                VStack(spacing: 6) {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 20))
                                        .foregroundColor(theme.primary)
                                    Text(lm.t("scripture.share"))
                                        .font(GraceFont.caption(12))
                                        .foregroundColor(theme.primary.opacity(0.8))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(theme.primary.opacity(0.1))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                                .strokeBorder(theme.primary.opacity(0.25), lineWidth: 0.8)
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 28)
                        .offset(y: appeared ? 0 : 20)
                        .opacity(appeared ? 1 : 0)

                        // Reflection note
                        VStack(alignment: .leading, spacing: 10) {
                            Text(lm.t("scripture.my_reflection"))
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .tracking(1.0)
                                .foregroundColor(theme.primary)
                                .padding(.horizontal, 20)

                            ZStack(alignment: .topLeading) {
                                if note.isEmpty {
                                    Text(lm.t("scripture.reflection_ph"))
                                        .font(GraceFont.bodySerif(16))
                                        .foregroundColor(.secondary.opacity(0.4))
                                        .padding(.horizontal, 20)
                                        .padding(.top, 10)
                                }
                                TextEditor(text: $note)
                                    .font(GraceFont.bodySerif(16))
                                    .frame(minHeight: 120)
                                    .padding(.horizontal, 14)
                                    .scrollContentBackground(.hidden)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.graceBrown.opacity(0.04))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .strokeBorder(Color.graceBrown.opacity(0.1), lineWidth: 0.5)
                                    )
                            )
                            .padding(.horizontal, 20)
                        }

                        // Related themes
                        VStack(alignment: .leading, spacing: 12) {
                            Text(lm.t("scripture.related"))
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .tracking(1.0)
                                .foregroundColor(theme.primary)
                                .padding(.horizontal, 20)

                            let related = lm.localizedVerses().filter { $0.theme == verse.theme && $0.id != verse.id }.prefix(3)
                            ForEach(Array(related)) { v in
                                HStack(spacing: 12) {
                                    Rectangle()
                                        .fill(verse.theme.color)
                                        .frame(width: 3)
                                        .cornerRadius(2)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(v.reference)
                                            .font(GraceFont.label(14))
                                            .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                                        Text(v.text.prefix(80) + "...")
                                            .font(GraceFont.caption(13))
                                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.55))
                                            .lineSpacing(3)
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal, 20)
                            }
                        }

                        Spacer().frame(height: 40)
                    }
                }
            }
            .navigationTitle(verse.reference)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(lm.t("reminder.save")) {
                        saveNote()
                        dismiss()
                    }
                    .tint(theme.primary)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5).delay(0.2)) { appeared = true }
            note = verse.note
        }
    }
    
    func saveNote() {
        // Update the verse with the new note
        if let index = appState.savedVerses.firstIndex(where: { $0.id == verse.id }) {
            appState.savedVerses[index].note = note
            appState.savePersistedData()
            GraceHaptics.light()
        }
    }
}

struct ActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                Text(label)
                    .font(GraceFont.caption(12))
                    .foregroundColor(color.opacity(0.8))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(color.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(color.opacity(0.25), lineWidth: 0.8)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

struct EmptyScriptureState: View {
    let showingSaved: Bool
    let theme: AccentTheme
    let onBrowse: () -> Void
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: showingSaved ? "bookmark" : "book.closed")
                .font(.system(size: 52))
                .foregroundColor(theme.primary.opacity(0.3))
            VStack(spacing: 8) {
                Text(showingSaved ? lm.t("scripture.no_saved") : lm.t("scripture.no_found"))
                    .font(GraceFont.heading(18))
                    .foregroundColor(.secondary)
                Text(showingSaved ? lm.t("scripture.no_saved_sub") : lm.t("scripture.no_found_sub"))
                    .font(GraceFont.body(15))
                    .foregroundColor(.secondary.opacity(0.7))
            }
            if showingSaved {
                Button(lm.t("scripture.all_verses"), action: onBrowse)
                    .font(GraceFont.label(15))
                    .foregroundColor(theme.primary)
            }
            Spacer()
        }
    }
}
