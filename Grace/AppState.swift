import Foundation
import SwiftUI
import UserNotifications

@MainActor
class AppState: ObservableObject {

    // MARK: - Onboarding
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("hasDismissedPaywall")    var hasDismissedPaywall: Bool = false
    
    // Premium status is now checked via StoreKit, but we keep a cached version
    @AppStorage("isPremium") var isPremium: Bool = false

    // MARK: - User Profile
    @Published var userProfile: UserProfile = UserProfile()

    // MARK: - App Settings
    @Published var settings: AppSettings = AppSettings()

    // MARK: - Prayer Data
    @Published var favoritePrayers: [UUID] = []
    @Published var customPrayers: [Prayer] = []
    @Published var prayerSessions: [PrayerSession] = []

    // MARK: - Journal
    @Published var journalEntries: [JournalEntry] = []
    @Published var prayerRequests: [PrayerRequest] = []

    // MARK: - Scripture
    @Published var savedVerses: [BibleVerse] = []

    // MARK: - Reminders
    @Published var reminders: [PrayerReminder] = []

    // MARK: - Streak
    @Published var currentStreak: Int = 0
    @Published var longestStreak: Int = 0
    @Published var totalPrayerMinutes: Int = 0
    @Published var lastPrayerDate: Date?

    // MARK: - UI State
    @Published var selectedTab: Int = 0
    @Published var showingPaywall: Bool = false
    @Published var selectedPrayerCategory: PrayerCategory? = nil

    init() {
        loadPersistedData()
        calculateStreak()
    }

    // MARK: - Streak Calculation

    func calculateStreak() {
        guard !prayerSessions.isEmpty else {
            currentStreak = 0
            return
        }
        let calendar = Calendar.current
        let sortedDates = prayerSessions
            .map { calendar.startOfDay(for: $0.date) }
            .sorted(by: >)
        var streak = 0
        var checkDate = calendar.startOfDay(for: Date())
        for date in sortedDates {
            if calendar.isDate(date, inSameDayAs: checkDate) {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else if date < checkDate {
                break
            }
        }
        currentStreak = streak
        longestStreak = max(longestStreak, streak)
        totalPrayerMinutes = prayerSessions.reduce(0) { $0 + ($1.durationSeconds / 60) }
    }

    func logPrayerSession(title: String, durationSeconds: Int, prayerId: UUID? = nil) {
        let session = PrayerSession(
            durationSeconds: durationSeconds,
            prayerId: prayerId,
            prayerTitle: title
        )
        prayerSessions.append(session)
        lastPrayerDate = Date()
        calculateStreak()
        savePersistedData()
        GraceHaptics.success()
    }

    // MARK: - Prayers

    var allPrayers: [Prayer] {
        PrayerData.allPrayers + customPrayers
    }

    func toggleFavorite(prayer: Prayer) {
        if favoritePrayers.contains(prayer.id) {
            favoritePrayers.removeAll { $0 == prayer.id }
        } else {
            favoritePrayers.append(prayer.id)
        }
        savePersistedData()
        GraceHaptics.light()
    }

    func isFavorite(_ prayer: Prayer) -> Bool {
        favoritePrayers.contains(prayer.id)
    }

    func addCustomPrayer(_ prayer: Prayer) {
        customPrayers.append(prayer)
        savePersistedData()
    }

    func deleteCustomPrayer(_ prayer: Prayer) {
        customPrayers.removeAll { $0.id == prayer.id }
        savePersistedData()
    }

    // MARK: - Journal

    func addJournalEntry(_ entry: JournalEntry) {
        journalEntries.insert(entry, at: 0)
        savePersistedData()
    }

    func updateJournalEntry(_ entry: JournalEntry) {
        if let idx = journalEntries.firstIndex(where: { $0.id == entry.id }) {
            journalEntries[idx] = entry
            savePersistedData()
        }
    }

    func deleteJournalEntry(_ entry: JournalEntry) {
        journalEntries.removeAll { $0.id == entry.id }
        savePersistedData()
    }

    func addPrayerRequest(_ request: PrayerRequest) {
        prayerRequests.insert(request, at: 0)
        savePersistedData()
    }

    func markPrayerRequestAnswered(_ request: PrayerRequest) {
        if let idx = prayerRequests.firstIndex(where: { $0.id == request.id }) {
            prayerRequests[idx].isAnswered = true
            prayerRequests[idx].answeredAt = Date()
            savePersistedData()
            GraceHaptics.success()
        }
    }

    // MARK: - Scripture

    func toggleSavedVerse(_ verse: BibleVerse) {
        if let index = savedVerses.firstIndex(where: { $0.id == verse.id }) {
            savedVerses.remove(at: index)
        } else {
            savedVerses.append(verse)
        }
        savePersistedData()
        GraceHaptics.light()
    }

    func isVerseSaved(_ verse: BibleVerse) -> Bool {
        savedVerses.contains(where: { $0.id == verse.id })
    }

    // MARK: - Reminders

    func addReminder(_ reminder: PrayerReminder) {
        reminders.append(reminder)
        scheduleNotification(for: reminder)
        savePersistedData()
    }

    func toggleReminder(_ reminder: PrayerReminder) {
        if let idx = reminders.firstIndex(where: { $0.id == reminder.id }) {
            reminders[idx].isEnabled.toggle()
            if reminders[idx].isEnabled {
                scheduleNotification(for: reminders[idx])
            } else {
                cancelNotification(for: reminder)
            }
            savePersistedData()
        }
    }

    func deleteReminder(_ reminder: PrayerReminder) {
        cancelNotification(for: reminder)
        reminders.removeAll { $0.id == reminder.id }
        savePersistedData()
    }

    // MARK: - Notifications

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .notDetermined:
                UNUserNotificationCenter.current().requestAuthorization(
                    options: [.alert, .sound, .badge]
                ) { granted, _ in
                    // Re-schedule any existing reminders once permission is granted
                    if granted {
                        DispatchQueue.main.async {
                            self.reminders.filter { $0.isEnabled }.forEach {
                                self.scheduleNotification(for: $0)
                            }
                        }
                    }
                }
            case .denied:
                break // User explicitly denied — respect their choice
            case .authorized, .provisional, .ephemeral:
                break // Already have permission
            @unknown default:
                break
            }
        }
    }

    private func scheduleNotification(for reminder: PrayerReminder) {
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.message
        content.sound = .default

        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: reminder.time)

        for day in reminder.days {
            var triggerComponents = DateComponents()
            triggerComponents.weekday = day.rawValue
            triggerComponents.hour = components.hour
            triggerComponents.minute = components.minute

            let trigger = UNCalendarNotificationTrigger(dateMatching: triggerComponents, repeats: true)
            let identifier = "\(reminder.id.uuidString)-\(day.rawValue)"
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            UNUserNotificationCenter.current().add(request)
        }
    }

    private func cancelNotification(for reminder: PrayerReminder) {
        let ids = reminder.days.map { "\(reminder.id.uuidString)-\($0.rawValue)" }
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ids)
    }

    // MARK: - Time of Day

    var timeOfDayGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<21: return "Good Evening"
        default:      return "Good Evening"
        }
    }

    var timeOfDayIcon: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "sun.horizon.fill"
        case 12..<17: return "sun.max.fill"
        case 17..<21: return "sunset.fill"
        default:      return "moon.stars.fill"
        }
    }

    var prayedToday: Bool {
        guard let last = lastPrayerDate else { return false }
        return Calendar.current.isDateInToday(last)
    }

    // MARK: - Persistence

    func savePersistedData() {
        let encoder = JSONEncoder()
        if let encoded = try? encoder.encode(customPrayers) {
            UserDefaults.standard.set(encoded, forKey: "customPrayers")
        }
        if let encoded = try? encoder.encode(favoritePrayers) {
            UserDefaults.standard.set(encoded, forKey: "favoritePrayers")
        }
        if let encoded = try? encoder.encode(journalEntries) {
            UserDefaults.standard.set(encoded, forKey: "journalEntries")
        }
        if let encoded = try? encoder.encode(prayerRequests) {
            UserDefaults.standard.set(encoded, forKey: "prayerRequests")
        }
        if let encoded = try? encoder.encode(savedVerses) {
            UserDefaults.standard.set(encoded, forKey: "savedVerses")
        }
        if let encoded = try? encoder.encode(reminders) {
            UserDefaults.standard.set(encoded, forKey: "reminders")
        }
        if let encoded = try? encoder.encode(prayerSessions) {
            UserDefaults.standard.set(encoded, forKey: "prayerSessions")
        }
        if let encoded = try? encoder.encode(userProfile) {
            UserDefaults.standard.set(encoded, forKey: "userProfile")
        }
        if let encoded = try? encoder.encode(settings) {
            UserDefaults.standard.set(encoded, forKey: "appSettings")
        }
        UserDefaults.standard.set(currentStreak, forKey: "currentStreak")
        UserDefaults.standard.set(longestStreak, forKey: "longestStreak")
        UserDefaults.standard.set(totalPrayerMinutes, forKey: "totalPrayerMinutes")
        if let lastDate = lastPrayerDate {
            UserDefaults.standard.set(lastDate, forKey: "lastPrayerDate")
        }
    }

    private func loadPersistedData() {
        let decoder = JSONDecoder()
        if let data = UserDefaults.standard.data(forKey: "customPrayers"),
           let decoded = try? decoder.decode([Prayer].self, from: data) {
            customPrayers = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "favoritePrayers"),
           let decoded = try? decoder.decode([UUID].self, from: data) {
            favoritePrayers = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "journalEntries"),
           let decoded = try? decoder.decode([JournalEntry].self, from: data) {
            journalEntries = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "prayerRequests"),
           let decoded = try? decoder.decode([PrayerRequest].self, from: data) {
            prayerRequests = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "savedVerses"),
           let decoded = try? decoder.decode([BibleVerse].self, from: data) {
            savedVerses = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "reminders"),
           let decoded = try? decoder.decode([PrayerReminder].self, from: data) {
            reminders = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "prayerSessions"),
           let decoded = try? decoder.decode([PrayerSession].self, from: data) {
            prayerSessions = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "userProfile"),
           let decoded = try? decoder.decode(UserProfile.self, from: data) {
            userProfile = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "appSettings"),
           let decoded = try? decoder.decode(AppSettings.self, from: data) {
            settings = decoded
        }
        currentStreak = UserDefaults.standard.integer(forKey: "currentStreak")
        longestStreak = UserDefaults.standard.integer(forKey: "longestStreak")
        totalPrayerMinutes = UserDefaults.standard.integer(forKey: "totalPrayerMinutes")
        lastPrayerDate = UserDefaults.standard.object(forKey: "lastPrayerDate") as? Date
    }

    func updateSettings(_ newSettings: AppSettings) {
        settings = newSettings
        savePersistedData()
    }
}
