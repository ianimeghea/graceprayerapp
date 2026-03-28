# Grace — Daily Prayer & Faith App

A beautifully designed iOS prayer app built in SwiftUI with warm, premium aesthetics, liquid glass UI, and rich spiritual features.

---

## Features

### Onboarding (Emotionally-First)
- 7-page onboarding flow designed to create emotional connection before any paywall
- Animated cross/light on welcome screen
- "Just 5 minutes a day brings you closer to God" with animated timer ring
- Feature showcase with interactive highlight cards
- Personalization screen: "What brings you here?" with intention selection
- Name personalization with warm welcome message
- Notification permission with preview mockups
- Soft paywall at the **end**, after full emotional investment

### Home Dashboard
- Dynamic greeting (Good morning/afternoon/evening/night)
- Verse of the Day with beautiful card and expand gesture
- Prayer streak + stats row (streak, total minutes, sessions)
- Quick Pray card with suggested contextual prayer
- Prayer category scrollable grid
- Recent journal entries carousel
- Active prayer requests summary

### Prayer Library
- 20+ beautifully written prayers across 16 categories
- Categories: Morning, Evening, Gratitude, Healing, Family, Guidance, Strength, Peace, Protection, Forgiveness, Anxiety, Relationships, Provision, Nation, Children, Custom
- Full-featured prayer player with:
  - Progress bar and timer
  - Play/pause controls
  - Adjustable font size
  - Completion logging with streak tracking
- Favorite prayers
- Custom prayer creation
- Search and filter by category

### Prayer Journal
- Rich journal entries with mood tracking (7 moods with emoji)
- Writing prompts for inspiration
- Gratitude lists within entries
- Link Bible verses to entries
- Edit and delete entries
- Mood overview / analytics card
- Prayer requests (active + answered)
- Celebrate answered prayers

### Scripture Browser
- 31 hand-curated Bible verses
- Daily verse highlight on home screen
- Filter by 12 themes (Love, Faith, Hope, Peace, Strength, Guidance, etc.)
- Save verses with bookmark
- Full verse detail view with reflection notes
- Related verses section
- Share any verse via iOS share sheet

### Prayer Reminders
- Custom notification reminders with name and message
- Per-day-of-week selection (with quick-select buttons)
- Category assignment
- Sound selection (Gentle Chime, Church Bells, Morning Birds, Silent, Default)
- Enable/disable per reminder
- Default morning (8:00 AM) and evening (9:00 PM) reminders pre-seeded

### Profile & Customization
- Personal name displayed throughout the app
- My Journey stats grid (streak, minutes, prayers, journal entries, saved verses, answered prayers)
- **App Theme**: 5 accent themes (Amber, Rose, Sage, Sky Blue, Lavender)
- **Prayer Text Size**: Small, Medium, Large
- **Background Sound**: None, Soft Rain, Ambient Hum, Nature, Worship Tones
- Toggle: Daily Bible verse, Prayer streak, Journal prompts
- Prayer intentions management
- Premium upsell banner
- Privacy Policy, Terms, About links

### Paywall
- Available as sheet from anywhere in the app
- 3 plan options: Weekly ($3.99), Annual ($39.99 — best value), Lifetime ($79.99)
- Feature checklist with icons
- 7-day free trial CTA
- Restore purchase option

---

## Design System

### Color Palette
- **Amber** (primary): `#C8813A`
- **Gold**: `#E8B86D`
- **Cream**: `#FDF6EC`
- **Deep Brown**: `#3D2B1F`
- **Night**: `#1A0F08`
- Plus: Rose, Sage, Sky Blue, Lavender accent themes

### Typography
- **Serif fonts** for prayer text and verses (traditional, sacred feel)
- **Rounded system fonts** for all UI elements (modern, warm feel)
- Font sizes: display, title, heading, body, label, caption

### Glass Effects
- `LiquidGlassModifier`: `ultraThinMaterial` + gradient overlay + fine border stroke
- `WarmCardModifier`: Solid warm white/midnight cards with amber shadow
- Custom `PulsingGlowModifier` for breathing glow animations

---

## Setup Instructions

### Requirements
- **Xcode 15.0+**
- **iOS 17.0+** deployment target
- macOS Ventura or later

### Steps

1. **Open Xcode** and create a new project:
   - File → New → Project
   - Choose **iOS → App**
   - Product Name: `Grace`
   - Interface: `SwiftUI`
   - Language: `Swift`
   - Minimum Deployments: iOS 17.0

2. **Delete** the generated `ContentView.swift` file from the project (we provide our own).

3. **Add all source files** to your Xcode project:
   - Drag the entire `Grace/` folder from Finder into your Xcode project navigator
   - When prompted: Check "Copy items if needed", select "Create groups"
   - Make sure all `.swift` files show the target membership checkbox ticked

4. **Replace `GraceApp.swift`** if Xcode generated one, or add ours.

5. **Info.plist** — Add the following key for notifications:
   ```xml
   <key>NSUserNotificationsUsageDescription</key>
   <string>Grace uses notifications to remind you of your daily prayer time.</string>
   ```

6. **Build and Run** on a simulator or device (iPhone recommended, iOS 17+).

### Notes
- No third-party dependencies — pure SwiftUI
- All data persists via `UserDefaults` (`@AppStorage` + `JSONEncoder`)
- To reset the app state (e.g., re-trigger onboarding), use the "Restart Onboarding" button in Profile, or delete the app from simulator
- Prayer content is hardcoded in `PrayerData.swift` and `BibleData.swift` — easily expandable
- For production: replace the in-app purchase logic in `PaywallView.swift` and `OnboardingPage7` with StoreKit 2

---

## File Structure

```
Grace/
├── GraceApp.swift                  — App entry point (@main)
├── ContentView.swift               — Root navigation router
├── AppState.swift                  — Global ObservableObject state
├── Theme.swift                     — Colors, fonts, gradients, button styles, modifiers
│
├── Models/
│   └── Models.swift                — All data models (Prayer, JournalEntry, BibleVerse, etc.)
│
├── Data/
│   ├── BibleData.swift             — 31 curated Bible verses
│   └── PrayerData.swift            — 20+ prayers across all categories
│
└── Views/
    ├── Onboarding/
    │   └── OnboardingView.swift    — 7-page emotional onboarding flow
    ├── Paywall/
    │   └── PaywallView.swift       — Premium subscription sheet
    ├── Main/
    │   └── MainTabView.swift       — 5-tab navigation bar
    ├── Home/
    │   └── HomeView.swift          — Dashboard with verse, stats, quick pray
    ├── Prayers/
    │   └── PrayView.swift          — Library, player, custom prayers
    ├── Journal/
    │   └── JournalView.swift       — Reflections, moods, gratitude, prayer requests
    ├── Scripture/
    │   └── ScriptureView.swift     — Verse browser, save, share, reflect
    ├── Reminders/
    │   └── RemindersView.swift     — Notification reminders management
    └── Settings/
        └── ProfileView.swift       — Profile, stats, themes, all settings
```

---

## Expanding the App

### Add More Prayers
Open `Grace/Data/PrayerData.swift` and add entries to the `allPrayers` array using the `Prayer` model.

### Add More Bible Verses
Open `Grace/Data/BibleData.swift` and add entries to the `dailyVerses` array.

### Add a New Accent Theme
In `Theme.swift`, add a new case to `AccentTheme` enum and provide `primary`, `secondary`, and `gradient` values.

### Connect Real StoreKit Purchases
Replace the `appState.isPremium = true` calls in `PaywallView.swift` and `OnboardingPage7` with StoreKit 2 purchase flows.

---

*"Be joyful in hope, patient in affliction, faithful in prayer." — Romans 12:12*
