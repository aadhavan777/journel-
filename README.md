# Chronicle 📖 — Privacy-First Offline Journal App

![Flutter](https://img.shields.io/badge/Flutter-3.38-blue.svg?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.10-0175C2.svg?logo=dart)
![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-green.svg)
![State Management](https://img.shields.io/badge/State-Riverpod-blueviolet.svg)
![License](https://img.shields.io/badge/License-MIT-yellow.svg)

**Chronicle** is a premium, offline-first, privacy-focused Flutter application designed around a unique concept: **One unified journal database, three distinct UI experiences.** Switch between distraction-free writing, visual memory timelines, and rich analytics dashboards instantly without losing state.

---

## ✨ Features

### 1. Three Distinct UI Modes
- **Focus Mode (Mode 1)**: Apple Notes & Notion inspired distraction-free Markdown editor with real-time word/character counters, reading time estimator, mood picker, template selection (Gratitude, Dream, Travel, Daily Reflection), image attachments, and live Markdown preview.
- **Timeline Mode (Mode 2)**: Animated vertical timeline with month/year header dividers, mood badges, image previews, tag chips, swipe gestures, and instant filtering by Favorites ❤️ and Pinned entries 📌.
- **Insights Mode (Mode 3)**: Interactive analytics dashboard powered by `fl_chart` featuring current/longest writing streak tracking, mood pie chart, 4-week GitHub-style activity heatmap, weekly word goal tracker, and tag frequency cloud.

### 2. Privacy & Vault Security
- **100% Offline-First**: No internet required, no backend cloud servers, no tracking.
- **Passcode PIN Lock**: Encrypted 4-digit PIN setup backed by `flutter_secure_storage` and SHA-256 salted cryptographic hashing.
- **Auto-Lock on Lifecycle**: Locks the application automatically when minimized or placed in the background.
- **Security Recovery**: Encrypted security question & answer recovery mechanism.

### 3. Data & Customization
- **Export Options**: Formatted PDF document export, plain text (.txt) export, and full database JSON backup.
- **Backup & Restore**: Easily backup and restore your journal data from JSON files.
- **Recycle Bin**: Soft-delete safety net with individual restore or permanent deletion capabilities.
- **Reminders**: Scheduled local daily notifications via `flutter_local_notifications`.
- **Dynamic Themes**: Light/Dark/System theme support with 5 custom accent color palettes (*Amethyst, Emerald, Obsidian, Sunset, Sapphire*) and Google Fonts typography.

---

## 🏗️ Architecture & Project Structure

Built using **Clean Architecture** principles separating UI, Business Logic, and Data Access layers:

```text
lib/
├── main.dart                   # Application entry point & ProviderScope
├── core/
│   ├── config/                 # Constants & App Configuration
│   ├── security/               # SecurityService & AppLockNotifier
│   ├── services/               # StorageService, ExportService, NotificationService, QuoteService
│   ├── theme/                  # AppColors, AppTypography, AppTheme & ThemeNotifier
│   ├── models/                 # JournalEntry, JournalCategory, MoodType, UserStats
│   └── utils/                  # WordCounter, DateFormatter, MarkdownHelper
├── repositories/               # JournalRepository (Hive Data Access Layer)
├── providers/                  # Riverpod Providers (List, UI Mode, Stats, Search Filters)
├── routes/                     # GoRouter Navigation
├── features/
│   ├── authentication/         # PinLockScreen, SetupSecurityScreen, PasswordRecoveryScreen
│   ├── home/                   # HomeDashboardScreen & ModeSwitcherBar
│   ├── focus_mode/             # FocusEditorScreen, MarkdownToolbar, MoodPicker
│   ├── timeline_mode/          # TimelineScreen, TimelineCard, MonthHeader
│   ├── insights_mode/          # InsightsDashboardScreen, StreakCard, MoodChart, Heatmap
│   ├── calendar/               # CalendarViewScreen
│   ├── search/                 # SearchFilterScreen
│   ├── recycle_bin/            # RecycleBinScreen
│   └── settings/               # SettingsScreen
└── widgets/                    # GlassCard, PrimaryGradientButton, MoodBadge, EmptyState
```

---

## 🚀 Getting Started

### Prerequisites
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (v3.22.0 or higher)
- Dart SDK (v3.4.0 or higher)

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/your-username/chronicle_app.git
   cd chronicle_app
   ```

2. Get dependencies:
   ```bash
   flutter pub get
   ```

3. Run static code analysis:
   ```bash
   flutter analyze
   ```

4. Launch the app:
   ```bash
   flutter run
   ```

---

## 🛠️ Tech Stack & Dependencies

- **State Management**: `flutter_riverpod`
- **Routing**: `go_router`
- **Database**: `hive` & `hive_flutter`
- **Security Storage**: `flutter_secure_storage` & `crypto` (SHA-256)
- **Charts**: `fl_chart`
- **Export & PDF**: `pdf` & `printing`
- **Notifications**: `flutter_local_notifications`
- **Picker**: `image_picker` & `file_picker`
- **Typography**: `google_fonts`

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
