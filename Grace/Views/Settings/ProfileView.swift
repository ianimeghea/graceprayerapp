import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme
    @State private var showingReminders: Bool = false
    @State private var showingPaywall: Bool = false
    @State private var editingName: Bool = false
    @State private var nameInput: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                (colorScheme == .dark ? Color.graceNight : Color(hex: "#FBF4E8"))
                    .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {

                        // MARK: Profile Header Card
                        ProfileHeaderCard(
                            appState: appState,
                            theme: theme,
                            editingName: $editingName,
                            nameInput: $nameInput
                        )
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                        // MARK: Stats Grid
                        StatsGridCard(appState: appState, theme: theme)
                            .padding(.horizontal, 20)

                        // MARK: Premium CTA (if not premium)
                        if !appState.isPremium {
                            PremiumBannerCard(theme: theme) {
                                showingPaywall = true
                            }
                            .padding(.horizontal, 20)
                        }

                        // MARK: Appearance
                        SettingsSection(title: lm.t("profile.section.appearance")) {
                            ThemePickerRow(theme: theme)
                            Divider().padding(.leading, 50)
                            FontSizeRow(settings: $appState.settings, theme: theme)
                        }

                        // MARK: Prayer Experience
                        SettingsSection(title: lm.t("profile.section.experience")) {
                            if appState.isPremium {
                                NavigationLink {
                                    RemindersView()
                                } label: {
                                    SettingsRow(icon: "bell.fill", color: .graceGold, title: lm.t("profile.reminders"),
                                                subtitle: "\(appState.reminders.filter { $0.isEnabled }.count) active")
                                }
                            } else {
                                Button {
                                    appState.showingPaywall = true
                                    GraceHaptics.light()
                                } label: {
                                    SettingsRow(icon: "bell.fill", color: .graceGold, title: lm.t("profile.reminders"),
                                                subtitle: "Premium", trailingIcon: "lock.fill")
                                }
                                .buttonStyle(.plain)
                            }
                            Divider().padding(.leading, 50)
                            if appState.isPremium {
                                BackgroundSoundRow(settings: $appState.settings, theme: theme)
                            } else {
                                Button {
                                    appState.showingPaywall = true
                                    GraceHaptics.light()
                                } label: {
                                    SettingsRow(icon: "music.note", color: .graceSkyBlue, title: lm.t("profile.bg_sound"),
                                                subtitle: "Premium", trailingIcon: "lock.fill")
                                }
                                .buttonStyle(.plain)
                            }
                        }

                        // MARK: Personalization
                        SettingsSection(title: lm.t("profile.section.intentions")) {
                            IntentionsRow(profile: $appState.userProfile, theme: theme)
                        }

                        // MARK: Language
                        SettingsSection(title: lm.t("profile.section.language")) {
                            LanguagePickerRow(theme: theme)
                        }

                        // MARK: About
                        SettingsSection(title: lm.t("profile.section.about")) {
                            SettingsRow(icon: "cross.fill", color: .graceAmber, title: lm.t("profile.about_grace"), subtitle: lm.t("profile.version"))
                            Divider().padding(.leading, 50)
                            Link(destination: URL(string: "https://grace-prayers-privacy.netlify.app")!) {
                                SettingsRow(icon: "hand.raised.fill", color: .graceSkyBlue, title: lm.t("profile.privacy"), subtitle: nil)
                            }
                            .buttonStyle(.plain)
                            Divider().padding(.leading, 50)
                            Link(destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!) {
                                SettingsRow(icon: "doc.text.fill", color: .graceSage, title: lm.t("profile.terms"), subtitle: nil)
                            }
                            .buttonStyle(.plain)
                            Divider().padding(.leading, 50)
                            Button {
                                GraceHaptics.medium()
                                appState.hasCompletedOnboarding = false
                            } label: {
                                SettingsRow(icon: "arrow.counterclockwise", color: .graceRose, title: lm.t("profile.restart_onboarding"), subtitle: nil)
                            }
                            .buttonStyle(.plain)
                        }

                        // Bottom verse
                        VStack(spacing: 8) {
                            Text(lm.t("profile.verse"))
                                .font(GraceFont.italic(14))
                                .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.45))
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .padding(.horizontal, 40)
                        .padding(.top, 8)
                        .padding(.bottom, 40)
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
                    .environmentObject(lm)
            }
            .onChange(of: appState.settings) {
                appState.updateSettings(appState.settings)
            }
        }
    }
}

// MARK: - Profile Header Card

struct ProfileHeaderCard: View {
    @ObservedObject var appState: AppState
    let theme: AccentTheme
    @Binding var editingName: Bool
    @Binding var nameInput: String
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                // Avatar
                ZStack {
                    Circle()
                        .fill(theme.gradient)
                        .frame(width: 64, height: 64)
                        .shadow(color: theme.primary.opacity(0.3), radius: 10)
                    Text(avatarInitial)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    if editingName {
                        TextField(lm.t("profile.your_name"), text: $nameInput)
                            .font(GraceFont.heading(20))
                            .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                            .submitLabel(.done)
                            .onSubmit {
                                appState.userProfile.name = nameInput.trimmingCharacters(in: .whitespaces)
                                editingName = false
                            }
                    } else {
                        HStack(spacing: 8) {
                            Text(appState.userProfile.name.isEmpty ? "Your Name" : appState.userProfile.name)
                                .font(GraceFont.heading(20))
                                .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                            Button {
                                nameInput = appState.userProfile.name
                                editingName = true
                                GraceHaptics.light()
                            } label: {
                                Image(systemName: "pencil.circle.fill")
                                    .font(.system(size: 16))
                                    .foregroundColor(theme.primary.opacity(0.6))
                            }
                        }
                    }

                    if appState.isPremium {
                        HStack(spacing: 5) {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 10))
                            Text(lm.t("premium.grace_premium"))
                                .font(GraceFont.label(12))
                        }
                        .foregroundColor(Color.graceGold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.graceGold.opacity(0.12))
                                .overlay(Capsule().strokeBorder(Color.graceGold.opacity(0.3), lineWidth: 0.8))
                        )
                    } else {
                        Text(lm.t("premium.free_plan"))
                            .font(GraceFont.caption(12))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.4) : Color.graceBrown.opacity(0.45))
                    }
                }
                Spacer()
            }
            .padding(20)
        }
        .warmCard(cornerRadius: 22)
    }

    var avatarInitial: String {
        let name = appState.userProfile.name
        return name.isEmpty ? "G" : String(name.prefix(1).uppercased())
    }
}

// MARK: - Stats Grid

struct StatsGridCard: View {
    @ObservedObject var appState: AppState
    let theme: AccentTheme
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var statValues: [String] {
        [
            "\(appState.currentStreak)",
            "\(appState.totalPrayerMinutes)",
            "\(appState.prayerSessions.count)",
            "\(appState.journalEntries.count)",
            "\(appState.savedVerses.count)",
            "\(appState.prayerRequests.filter { $0.isAnswered }.count)",
        ]
    }

    var statColors: [Color] { [.orange, .graceAmber, .graceGold, .graceRose, .graceSkyBlue, .graceSage] }
    var statIcons: [String] { ["flame.fill", "clock.fill", "cross.fill", "book.fill", "bookmark.fill", "checkmark.seal.fill"] }
    var statLabels: [String] {
        [
            lm.t("profile.stat.streak"),
            lm.t("profile.stat.mins"),
            lm.t("profile.stat.prayers"),
            lm.t("profile.stat.entries"),
            lm.t("profile.stat.verses"),
            lm.t("profile.stat.answered"),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(lm.t("profile.my_journey").uppercased())
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .tracking(1.0)
                .foregroundColor(theme.primary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(0..<6, id: \.self) { i in
                    let isStreakLocked = i == 0 && !appState.isPremium
                    VStack(spacing: 6) {
                        Image(systemName: isStreakLocked ? "lock.fill" : statIcons[i])
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(statColors[i].opacity(isStreakLocked ? 0.4 : 1.0))
                        Text(isStreakLocked ? "—" : statValues[i])
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor((colorScheme == .dark ? Color.white : Color.graceBrown).opacity(isStreakLocked ? 0.35 : 1.0))
                        Text(statLabels[i])
                            .font(GraceFont.caption(10))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .warmCard(cornerRadius: 16)
                }
            }
        }
    }
}

// MARK: - Premium Banner

struct PremiumBannerCard: View {
    let theme: AccentTheme
    let action: () -> Void
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Color.graceGold)

                VStack(alignment: .leading, spacing: 3) {
                    Text(lm.t("premium.unlock_grace"))
                        .font(GraceFont.heading(16))
                        .foregroundColor(.white)
                    Text(lm.t("premium.banner_sub"))
                        .font(GraceFont.caption(12))
                        .foregroundColor(.white.opacity(0.7))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(LinearGradient(colors: [Color.graceAmber, Color.graceDeepAmber],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
                    .shadow(color: Color.graceAmber.opacity(0.4), radius: 14, x: 0, y: 6)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Settings Section

struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .tracking(1.0)
                .foregroundColor(.secondary)
                .padding(.horizontal, 24)

            VStack(spacing: 0) {
                content
            }
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(colorScheme == .dark ? Color.graceMidnight : Color.graceWarmWhite)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.graceLightGold.opacity(0.35), lineWidth: 0.5)
                    )
                    .shadow(color: Color.graceAmber.opacity(0.08), radius: 10, x: 0, y: 3)
            )
            .padding(.horizontal, 20)
        }
    }
}

// MARK: - Settings Row

struct SettingsRow: View {
    let icon: String
    let color: Color
    let title: String
    let subtitle: String?
    var trailingIcon: String? = nil
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(color.opacity(0.15))
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
            }
            Text(title)
                .font(GraceFont.body(15))
                .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
            Spacer()
            if let sub = subtitle {
                Text(sub)
                    .font(GraceFont.caption(13))
                    .foregroundColor(.secondary)
            }
            Image(systemName: trailingIcon ?? "chevron.right")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(trailingIcon != nil ? .secondary : .secondary.opacity(0.5))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }
}

struct SettingsToggleRow: View {
    let icon: String
    let color: Color
    let title: String
    let subtitle: String
    @Binding var isOn: Bool
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(color.opacity(0.15))
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(GraceFont.body(15))
                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                Text(subtitle)
                    .font(GraceFont.caption(12))
                    .foregroundColor(.secondary)
            }
            Spacer()
            Toggle("", isOn: $isOn)
                .tint(theme.primary)
                .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Theme Picker Row

struct ThemePickerRow: View {
    let theme: AccentTheme
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
                GraceHaptics.light()
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(theme.primary.opacity(0.15))
                            .frame(width: 34, height: 34)
                        Image(systemName: "paintbrush.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(theme.primary)
                    }
                    Text(lm.t("profile.theme"))
                        .font(GraceFont.body(15))
                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    Spacer()
                    Text(appState.settings.accentTheme.rawValue)
                        .font(GraceFont.caption(13))
                        .foregroundColor(.secondary)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.5))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 0) {
                    Divider().padding(.leading, 50)
                    HStack(spacing: 12) {
                        ForEach(AccentTheme.allCases, id: \.self) { t in
                            let isPremiumTheme = t != .amber
                            let isLocked = isPremiumTheme && !appState.isPremium
                            Button {
                                if isLocked {
                                    appState.showingPaywall = true
                                    GraceHaptics.light()
                                } else {
                                    appState.settings.accentTheme = t
                                    appState.updateSettings(appState.settings)
                                    GraceHaptics.light()
                                }
                            } label: {
                                VStack(spacing: 6) {
                                    ZStack {
                                        Circle()
                                            .fill(isLocked ? t.gradient.opacity(0.45) : t.gradient.opacity(1.0))
                                            .frame(width: 32, height: 32)
                                            .overlay(
                                                Circle()
                                                    .strokeBorder(appState.settings.accentTheme == t ? t.primary : Color.clear, lineWidth: 2.5)
                                                    .padding(-3)
                                            )
                                        if isLocked {
                                            Image(systemName: "lock.fill")
                                                .font(.system(size: 10, weight: .semibold))
                                                .foregroundColor(.white)
                                        }
                                    }
                                    Text(t.rawValue)
                                        .font(GraceFont.caption(10))
                                        .foregroundColor(isLocked ? .secondary.opacity(0.5) : (appState.settings.accentTheme == t ? t.primary : .secondary))
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Font Size Row

struct FontSizeRow: View {
    @Binding var settings: AppSettings
    let theme: AccentTheme
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.gracePurple.opacity(0.15))
                    .frame(width: 34, height: 34)
                Image(systemName: "textformat.size")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.gracePurple)
            }
            Text(lm.t("profile.text_size"))
                .font(GraceFont.body(15))
                .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
            Spacer()
            HStack(spacing: 4) {
                ForEach(FontSize.allCases, id: \.self) { size in
                    Button {
                        settings.fontSize = size
                        GraceHaptics.light()
                    } label: {
                        Text(size.rawValue)
                            .font(GraceFont.caption(12))
                            .foregroundColor(settings.fontSize == size ? .white : .secondary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(settings.fontSize == size ? theme.primary : Color.gray.opacity(0.1))
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }
}

// MARK: - Background Sound Row

struct BackgroundSoundRow: View {
    @Binding var settings: AppSettings
    let theme: AccentTheme
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
                GraceHaptics.light()
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.graceSkyBlue.opacity(0.15))
                            .frame(width: 34, height: 34)
                        Image(systemName: "music.note")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.graceSkyBlue)
                    }
                    Text(lm.t("profile.bg_sound"))
                        .font(GraceFont.body(15))
                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    Spacer()
                    Text(settings.backgroundSound.localizedName(lm))
                        .font(GraceFont.caption(13))
                        .foregroundColor(.secondary)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.5))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 0) {
                    Divider().padding(.leading, 50)
                    ForEach(BackgroundSound.allCases, id: \.self) { sound in
                        Button {
                            settings.backgroundSound = sound
                            appState.updateSettings(settings)
                            GraceHaptics.light()
                            
                            // Play a short 3-second preview of the selected sound
                            if sound != .none_ {
                                AudioManager.shared.previewSound(sound)
                            } else {
                                AudioManager.shared.stopPreview()
                            }
                        } label: {
                            HStack {
                                Text(sound.localizedName(lm))
                                    .font(GraceFont.body(14))
                                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                                Spacer()
                                if settings.backgroundSound == sound {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(theme.primary)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if sound != BackgroundSound.allCases.last {
                            Divider().padding(.leading, 20)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Intentions Row

struct IntentionsRow: View {
    @Binding var profile: UserProfile
    let theme: AccentTheme
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager
    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
                GraceHaptics.light()
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.graceAmber.opacity(0.15))
                            .frame(width: 34, height: 34)
                        Image(systemName: "heart.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.graceAmber)
                    }
                    Text(lm.t("profile.section.intentions"))
                        .font(GraceFont.body(15))
                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    Spacer()
                    Text("\(profile.prayerIntentions.count) selected")
                        .font(GraceFont.caption(13))
                        .foregroundColor(.secondary)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.5))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 0) {
                    Divider().padding(.leading, 50)
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(PrayerIntention.allCases, id: \.self) { intention in
                            Button {
                                if profile.prayerIntentions.contains(intention) {
                                    profile.prayerIntentions.remove(intention)
                                } else {
                                    profile.prayerIntentions.insert(intention)
                                }
                                GraceHaptics.light()
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: intention.icon)
                                        .font(.system(size: 12))
                                    Text(intention.localizedName(lm))
                                        .font(GraceFont.caption(12))
                                        .lineLimit(2)
                                    Spacer()
                                    if profile.prayerIntentions.contains(intention) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .font(.system(size: 13))
                                            .foregroundColor(theme.primary)
                                    }
                                }
                                .foregroundColor(profile.prayerIntentions.contains(intention)
                                                 ? theme.primary
                                                 : (colorScheme == .dark ? .white.opacity(0.7) : Color.graceBrown.opacity(0.7)))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(profile.prayerIntentions.contains(intention)
                                              ? theme.primary.opacity(0.1)
                                              : Color.gray.opacity(0.05))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .strokeBorder(profile.prayerIntentions.contains(intention)
                                                              ? theme.primary.opacity(0.3)
                                                              : Color.gray.opacity(0.15),
                                                              lineWidth: 0.8)
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(14)
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

// MARK: - Language Picker Row

struct LanguagePickerRow: View {
    let theme: AccentTheme
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @State private var isExpanded: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.3)) { isExpanded.toggle() }
                GraceHaptics.light()
            } label: {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.graceSkyBlue.opacity(0.15))
                            .frame(width: 34, height: 34)
                        Image(systemName: "globe")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.graceSkyBlue)
                    }
                    Text(lm.t("profile.section.language"))
                        .font(GraceFont.body(15))
                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                    Spacer()
                    Text("\(lm.currentLanguage.flag) \(lm.currentLanguage.displayName)")
                        .font(GraceFont.caption(13))
                        .foregroundColor(.secondary)
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary.opacity(0.5))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 0) {
                    Divider().padding(.leading, 50)
                    ForEach(AppLanguage.allCases, id: \.self) { lang in
                        Button {
                            lm.setLanguage(lang)
                            GraceHaptics.light()
                        } label: {
                            HStack {
                                Text("\(lang.flag) \(lang.displayName)")
                                    .font(GraceFont.body(14))
                                    .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                                Spacer()
                                if lm.currentLanguage == lang {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(theme.primary)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if lang != AppLanguage.allCases.last {
                            Divider().padding(.leading, 20)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}
