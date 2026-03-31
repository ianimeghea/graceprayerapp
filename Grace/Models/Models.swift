import Foundation
import SwiftUI
import UserNotifications

// MARK: - Prayer Model

struct Prayer: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var body: String
    var category: PrayerCategory
    var isFavorite: Bool = false
    var isCustom: Bool = false
    var duration: Int = 3       // estimated minutes
    var tags: [String] = []
    var createdAt: Date = Date()
}

enum PrayerCategory: String, CaseIterable, Codable {
    case morning      = "Morning"
    case evening      = "Evening"
    case gratitude    = "Gratitude"
    case healing      = "Healing"
    case family       = "Family"
    case guidance     = "Guidance"
    case strength     = "Strength"
    case peace        = "Peace"
    case protection   = "Protection"
    case forgiveness  = "Forgiveness"
    case anxiety      = "Anxiety & Fear"
    case relationship = "Relationships"
    case finances     = "Provision"
    case nation       = "Nation & Leaders"
    case children     = "Children"
    case custom       = "My Prayers"
    
    var displayName: String { rawValue }

    var icon: String {
        switch self {
        case .morning:      return "sun.horizon.fill"
        case .evening:      return "moon.stars.fill"
        case .gratitude:    return "heart.fill"
        case .healing:      return "cross.circle.fill"
        case .family:       return "house.fill"
        case .guidance:     return "map.fill"
        case .strength:     return "bolt.fill"
        case .peace:        return "leaf.fill"
        case .protection:   return "shield.fill"
        case .forgiveness:  return "arrow.counterclockwise.circle.fill"
        case .anxiety:      return "wind"
        case .relationship: return "person.2.fill"
        case .finances:     return "hand.raised.fill"
        case .nation:       return "flag.fill"
        case .children:     return "star.fill"
        case .custom:       return "pencil.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .morning:      return Color(hex: "#F5A623")
        case .evening:      return Color(hex: "#5C6BC0")
        case .gratitude:    return Color(hex: "#E57373")
        case .healing:      return Color(hex: "#66BB6A")
        case .family:       return Color(hex: "#FF8A65")
        case .guidance:     return Color(hex: "#29B6F6")
        case .strength:     return Color(hex: "#AB47BC")
        case .peace:        return Color(hex: "#4CAF50")
        case .protection:   return Color(hex: "#5C6BC0")
        case .forgiveness:  return Color(hex: "#26C6DA")
        case .anxiety:      return Color(hex: "#78909C")
        case .relationship: return Color(hex: "#EC407A")
        case .finances:     return Color(hex: "#8D6E63")
        case .nation:       return Color(hex: "#EF5350")
        case .children:     return Color(hex: "#FFB300")
        case .custom:       return Color.graceAmber
        }
    }
}

// MARK: - Journal Entry Model

struct JournalEntry: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date = Date()
    var title: String = ""
    var content: String
    var mood: PrayerMood = .peaceful
    var prayerRequests: [PrayerRequest] = []
    var gratitudeItems: [String] = []
    var linkedVerseRef: String = ""
    var linkedVerseText: String = ""
}

enum PrayerMood: String, CaseIterable, Codable {
    case joyful    = "Joyful"
    case peaceful  = "Peaceful"
    case hopeful   = "Hopeful"
    case struggling = "Struggling"
    case grateful  = "Grateful"
    case anxious   = "Anxious"
    case thankful  = "Thankful"

    var emoji: String {
        switch self {
        case .joyful:     return "😊"
        case .peaceful:   return "🕊️"
        case .hopeful:    return "✨"
        case .struggling: return "🙏"
        case .grateful:   return "💛"
        case .anxious:    return "😔"
        case .thankful:   return "🌟"
        }
    }

    var color: Color {
        switch self {
        case .joyful:     return Color(hex: "#FFB300")
        case .peaceful:   return Color(hex: "#66BB6A")
        case .hopeful:    return Color(hex: "#F5A623")
        case .struggling: return Color(hex: "#78909C")
        case .grateful:   return Color(hex: "#E8B86D")
        case .anxious:    return Color(hex: "#EF9A9A")
        case .thankful:   return Color(hex: "#AB47BC")
        }
    }
}

// MARK: - Prayer Request

struct PrayerRequest: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var details: String = ""
    var isAnswered: Bool = false
    var createdAt: Date = Date()
    var answeredAt: Date?
}

// MARK: - Bible Verse Model

struct BibleVerse: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var reference: String
    var text: String
    var book: String
    var chapter: Int
    var verse: Int
    var theme: VerseTheme
    var isFavorite: Bool = false
    var note: String = ""
}

enum VerseTheme: String, CaseIterable, Codable {
    case love       = "Love"
    case faith      = "Faith"
    case hope       = "Hope"
    case peace      = "Peace"
    case strength   = "Strength"
    case guidance   = "Guidance"
    case healing    = "Healing"
    case gratitude  = "Gratitude"
    case salvation  = "Salvation"
    case prayer     = "Prayer"
    case protection = "Protection"
    case wisdom     = "Wisdom"

    var icon: String {
        switch self {
        case .love:       return "heart.fill"
        case .faith:      return "cross.fill"
        case .hope:       return "star.fill"
        case .peace:      return "leaf.fill"
        case .strength:   return "bolt.fill"
        case .guidance:   return "map.fill"
        case .healing:    return "cross.circle.fill"
        case .gratitude:  return "hand.raised.fill"
        case .salvation:  return "sun.max.fill"
        case .prayer:     return "hands.sparkles.fill"
        case .protection: return "shield.fill"
        case .wisdom:     return "lightbulb.fill"
        }
    }

    var color: Color {
        switch self {
        case .love:       return Color(hex: "#E57373")
        case .faith:      return Color(hex: "#C8813A")
        case .hope:       return Color(hex: "#FFB300")
        case .peace:      return Color(hex: "#66BB6A")
        case .strength:   return Color(hex: "#AB47BC")
        case .guidance:   return Color(hex: "#29B6F6")
        case .healing:    return Color(hex: "#4CAF50")
        case .gratitude:  return Color(hex: "#E8B86D")
        case .salvation:  return Color(hex: "#F5A623")
        case .prayer:     return Color(hex: "#C8813A")
        case .protection: return Color(hex: "#5C6BC0")
        case .wisdom:     return Color(hex: "#FFA726")
        }
    }
}

// MARK: - Prayer Reminder Model

struct PrayerReminder: Identifiable, Codable {
    var id: UUID = UUID()
    var title: String
    var message: String
    var time: Date
    var days: Set<Weekday>
    var isEnabled: Bool = true
    var sound: ReminderSound = .gentle
    var category: PrayerCategory = .morning
}

enum Weekday: Int, CaseIterable, Codable, Hashable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    var shortName: String {
        ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][rawValue - 1]
    }
    var fullName: String {
        ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][rawValue - 1]
    }
}

enum ReminderSound: String, CaseIterable, Codable {
    case gentle   = "Gentle Chime"
    case bells    = "Church Bells"
    case nature   = "Morning Birds"
    case silent   = "Silent"
    case default_ = "Default"
}

// MARK: - User Profile

struct UserProfile: Codable {
    var name: String = ""
    var prayerIntentions: Set<PrayerIntention> = []
    var faithBackground: String = ""
    var preferredPrayerTime: String = "Morning"
    var streakGoalMinutes: Int = 5
}

enum PrayerIntention: String, CaseIterable, Codable, Hashable {
    case closerToGod    = "Grow closer to God"
    case healing        = "Seek healing"
    case guidance       = "Find guidance"
    case gratitude      = "Express gratitude"
    case family         = "Pray for family"
    case peace          = "Find inner peace"
    case strength       = "Build strength"
    case anxiety        = "Overcome anxiety"
    
    var displayName: String { rawValue }

    var icon: String {
        switch self {
        case .closerToGod: return "cross.fill"
        case .healing:     return "cross.circle.fill"
        case .guidance:    return "map.fill"
        case .gratitude:   return "heart.fill"
        case .family:      return "house.fill"
        case .peace:       return "leaf.fill"
        case .strength:    return "bolt.fill"
        case .anxiety:     return "wind"
        }
    }
}

// MARK: - Prayer Session

struct PrayerSession: Identifiable, Codable {
    var id: UUID = UUID()
    var date: Date = Date()
    var durationSeconds: Int
    var prayerId: UUID?
    var prayerTitle: String
    var notes: String = ""
}

// MARK: - App Settings

struct AppSettings: Codable, Equatable {
    var accentTheme: AccentTheme = .amber
    var fontSize: FontSize = .medium
    var backgroundSound: BackgroundSound = .none_
    var hapticFeedback: Bool = true
    var autoNightMode: Bool = true
}

enum FontSize: String, CaseIterable, Codable, Equatable {
    case small  = "S"
    case medium = "M"
    case large  = "L"

    var scale: CGFloat {
        switch self { case .small: return 0.9; case .medium: return 1.0; case .large: return 1.15 }
    }

    var pointSize: CGFloat {
        switch self { case .small: return 15; case .medium: return 18; case .large: return 22 }
    }
}

enum BackgroundSound: String, CaseIterable, Codable, Equatable {
    case none_    = "None"
    case rain     = "Soft Rain"
    case ambient  = "Ambient Hum"
    case nature   = "Nature"
    case worship  = "Worship Tones"
}

// MARK: - Localization Extensions

extension PrayerCategory {
    func localizedName(_ lm: LanguageManager) -> String {
        switch self {
        case .morning:      return lm.t("cat.morning")
        case .evening:      return lm.t("cat.evening")
        case .gratitude:    return lm.t("cat.gratitude")
        case .healing:      return lm.t("cat.healing")
        case .family:       return lm.t("cat.family")
        case .guidance:     return lm.t("cat.guidance")
        case .strength:     return lm.t("cat.strength")
        case .peace:        return lm.t("cat.peace")
        case .protection:   return lm.t("cat.protection")
        case .forgiveness:  return lm.t("cat.forgiveness")
        case .anxiety:      return lm.t("cat.anxiety")
        case .relationship: return lm.t("cat.relationship")
        case .finances:     return lm.t("cat.finances")
        case .nation:       return lm.t("cat.nation")
        case .children:     return lm.t("cat.children")
        case .custom:       return lm.t("cat.custom")
        }
    }
}

extension VerseTheme {
    func localizedName(_ lm: LanguageManager) -> String {
        switch self {
        case .love:       return lm.t("theme.love")
        case .faith:      return lm.t("theme.faith")
        case .hope:       return lm.t("theme.hope")
        case .peace:      return lm.t("theme.peace")
        case .strength:   return lm.t("theme.strength")
        case .guidance:   return lm.t("theme.guidance")
        case .healing:    return lm.t("theme.healing")
        case .gratitude:  return lm.t("theme.gratitude")
        case .salvation:  return lm.t("theme.salvation")
        case .prayer:     return lm.t("theme.prayer")
        case .protection: return lm.t("theme.protection")
        case .wisdom:     return lm.t("theme.wisdom")
        }
    }
}

extension PrayerMood {
    func localizedName(_ lm: LanguageManager) -> String {
        switch self {
        case .joyful:     return lm.t("mood.joyful")
        case .peaceful:   return lm.t("mood.peaceful")
        case .hopeful:    return lm.t("mood.hopeful")
        case .struggling: return lm.t("mood.struggling")
        case .grateful:   return lm.t("mood.grateful")
        case .anxious:    return lm.t("mood.anxious")
        case .thankful:   return lm.t("mood.thankful")
        }
    }
}

extension PrayerIntention {
    func localizedName(_ lm: LanguageManager) -> String {
        switch self {
        case .closerToGod: return lm.t("intention.closerToGod")
        case .healing:     return lm.t("intention.healing")
        case .guidance:    return lm.t("intention.guidance")
        case .gratitude:   return lm.t("intention.gratitude")
        case .family:      return lm.t("intention.family")
        case .peace:       return lm.t("intention.peace")
        case .strength:    return lm.t("intention.strength")
        case .anxiety:     return lm.t("intention.anxiety")
        }
    }
}

extension Weekday {
    func localizedShortName(_ lm: LanguageManager) -> String {
        switch self {
        case .sunday:    return lm.t("day.sun.short")
        case .monday:    return lm.t("day.mon.short")
        case .tuesday:   return lm.t("day.tue.short")
        case .wednesday: return lm.t("day.wed.short")
        case .thursday:  return lm.t("day.thu.short")
        case .friday:    return lm.t("day.fri.short")
        case .saturday:  return lm.t("day.sat.short")
        }
    }

    func localizedFullName(_ lm: LanguageManager) -> String {
        switch self {
        case .sunday:    return lm.t("day.sun")
        case .monday:    return lm.t("day.mon")
        case .tuesday:   return lm.t("day.tue")
        case .wednesday: return lm.t("day.wed")
        case .thursday:  return lm.t("day.thu")
        case .friday:    return lm.t("day.fri")
        case .saturday:  return lm.t("day.sat")
        }
    }
}

extension ReminderSound {
    func localizedName(_ lm: LanguageManager) -> String {
        switch self {
        case .gentle:   return lm.t("sound.gentle")
        case .bells:    return lm.t("sound.bells")
        case .nature:   return lm.t("sound.nature")
        case .silent:   return lm.t("sound.silent")
        case .default_: return lm.t("sound.default")
        }
    }
}

extension BackgroundSound {
    func localizedName(_ lm: LanguageManager) -> String {
        switch self {
        case .none_:   return lm.t("bg.none")
        case .rain:    return lm.t("bg.rain")
        case .ambient: return lm.t("bg.ambient")
        case .nature:  return lm.t("bg.nature")
        case .worship: return lm.t("bg.worship")
        }
    }
}
