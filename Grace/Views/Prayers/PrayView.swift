import SwiftUI

import SwiftUI

// MARK: - Prayer Library

struct PrayView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme
    @State private var searchText: String = ""
    @State private var selectedCategory: PrayerCategory? = nil
    @State private var showingAddPrayer: Bool = false
    @State private var selectedPrayer: Prayer? = nil

    var filteredPrayers: [Prayer] {
        var prayers = lm.localizedPrayers() + appState.customPrayers
        if let cat = selectedCategory {
            prayers = prayers.filter { $0.category == cat }
        }
        if !searchText.isEmpty {
            prayers = prayers.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.category.localizedName(lm).localizedCaseInsensitiveContains(searchText)
            }
        }
        return prayers
    }

    var favoritePrayers: [Prayer] {
        (lm.localizedPrayers() + appState.customPrayers).filter { appState.isFavorite($0) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                (colorScheme == .dark ? Color.graceNight : Color(hex: "#FBF4E8"))
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Custom nav header
                    PrayNavHeader(
                        searchText: $searchText,
                        theme: theme,
                        onAddPrayer: {
                            if appState.isPremium {
                                showingAddPrayer = true
                            } else {
                                appState.showingPaywall = true
                                GraceHaptics.light()
                            }
                        }
                    )

                    // Category filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            CategoryFilterChip(
                                label: lm.t("pray.all"),
                                icon: "sparkles",
                                color: theme.primary,
                                isSelected: selectedCategory == nil
                            ) {
                                withAnimation(.spring(response: 0.3)) { selectedCategory = nil }
                                GraceHaptics.light()
                            }
                            ForEach(PrayerCategory.allCases, id: \.self) { cat in
                                CategoryFilterChip(
                                    label: cat.localizedName(lm),
                                    icon: cat.icon,
                                    color: cat.color,
                                    isSelected: selectedCategory == cat
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedCategory = selectedCategory == cat ? nil : cat
                                    }
                                    GraceHaptics.light()
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                    }

                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {

                            // Favorites section
                            if !favoritePrayers.isEmpty && selectedCategory == nil && searchText.isEmpty {
                                PrayerSection(
                                    title: lm.t("pray.favorites"),
                                    icon: "heart.fill",
                                    color: .graceRose,
                                    prayers: favoritePrayers,
                                    theme: theme
                                ) { prayer in
                                    selectedPrayer = prayer
                                }
                            }

                            // Main prayer list
                            if filteredPrayers.isEmpty {
                                EmptyPrayerState(theme: theme)
                                    .padding(.top, 60)
                            } else {
                                if selectedCategory != nil || !searchText.isEmpty {
                                    // Flat list when filtered
                                    VStack(spacing: 12) {
                                        ForEach(filteredPrayers) { prayer in
                                            PrayerCard(prayer: prayer, theme: theme) {
                                                selectedPrayer = prayer
                                            }
                                            .padding(.horizontal, 20)
                                        }
                                    }
                                } else {
                                    // Grouped by category
                                    ForEach(groupedCategories, id: \.self) { category in
                                        let prayers = lm.prayers(for: category)
                                        if !prayers.isEmpty {
                                            PrayerSection(
                                                title: category.localizedName(lm),
                                                icon: category.icon,
                                                color: category.color,
                                                prayers: prayers,
                                                theme: theme
                                            ) { prayer in
                                                selectedPrayer = prayer
                                            }
                                        }
                                    }

                                    // Custom prayers
                                    if !appState.customPrayers.isEmpty {
                                        PrayerSection(
                                            title: lm.t("pray.my_prayers"),
                                            icon: PrayerCategory.custom.icon,
                                            color: PrayerCategory.custom.color,
                                            prayers: appState.customPrayers,
                                            theme: theme
                                        ) { prayer in
                                            selectedPrayer = prayer
                                        }
                                    }
                                }
                            }

                            Spacer().frame(height: 40)
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingAddPrayer) {
                AddCustomPrayerView()
                    .environmentObject(appState)
                    .environmentObject(lm)
            }
            .sheet(item: $selectedPrayer) { prayer in
                PrayerPlayerView(prayer: prayer)
                    .environmentObject(appState)
                    .environmentObject(lm)
            }
            .onAppear {
                // Check if a category was selected from the home page
                if let category = appState.selectedPrayerCategory {
                    selectedCategory = category
                    appState.selectedPrayerCategory = nil // Reset it
                }
            }
        }
    }

    var groupedCategories: [PrayerCategory] {
        [.morning, .evening, .gratitude, .healing, .family, .guidance, .strength, .peace, .protection, .forgiveness, .anxiety, .relationship, .nation, .children]
    }
}

// MARK: - Nav Header

struct PrayNavHeader: View {
    @Binding var searchText: String
    let theme: AccentTheme
    let onAddPrayer: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager
    @FocusState private var searchFocused: Bool

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(lm.t("pray.title"))
                        .font(GraceFont.title(26))
                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    Text(String(format: lm.t("pray.library_count"), lm.localizedPrayers().count))
                        .font(GraceFont.caption(12))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                }
                Spacer()
                Button(action: onAddPrayer) {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(theme.gradient))
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            // Search bar
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.4))
                TextField(lm.t("pray.search"), text: $searchText)
                    .font(GraceFont.body(15))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    .focused($searchFocused)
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
                            .strokeBorder(searchFocused ? theme.primary.opacity(0.5) : Color.clear, lineWidth: 1)
                    )
            )
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Category Filter Chip

struct CategoryFilterChip: View {
    let label: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(label)
                    .font(GraceFont.label(13))
            }
            .foregroundColor(isSelected ? .white : (colorScheme == .dark ? .white.opacity(0.7) : Color.graceBrown.opacity(0.7)))
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected
                          ? LinearGradient(colors: [color, color.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                          : LinearGradient(colors: [colorScheme == .dark ? Color.white.opacity(0.08) : Color.graceBrown.opacity(0.07),
                                                    colorScheme == .dark ? Color.white.opacity(0.05) : Color.graceBrown.opacity(0.04)],
                                           startPoint: .leading, endPoint: .trailing))
                    .overlay(
                        Capsule()
                            .strokeBorder(isSelected ? Color.clear : (colorScheme == .dark ? Color.white.opacity(0.12) : Color.graceBrown.opacity(0.1)), lineWidth: 0.5)
                    )
            )
            .shadow(color: isSelected ? color.opacity(0.3) : .clear, radius: 6, x: 0, y: 3)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Prayer Section

struct PrayerSection: View {
    let title: String
    let icon: String
    let color: Color
    let prayers: [Prayer]
    let theme: AccentTheme
    let onSelect: (Prayer) -> Void
    @EnvironmentObject var appState: AppState
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(color)
                Text(title)
                    .font(GraceFont.heading(16))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                Spacer()
                Text("\(prayers.count)")
                    .font(GraceFont.caption(12))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.35) : Color.graceBrown.opacity(0.4))
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(prayers) { prayer in
                        PrayerCard(prayer: prayer, theme: theme) {
                            onSelect(prayer)
                        }
                        .frame(width: 260)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 4)
            }
        }
    }
}

// MARK: - Prayer Card

struct PrayerCard: View {
    let prayer: Prayer
    let theme: AccentTheme
    let action: () -> Void
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(prayer.category.color.opacity(0.15))
                        .frame(width: 38, height: 38)
                    Image(systemName: prayer.category.icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(prayer.category.color)
                }
                Spacer()
                // Heart button is its own tappable area — separate from the card tap
                Button {
                    appState.toggleFavorite(prayer: prayer)
                    GraceHaptics.light()
                } label: {
                    Image(systemName: appState.isFavorite(prayer) ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundColor(appState.isFavorite(prayer) ? .graceRose : (colorScheme == .dark ? .white.opacity(0.3) : Color.graceBrown.opacity(0.3)))
                        .padding(8)            // larger tap target
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(prayer.title)
                    .font(GraceFont.heading(16))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    .lineLimit(2)
                Text(prayer.body.prefix(90) + "…")
                    .font(GraceFont.caption(12))
                    .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.55))
                    .lineSpacing(3)
                    .lineLimit(3)
            }

            // Category label only — no arbitrary minute count
            HStack(spacing: 5) {
                Image(systemName: prayer.category.icon)
                    .font(.system(size: 10))
                Text(prayer.category.localizedName(lm))
                    .font(GraceFont.caption(11))
            }
            .foregroundColor(prayer.category.color.opacity(0.8))
        }
        .padding(16)
        .warmCard(cornerRadius: 20)
        // Card tap opens the player; heart button above handles its own tap
        .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .onTapGesture { action() }
    }
}

// MARK: - Empty State

struct EmptyPrayerState: View {
    let theme: AccentTheme
    @EnvironmentObject var lm: LanguageManager
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hands.sparkles")
                .font(.system(size: 48))
                .foregroundColor(theme.primary.opacity(0.4))
            Text(lm.t("pray.no_prayers"))
                .font(GraceFont.heading(18))
                .foregroundColor(.secondary)
            Text(lm.t("pray.no_prayers_sub"))
                .font(GraceFont.body(15))
                .foregroundColor(.secondary.opacity(0.7))
        }
    }
}

// MARK: - Add Custom Prayer

struct AddCustomPrayerView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.appTheme) var theme
    @State private var title: String = ""
    @State private var body_: String = ""
    @State private var category: PrayerCategory = .custom
    @State private var duration: Int = 3

    var body: some View {
        NavigationStack {
            Form {
                Section(lm.t("pray.prayer_title")) {
                    TextField(lm.t("pray.prayer_title"), text: $title)
                        .font(GraceFont.body(16))
                }
                Section(lm.t("pray.prayer_body")) {
                    TextEditor(text: $body_)
                        .font(GraceFont.bodySerif(16))
                        .frame(minHeight: 200)
                }
                Section(lm.t("pray.category")) {
                    Picker(lm.t("pray.category"), selection: $category) {
                        ForEach(PrayerCategory.allCases, id: \.self) { cat in
                            Label(cat.localizedName(lm), systemImage: cat.icon).tag(cat)
                        }
                    }
                }
                Section(lm.t("pray.duration")) {
                    Stepper(String(format: lm.t("pray.minutes"), duration), value: $duration, in: 1...30)
                }
            }
            .navigationTitle(lm.t("pray.add_title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(lm.t("pray.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(lm.t("pray.save")) {
                        let prayer = Prayer(
                            title: title,
                            body: body_,
                            category: category,
                            isCustom: true,
                            duration: duration
                        )
                        appState.addCustomPrayer(prayer)
                        dismiss()
                    }
                    .disabled(title.isEmpty || body_.isEmpty)
                    .tint(theme.primary)
                }
            }
        }
    }
}

// MARK: - Prayer Player

struct PrayerPlayerView: View {
    let prayer: Prayer
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme

    @State private var isTimerRunning: Bool = false
    @State private var elapsedSeconds: Int = 0
    @State private var timer: Timer? = nil
    @State private var fontSize: CGFloat = 18
    @State private var appeared: Bool = false
    @State private var completed: Bool = false

    private var initialFontSize: CGFloat { appState.settings.fontSize.pointSize }

    private var accentColor: Color { prayer.category.color }
    private var textColor: Color { colorScheme == .dark ? .white : Color.graceBrown }
    private var mutedColor: Color { colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.45) }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: colorScheme == .dark
                    ? [Color.graceNight, accentColor.opacity(0.10)]
                    : [Color(hex: "#FBF4E8"), accentColor.opacity(0.07)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {

                // ── Header ──────────────────────────────────────────────
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(mutedColor)
                            .padding(10)
                            .background(Circle().fill(colorScheme == .dark
                                ? Color.white.opacity(0.08) : Color.graceBrown.opacity(0.07)))
                    }
                    Spacer()
                    // Elapsed time — simple, no countdown pressure
                    if elapsedSeconds > 0 {
                        Text(timeString(elapsedSeconds))
                            .font(GraceFont.caption(13))
                            .foregroundColor(mutedColor)
                            .monospacedDigit()
                    }
                    Spacer()
                    Button {
                        appState.toggleFavorite(prayer: prayer)
                        GraceHaptics.light()
                    } label: {
                        Image(systemName: appState.isFavorite(prayer) ? "heart.fill" : "heart")
                            .font(.system(size: 20))
                            .foregroundColor(appState.isFavorite(prayer) ? .graceRose : mutedColor)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                // ── Category + Title ─────────────────────────────────────
                VStack(spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: prayer.category.icon)
                            .font(.system(size: 11))
                        Text(prayer.category.localizedName(lm).uppercased())
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                            .tracking(1.2)
                    }
                    .foregroundColor(accentColor)
                    .padding(.top, 10)

                    Text(prayer.title)
                        .font(GraceFont.title(24))
                        .foregroundColor(textColor)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Divider()
                    .padding(.horizontal, 32)
                    .padding(.top, 16)

                // ── Prayer Text ──────────────────────────────────────────
                ScrollView(showsIndicators: false) {
                    Text(prayer.body)
                        .font(.system(size: fontSize, weight: .light, design: .serif))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.88) : Color.graceBrown.opacity(0.88))
                        .lineSpacing(9)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, 32)
                        .padding(.top, 24)
                        .padding(.bottom, 32)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .offset(y: appeared ? 0 : 16)
                        .opacity(appeared ? 1 : 0)
                }

                Divider()
                    .padding(.horizontal, 32)

                // ── Font + Timer Controls ────────────────────────────────
                HStack(spacing: 44) {
                    Button {
                        fontSize = max(14, fontSize - 1)
                        GraceHaptics.light()
                    } label: {
                        Image(systemName: "textformat.size.smaller")
                            .font(.system(size: 19))
                            .foregroundColor(mutedColor)
                    }

                    // Play/pause = start/stop elapsed timer only
                    Button {
                        isTimerRunning.toggle()
                        isTimerRunning ? startTimer() : stopTimer()
                        GraceHaptics.medium()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(
                                    colors: [accentColor, accentColor.opacity(0.7)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 60, height: 60)
                                .shadow(color: accentColor.opacity(0.4), radius: 12, x: 0, y: 5)
                            Image(systemName: isTimerRunning ? "pause.fill" : "play.fill")
                                .font(.system(size: 22, weight: .semibold))
                                .foregroundColor(.white)
                                .offset(x: isTimerRunning ? 0 : 2)
                        }
                    }

                    Button {
                        fontSize = min(26, fontSize + 1)
                        GraceHaptics.light()
                    } label: {
                        Image(systemName: "textformat.size.larger")
                            .font(.system(size: 19))
                            .foregroundColor(mutedColor)
                    }
                }
                .padding(.vertical, 18)

                // ── Complete & Save — always visible ──────────────────────
                Button {
                    stopTimer()
                    GraceHaptics.success()
                    appState.logPrayerSession(
                        title: prayer.title,
                        durationSeconds: elapsedSeconds,
                        prayerId: prayer.id
                    )
                    withAnimation { completed = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { dismiss() }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: completed ? "checkmark.circle.fill" : "checkmark")
                            .font(.system(size: 16, weight: .semibold))
                        Text(completed ? lm.t("pray.saved") : lm.t("pray.complete"))
                            .font(GraceFont.label(16))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(completed
                                  ? LinearGradient(colors: [Color.graceSage, Color.graceSage.opacity(0.7)],
                                                   startPoint: .leading, endPoint: .trailing)
                                  : LinearGradient(colors: [accentColor, accentColor.opacity(0.75)],
                                                   startPoint: .leading, endPoint: .trailing))
                            .shadow(color: accentColor.opacity(0.35), radius: 10, x: 0, y: 4)
                    )
                }
                .padding(.horizontal, 28)
                .padding(.bottom, 32)
                .disabled(completed)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.5).delay(0.15)) { appeared = true }
            fontSize = initialFontSize

            // Start background sound with fade in if enabled
            if appState.settings.backgroundSound != .none_ {
                AudioManager.shared.playBackgroundSound(appState.settings.backgroundSound, fadeIn: true)
            }
        }
        .onDisappear {
            stopTimer()
            // Fade out background sound when leaving prayer
            AudioManager.shared.stopBackgroundSound(fadeOut: true)
        }
    }

    private func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            elapsedSeconds += 1
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
    }
}
