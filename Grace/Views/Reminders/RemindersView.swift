import SwiftUI

struct RemindersView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.appTheme) var theme
    @State private var showingAddReminder: Bool = false

    private var canAddReminder: Bool { appState.isPremium }

    var body: some View {
        ZStack {
            (colorScheme == .dark ? Color.graceNight : Color(hex: "#FBF4E8"))
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(lm.t("reminder.title"))
                            .font(GraceFont.title(26))
                            .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                        Text(lm.t("reminder.subtitle"))
                            .font(GraceFont.caption(12))
                            .foregroundColor(colorScheme == .dark ? .white.opacity(0.45) : Color.graceBrown.opacity(0.5))
                    }
                    Spacer()
                    Button {
                        if canAddReminder {
                            showingAddReminder = true
                        } else {
                            appState.showingPaywall = true
                        }
                        GraceHaptics.light()
                    } label: {
                        ZStack {
                            Circle().fill(canAddReminder ? theme.gradient : LinearGradient(colors: [Color.gray.opacity(0.25), Color.gray.opacity(0.25)], startPoint: .top, endPoint: .bottom))
                                .frame(width: 36, height: 36)
                            Image(systemName: canAddReminder ? "plus" : "lock.fill")
                                .font(.system(size: canAddReminder ? 16 : 13, weight: .semibold))
                                .foregroundColor(canAddReminder ? .white : .secondary)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 16)

                if appState.reminders.isEmpty {
                    EmptyRemindersState(theme: theme, onAdd: {
                        if canAddReminder { showingAddReminder = true } else { appState.showingPaywall = true }
                    })
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 14) {
                            // Info card
                            HStack(spacing: 14) {
                                Image(systemName: "bell.badge.fill")
                                    .font(.system(size: 22))
                                    .foregroundColor(theme.primary)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(lm.t("reminder.schedule"))
                                        .font(GraceFont.heading(15))
                                        .foregroundColor(colorScheme == .dark ? .white : Color.graceBrown)
                                    Text({
                                        let n = appState.reminders.filter { $0.isEnabled }.count
                                        return String(format: lm.t("reminder.active"), n)
                                    }())
                                        .font(GraceFont.caption(13))
                                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.55))
                                }
                                Spacer()
                            }
                            .padding(16)
                            .warmCard(cornerRadius: 18)
                            .padding(.horizontal, 20)

                            ForEach(appState.reminders) { reminder in
                                ReminderCard(reminder: reminder, theme: theme) {
                                    appState.toggleReminder(reminder)
                                } onDelete: {
                                    appState.deleteReminder(reminder)
                                }
                                .padding(.horizontal, 20)
                            }

                            Spacer().frame(height: 40)
                        }
                        .padding(.top, 8)
                    }
                }
            }
        }
        .navigationTitle(lm.t("profile.reminders"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingAddReminder) {
            AddReminderView()
                .environmentObject(lm)
        }
        .onAppear {
            appState.requestNotificationPermission()
        }
    }
}

// MARK: - Reminder Card

struct ReminderCard: View {
    let reminder: PrayerReminder
    let theme: AccentTheme
    let onToggle: () -> Void
    let onDelete: () -> Void
    @Environment(\.colorScheme) var colorScheme
    @EnvironmentObject var lm: LanguageManager
    @State private var showingEdit: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                // Category icon
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(reminder.isEnabled
                              ? reminder.category.color.opacity(0.15)
                              : Color.gray.opacity(0.1))
                        .frame(width: 48, height: 48)
                    Image(systemName: reminder.category.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(reminder.isEnabled ? reminder.category.color : .gray.opacity(0.5))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(reminder.title)
                        .font(GraceFont.heading(16))
                        .foregroundColor(reminder.isEnabled
                                         ? (colorScheme == .dark ? .white : Color.graceBrown)
                                         : .secondary)
                    Text(reminder.time, style: .time)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(reminder.isEnabled ? theme.primary : .secondary)
                    HStack(spacing: 6) {
                        ForEach(Weekday.allCases, id: \.self) { day in
                            Text(day.localizedShortName(lm).prefix(1))
                                .font(.system(size: 11, weight: .semibold, design: .rounded))
                                .foregroundColor(reminder.days.contains(day)
                                                 ? (reminder.isEnabled ? theme.primary : .secondary)
                                                 : (colorScheme == .dark ? .white.opacity(0.2) : Color.graceBrown.opacity(0.2)))
                        }
                    }
                }

                Spacer()

                Toggle("", isOn: Binding(
                    get: { reminder.isEnabled },
                    set: { _ in onToggle() }
                ))
                .tint(theme.primary)
                .labelsHidden()
            }
            .padding(18)

            if reminder.isEnabled {
                Divider()
                    .padding(.horizontal, 18)
                HStack {
                    Text(reminder.message)
                        .font(GraceFont.caption(13))
                        .foregroundColor(colorScheme == .dark ? .white.opacity(0.5) : Color.graceBrown.opacity(0.55))
                        .lineLimit(1)
                    Spacer()
                    Button {
                        withAnimation { onDelete() }
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 13))
                            .foregroundColor(.red.opacity(0.5))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
            }
        }
        .warmCard(cornerRadius: 20)
    }
}

// MARK: - Add Reminder View

struct AddReminderView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var lm: LanguageManager
    @Environment(\.dismiss) var dismiss
    @Environment(\.appTheme) var theme

    @State private var title: String = "Prayer Time"
    @State private var message: String = "Time to spend a moment with God 🙏"
    @State private var selectedTime: Date = {
        var components = DateComponents()
        components.hour = 8
        components.minute = 0
        return Calendar.current.date(from: components) ?? Date()
    }()
    @State private var selectedDays: Set<Weekday> = Set(Weekday.allCases)
    @State private var selectedCategory: PrayerCategory = .morning
    @State private var selectedSound: ReminderSound = .gentle

    var body: some View {
        NavigationStack {
            Form {
                Section(lm.t("reminder.details")) {
                    TextField(lm.t("reminder.title_placeholder"), text: $title)
                    TextField(lm.t("reminder.message_placeholder"), text: $message)
                }

                Section(lm.t("reminder.time")) {
                    DatePicker(lm.t("reminder.prayer_time"), selection: $selectedTime, displayedComponents: .hourAndMinute)
                        .tint(theme.primary)
                }

                Section(lm.t("reminder.repeat")) {
                    HStack(spacing: 8) {
                        ForEach(Weekday.allCases, id: \.self) { day in
                            Button {
                                if selectedDays.contains(day) {
                                    selectedDays.remove(day)
                                } else {
                                    selectedDays.insert(day)
                                }
                                GraceHaptics.light()
                            } label: {
                                Text(day.localizedShortName(lm).prefix(1))
                                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                                    .foregroundColor(selectedDays.contains(day) ? .white : .secondary)
                                    .frame(width: 36, height: 36)
                                    .background(
                                        Circle()
                                            .fill(selectedDays.contains(day) ? theme.primary : Color.gray.opacity(0.12))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)

                    // Quick select buttons
                    HStack(spacing: 10) {
                        QuickDayButton(label: lm.t("reminder.everyday")) {
                            selectedDays = Set(Weekday.allCases)
                        }
                        QuickDayButton(label: lm.t("reminder.weekdays")) {
                            selectedDays = Set([.monday, .tuesday, .wednesday, .thursday, .friday])
                        }
                        QuickDayButton(label: lm.t("reminder.weekends")) {
                            selectedDays = Set([.saturday, .sunday])
                        }
                    }
                }

                Section(lm.t("reminder.category")) {
                    Picker(lm.t("reminder.category"), selection: $selectedCategory) {
                        ForEach(PrayerCategory.allCases, id: \.self) { cat in
                            Label(cat.localizedName(lm), systemImage: cat.icon).tag(cat)
                        }
                    }
                    .tint(theme.primary)
                }

                Section(lm.t("reminder.sound")) {
                    Picker(lm.t("reminder.sound"), selection: $selectedSound) {
                        ForEach(ReminderSound.allCases, id: \.self) { sound in
                            Text(sound.localizedName(lm)).tag(sound)
                        }
                    }
                    .tint(theme.primary)
                }

                Section {
                    Text("\"Pray continually; give thanks in all circumstances\" — 1 Thessalonians 5:17-18")
                        .font(GraceFont.italic(13))
                        .foregroundColor(.secondary)
                        .lineSpacing(4)
                }
            }
            .navigationTitle(lm.t("reminder.new"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(lm.t("reminder.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(lm.t("reminder.save")) {
                        let reminder = PrayerReminder(
                            title: title,
                            message: message,
                            time: selectedTime,
                            days: selectedDays,
                            sound: selectedSound,
                            category: selectedCategory
                        )
                        appState.addReminder(reminder)
                        dismiss()
                    }
                    .disabled(title.isEmpty || selectedDays.isEmpty)
                    .tint(theme.primary)
                }
            }
        }
    }
}

struct QuickDayButton: View {
    let label: String
    let action: () -> Void

    var body: some View {
        Button(label, action: action)
            .font(GraceFont.caption(12))
            .foregroundColor(.secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color.gray.opacity(0.1))
            )
            .buttonStyle(.plain)
    }
}

struct EmptyRemindersState: View {
    let theme: AccentTheme
    let onAdd: () -> Void
    @EnvironmentObject var lm: LanguageManager

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "bell.slash")
                .font(.system(size: 52))
                .foregroundColor(theme.primary.opacity(0.3))
            VStack(spacing: 8) {
                Text(lm.t("reminder.none"))
                    .font(GraceFont.heading(18))
                    .foregroundColor(.secondary)
                Text(lm.t("reminder.subtitle"))
                    .font(GraceFont.body(15))
                    .foregroundColor(.secondary.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            Button(lm.t("reminder.add_first"), action: onAdd)
                .font(GraceFont.label(15))
                .foregroundColor(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(theme.gradient)
                )
            Spacer()
        }
        .padding(.horizontal, 40)
    }
}
