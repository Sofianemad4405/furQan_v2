# FurQan — Technical Details for LinkedIn Post

## 🏗 Architecture & Infrastructure

### Clean Architecture + Feature-Based Modular Structure
- **26+ independent feature modules** (auth, reading, listening, prayer_times, azkar&duaas, khatmah, stats, search, tafsir, discover, mosque_finder, qibla, zakat, ramadan, home_widget, etc.)
- Each feature follows **data → domain → presentation** layering with dedicated cubits, repositories, data sources, and models
- **GetIt** dependency injection container with 557-line service locator — supports user-scoped dependency swapping (e.g., on logout/login, unregisters and re-registers all user-specific repos and cubits)
- **Bloc/Cubit state management** across the entire app

### Local-First Database Layer (Drift ORM + SQLite)
- **Drift ORM** with code generation for type-safe queries
- **6 database tables**: `UserProgressTable`, `UserDailyProgressTable`, `UserDailyChallengesTable`, `AchievementsTable`, `UnlockedAchievementsTable`, `AchievementStateTable`
- **5 schema migrations** with backward-compatible column additions, data migration SQL, and table creation
- Separate **sqflite** database for Azkar user data (favorites + reminders)
- **Quran text stored in a dedicated SQLite DB** (`QuranDbDataSource`) for offline reading

---

## 📖 Quran Reading & Rendering

### Multiple Reading Modes
- **Scroll mode** — continuous scrolling with ayah-level visibility tracking
- **Mushaf page mode** — page-by-page Quran view (like a physical Mushaf) using `PageView`
- **QCF (Quran Complex Fonts)** — Uthmani font rendering with dynamic font loading (`QcfFontLoader`)
- **Uthmani mode** — separate rendering pipeline with dedicated `UthmaniLocalDataSource` + `UthmaniRepository` + `UthmaniCubit`
- **Tajweed mode** — color-coded tajweed rendering with its own data source, repository, and cubit

### Reading Session Tracking (Intelligent Time Tracking)
- **Idle detection**: Automatically pauses tracking after 30s of inactivity
- **Minimum dwell time**: A page must be viewed for ≥2 seconds before it counts (prevents accidental flips)
- **Debounced persistence**: Progress saved to DB every 10 seconds (not on every scroll event), with a 5-second minimum delta
- **App lifecycle awareness**: Pauses tracking on background, resumes on foreground, force-persists when app is killed
- Tracks **unique ayahs read** (Set-based — no duplicates) and **accumulated reading time** per session

### Resume Journey — Cross-Mode Position Persistence
- Saves exact position for **5 different active modes**: Reading, Listening, Mushaf, QCF, Khatmah
- Listening progress persists with **millisecond precision** (with backward-compatible seconds fallback)
- Stores surah, ayah, page index, scroll offset, reciter ID, moshaf ID per mode
- Automatically restores the user's last session on app relaunch with a "Resume" card on the home screen

---

## 🔥 Streak System

### Stateless & Deterministic Streak Logic
- **Simply opening the app does NOT count** — only meaningful activity (reading, listening, azkar, etc.) increments the streak
- Day normalization to midnight for accurate cross-timezone comparisons
- Three streak states tracked: **active today**, **at risk** (needs activity today to keep streak), **broken** (missed a day → reset to 1)
- Tracks both **current streak** and **best streak ever** (persisted in the user progress table)

---

## 🏆 Achievement / Gamification Engine

### JSON-Driven Achievement System with Monthly Progression
- Achievements loaded from `assets/data/achievements.json` — bilingual (Arabic + English) titles, descriptions, icons
- **4 unlock rule types**: `count` (cumulative metrics), `streak` (consecutive days), `time_based` (time-specific actions), `composite` (AND/OR combinations of other rules)
- Metrics tracked: `totalSurahsRead`, `uniqueSurahsRead`, `totalAyahsRead`, `totalReadingMinutes`, `duasAndAzkar`, `challengesCompleted`, `currentStreak`
- **Monthly progression**: Achievements are grouped into months (1–12). Completing all in a month unlocks the next month
- **Reactive UI**: `watchCurrentMonthAchievements()` returns a live stream so the UI updates instantly on unlock
- Rewards users with **Hasanat** (good deeds) points for each unlocked achievement

---

## 🎧 Audio System — Quran Recitation, Tafsir, and Adhkar

### Command Queue Architecture (ANR-Free)
- All audio operations serialized through a **command queue** (`Queue<_AudioCommand>`) processed via `Future.microtask()` — UI thread is **never blocked**
- Supports three audio content types: **Quran**, **Tafsir lectures**, **Adhkar audio**
- **System media controls** via `audio_service` — full notification bar & lock screen integration (play/pause/skip/seek/stop)
- Custom **notification artwork generator** — dynamically renders surah number and name onto artwork images for each notification

### Surah Download Service (Offline Listening)
- **Resumable downloads** with HTTP Range headers — if connection drops mid-download, retries up to 5 times from the last byte
- **Bulk download** for entire reciter libraries with per-surah progress tracking
- System notification showing real-time download progress (with cancel button)
- Download metadata persisted in SharedPreferences; file integrity verified on each load
- Automatic **HTTP→HTTPS upgrade** for all audio URLs

### Background Listening Tracking
- Timer-based listening time accumulation (10-second intervals)
- Auto-save listening position on play→pause/stop transitions (captures notification swipe-dismiss, app kill, etc.)

---

## 🕌 Prayer Times (Hybrid Online+Offline)

### Offline Prayer Time Calculation
- Uses the **Adhan** library for fully offline calculation
- **15+ calculation methods** auto-selected based on country code (Egyptian, Umm Al-Qura, ISNA, Karachi, Dubai, Turkey, Morocco, etc.)
- **Madhab selection** (Shafi/Hanafi) for Asr calculation
- Country-to-method auto-mapping for 30+ countries with manual override support

### Notification System (1900+ lines)
- **6 notification channels**: Pre-prayer, Prayer (with Adhan sound), Challenge, Khatmah, Azkar, Download
- **Three-tier prayer notifications**: 5 min before (silent), at prayer time (with Adhan), 10 min after (Adhkar reminder)
- Timezone detection via `flutter_timezone` with 30+ fallback timezone mappings
- Bilingual notification content (Arabic/English) with contextual messages per prayer

### Native Android Home Screen Widget
- **Native Kotlin XML widget** (`PrayerTimesWidgetProvider.kt`) — renders prayer times without Flutter
- Also has an **Azkar home widget** (`AzkarWidgetService`)
- Data shared between Flutter and native via SharedPreferences bridge

---

## 📿 Azkar & Duas Module

### Full-Featured Islamic Remembrance System
- **33 files** covering categories, individual dhikr items, counters, favorites, reminders, sharing
- **Three-layer data source**: Local (bundled JSON), Remote (API), Cache (SharedPreferences) — offline-first with remote sync
- Dedicated **Zikr Counter screen** with haptic feedback
- **Favorites system** with dedicated SQLite database
- **Scheduled Azkar reminders** — per-zikr custom notification times
- **Shareable Zikr card** — generates beautiful cards for social sharing
- **Custom Duas** — users can add their own personal duas
- Audio playback for adhkar content with system notification controls

---

## 📚 Khatmah (Quran Completion Plan)

### Intelligent Reading Plan System
- **Two planning modes**: page-based (X pages/day) or Juz-based (X juz/day)
- Auto-calculates daily targets from total days or pages-per-day input
- Tracks: `currentPage`, `currentDay`, `completedJuzs`, `activeJuzs`, progress percentage, days remaining
- **Dynamic plan editing** — user can change pace mid-plan; system recalculates remaining days
- **Dedicated Khatmah page viewer** with page-by-page navigation
- **Scheduled reminders** with bilingual push notifications (includes today's page range)
- **Completion celebration screen** on finishing the full Quran

---

## 🔎 Quran Search

### Normalized Arabic Text Search (Fully Offline)
- Uses a **hardcoded normalized Arabic text** (`quran_mormalized.dart`) — stripped of tashkeel/diacritics for human-readable searching
- Search results display the **exact Uthmani verse text** (with diacritics) while matching against normalized input
- Rendered in **UthmanicHafs1 font** for authentic Quran typography
- Completely **Shorebird-patch compatible** — no asset changes needed for updates

---

## 📊 Stats & Progress Dashboard

### Comprehensive Analytics
- **Daily/Weekly/Monthly aggregation** with separate stat models
- **Chart visualization** with custom bar chart widgets
- Tracks: surahs read (total + unique), ayahs read, reading time, listening time, azkar & duas, hadith read, challenges completed, streaks
- **Stats cards** with animated progress indicators
- **Achievements grid** showing month-by-month progress

---

## 🧭 Additional Islamic Tools

### Qibla Compass
- Uses device sensors + API-based Qibla direction calculation

### Nearest Mosque Finder
- **Google Places API** integration with location services
- Distance calculation and map navigation

### Zakat Calculator
- Built-in zakat calculation screen

### Ramadan Content
- Dedicated Ramadan section with curated daily content
- Section reader screen for Ramadan-specific articles/admonitions

### Tafsir (Quran Commentary)
- Browse by surah → listen to tafsir audio lessons
- Local data source for offline tafsir access
- Multiple tafsir providers

### Hadith Module
- Download service for hadith collections
- Read/unread tracking per hadith (persisted in UserProgress)

### Discover / Islamic Topics
- Browse curated Islamic topics
- Topic detail screens with rich content

---

## 📱 Daily Challenges + Home Screen

### Daily Challenge System
- **Challenge cache** with SharedPreferences for quick load
- Daily challenge cards with progress tracking
- Challenge completion feeds into the achievement engine
- Three reminder notifications per day (9am, 6pm, 9pm)

### Home Screen Design
- Greeting with user avatar
- **Next prayer countdown** card
- **Resume Journey** card (shows last reading/listening position)
- **Streak card** with weekly activity row
- **Stats cards row** (ayahs, time, surahs)
- **Today's challenges preview**
- **Quick access grid** for all features

---

## 🔧 Other Notable Engineering

- **Shorebird** integration for OTA code push updates
- **App size optimization** from 252MB (worked on reducing bundle size)
- **Deep link service** for notification → screen navigation
- **Global Audio Manager** for coordinating multiple audio sources (Quran recitation, Tafsir, Adhkar)
- **Bilingual (Arabic + English)** throughout — locale cubit with full RTL support
- **Theme system** with dark/light modes via ThemeCubit
- **Liked Ayahs** — bookmark favorite verses (persisted per user in the DB)
- **Transliteration support** for non-Arabic speakers
- **Mushaf page themes** — customizable page backgrounds
