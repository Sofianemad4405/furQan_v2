# FurQan architecture

Start with [the app entry point](../lib/main.dart) and [dependency registration](../lib/core/di/get_it_service.dart). The feature directories separate UI, domain rules and persistence. The examples below illustrate individual concepts. For the current constraints, see [the canonical Quran source](adr/0001-single-quran-data-source.md), [library choices](adr/0002-stack-per-concern.md) and [ownership and dependency checks](adr/0003-feature-boundaries.md).

The [performance report](performance.md) describes the benchmark environment and which measurements still need a physical phone.

## Table of Contents

1. [Database & Storage](#1-database--storage)
2. [Network & HTTP](#2-network--http)
3. [Audio System](#3-audio-system)
4. [State Management (Cubit/Bloc)](#4-state-management-cubitbloc)
5. [User Tracking System](#5-user-tracking-system)
6. [Animations](#6-animations)
7. [Background Design & UI](#7-background-design--ui)
8. [Search Feature Flow](#8-search-feature-flow)

---

## 1. DATABASE & STORAGE

### Overview

Your app uses **multiple database strategies** depending on the feature:

- **Drift (SQLite ORM)** for user progress, challenges, and achievements
- **Raw SQLite** (via `sqflite`) for Hadith, Topics, Transliteration, and Tafsir
- **Bundled metadata** for surah names and verse counts in [the catalog](../lib/core/quran/surah_catalog.dart)
- **SharedPreferences** for simple key-value storage (settings, locale, theme)

---

### 1.1 Main User Database: Drift (SQLite)

**Location:** `lib/data/local/databases/app_data_base.dart`

**Database File:** `furqan.db` (stored in app's documents directory)

#### Schema (Tables):

1. **`user_progress_table`** - Cumulative all-time user stats
   - Fields: `userId`, `totalHassanat`, `ayahsRead` (JSON map), `surahsReadIds`, `surahsListenedIds`, `duasAndAzkar`, `ahadithRead`, `readingTime`, `listeningMinutes`, `currentStreak`, `bestStreak`, `lastActivityDate`, etc.
   - Tracks everything a user has ever done

2. **`user_daily_progress_table`** - Daily stats per day
   - Fields: `userId`, `day` (date), `ayahsRead`, `totalReadingTime`, `duasRecited`, `challengesCompleted`, etc.
   - One row per day per user

3. **`user_daily_challenges_table`** - Today's assigned challenges
   - Fields: `userId`, `challengeId`, `assignedAt`, `completedAt`, `progress`, `target`, `isCompleted`
   - Refreshed daily

4. **`achievements_table`** - Achievement definitions (loaded from JSON)
   - Pre-populated from `assets/data/achievements.json`

5. **`unlocked_achievements_table`** - User's unlocked achievements
   - Tracks which achievements the user has earned

6. **`achievement_state_table`** - Last achievement check timestamp

#### Initialization

```dart
// In main.dart
await init(); // Initializes GetIt service locator
await setupLocator();

// Inside get_it_service.dart
sl.registerLazySingleton<AppDatabase>(() => AppDatabase());
```

**File Path:** 
- Database created at: `<documents_dir>/furqan.db`
- Drift generates code automatically from table definitions

#### How Tables Are Created

Drift uses **annotations** to define tables as Dart classes:

```dart
// Example: UserProgressTable
class UserProgressTable extends Table {
  TextColumn get userId => text()();
  IntColumn get totalHassanat => integer().withDefault(const Constant(0))();
  TextColumn get ayahsRead => text().map(const MapConverter()).withDefault(const Constant('{}'))();
  // ... more columns
}
```

Run `build_runner` to generate the database code:

```bash
flutter pub run build_runner build
```

This creates `app_data_base.g.dart` with all SQL queries auto-generated.

---

### 1.2 Hadith Database: Raw SQLite

**Location:** `lib/features/hadith/data/database/hadith_database.dart`

**Database File:** `hadith.db`

#### Tables:

1. **`books`** - Hadith collections (Bukhari, Muslim, etc.)
2. **`chapters`** - Chapters within each book
3. **`hadiths`** - Individual hadith entries
4. **`hadiths_fts`** - Full-text search virtual table (FTS5)

#### Initialization Flow

```
App Start
   ↓
HadithInitService.initialize()
   ↓
Check if DB already populated (SharedPreferences flag)
   ↓
If not → Load from assets/data/*.json
   ↓
Parse JSON → Insert into SQLite (batch operations)
   ↓
Mark as initialized (set SharedPreferences flag)
```

**Key Code:**

```dart
// In hadith_database.dart
Future<void> initializeFromJson() async {
  final db = await database;
  
  for (String collection in _collections) {
    final jsonData = await rootBundle.loadString('assets/data/$collection.json');
    final data = jsonDecode(jsonData);
    
    // Batch insert for performance
    final batch = db.batch();
    for (var hadith in data['hadiths']) {
      batch.insert('hadiths', hadith, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }
}
```

---

### 1.3 Example: Hadith Feature Data Flow

**Step-by-step: User opens Hadith Books Screen**

```
1. UI (AhadithBooksScreen)
      ↓ calls
2. AhadithCubit.loadBooks()
      ↓ calls
3. HadithRepository.getBooks()
      ↓ calls
4. HadithDao.getAllBooks()
      ↓ queries
5. SQLite (hadith.db)
      ↓ returns raw data
6. HadithDao maps to BookModel
      ↓ returns
7. Repository returns List<BookModel>
      ↓ emits state
8. Cubit emits AhadithBooksLoaded(books)
      ↓
9. UI rebuilds with BlocBuilder
```

**Code References:**

- **DAO:** `lib/features/hadith/data/database/hadith_dao.dart`
- **Repository:** `lib/features/hadith/data/repositories/hadith_repository.dart`
- **Cubit:** `lib/features/hadith/presentation/cubit/ahadith_cubit.dart`

---

### 1.4 Data Persistence Strategy

| Data Type | Storage Method | Why? |
|-----------|---------------|------|
| User Progress | Drift (SQLite) | Complex queries, relationships, transactions |
| Hadith Data | Raw SQLite | Large dataset, FTS needed, one-time import |
| Surah metadata | Bundled catalog and JSON | Offline names, verse counts and picker details |
| Settings | SharedPreferences | Small, simple key-value pairs |
| Audio Files | File System | Binary data, too large for DB |

---

## 2. NETWORK & HTTP

### Overview

Your app uses **Retrofit + Dio** for API calls. Retrofit generates type-safe API clients from interface definitions.

### 2.1 Architecture

```
Cubit/Repository
      ↓
API Client (Retrofit)
      ↓
Dio (HTTP Library)
      ↓
Network (Internet)
      ↓
External API
```

---

### 2.2 API Clients

The Retrofit definitions are [ApiService](../lib/core/network/retrofit_client.dart), [TafsirClient](../lib/core/network/tafsir_client.dart) and [AdhkarClient](../lib/core/network/adhkar_client.dart). Downloadable assets have separate data sources. For example, the Tafsir library and its detail screen share a repository that combines the local file store with a remote downloader.

### 2.3 Offline prayer times and alerts

[PrayerTimesCubit](../lib/features/prayer_times/presentation/cubit/prayer_times_cubit.dart) loads a schedule through the offline calculator. [PrayerScheduleSource](../lib/core/services/prayer_schedule_source.dart) resolves saved coordinates and custom times, including Friday overrides. Home and Prayer Times use the same next-prayer selection. Searching for a city previews it. Pinning the city updates saved coordinates and refreshes alerts, the banner and the widget.

[PrayerAlertScheduler](../lib/core/services/prayer_alert_scheduler.dart) serializes refreshes and validates an entire plan before posting. Each alert has a deterministic ID. A successful refresh replaces matching IDs and cancels obsolete ones. If a native request fails, the error reaches the caller and the scheduler skips normal cleanup. Explicit opt-outs still cancel the disabled category. Native scheduling has no transaction, so after a partial failure some IDs may already hold new times. Retry with the desired settings to reconcile them.

The persistent notification and home-screen widget use separate delivery mechanisms. Test them independently when the app is closed.

## 3. AUDIO SYSTEM

### Overview

Your audio system uses:
- **just_audio** - Core audio playback engine
- **audio_service** - Background audio support (Android/iOS media controls)
- **AudioCubit** - Global singleton state manager

---

### 3.1 Background playback

[AudioCubit](../lib/core/services/audio_cubit.dart) owns global playback state, the load queue, and listening credit. [QuranAudioHandler](../lib/core/services/quran_audio_handler.dart) exposes the shared player to system media controls. Load operations release the queue once the source is ready. The play future can remain pending until playback stops.

The listening screen owns route subscriptions. Its toolbar manages download status and sharing. The progress widget selects whole seconds and duration, so position changes do not rebuild the complete player. Navigation prefers the current recording, then another available recording by the same reciter.

### 3.2 Verse playback

The printed Mushaf, text reader, Khatmah and lyrics view create [VersePlayback](../lib/features/reading/presentation/verse_playback.dart) on first use. The reader owns the local player and disposes it when the route closes. Each request has a revision so a late lookup cannot replace a newer selection. [VerseActions](../lib/features/reading/presentation/widgets/verse_actions.dart) presents the actions for that verse.

## 4. STATE MANAGEMENT (Cubit/Bloc)

### Overview

Your app uses **Flutter Bloc** library with the **Cubit** pattern (simplified Bloc).

**Key Concept:**
> Cubit = State Container + Business Logic

---

### 4.1 How Cubits Work

**Traditional setState approach:**

```dart
int counter = 0;

void increment() {
  setState(() {
    counter++;
  });
}
```

**Cubit approach:**

```dart
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0); // Initial state = 0
  
  void increment() => emit(state + 1); // Emit new state
}
```

**Why Cubit?**
- Separates UI from business logic
- Easy to test (no widgets needed)
- Reactive (UI auto-updates when state changes)

---

### 4.2 Your App's Cubits

| Cubit | Responsibility | Lifecycle |
|-------|---------------|-----------|
| **ThemeCubit** | Manage dark/light theme | Global (entire app lifetime) |
| **LocaleCubit** | Manage language (AR/EN) | Global |
| **AudioCubit** | Control audio player | Global (singleton) |
| **AuthCubit** | Handle login/logout | Global |
| **UserProgressCubit** | User stats & achievements | Per-session (recreated on login) |
| **HomeCubit** | Home screen data | Per-session |
| **StatsCubit** | Statistics screen | Per-session |
| **SearchCubit** | Search results | Per-screen (created when screen opens) |
| **ReadingCubit** | Mushaf reading state | Per-screen |
| **PrayerTimesCubit** | Prayer times | Global |
| **AzkarCubit** | Adhkar/Duas | Per-screen |
| **TafsirCubit** | Tafsir content | Per-screen |
| **AhadithCubit** | Hadith content | Per-screen |

---

### 4.3 Example: LocaleCubit Deep Dive

**Location:** `lib/core/themes/cubit/locale_cubit.dart`

**State:** `Locale` (from Flutter SDK)

```dart
class LocaleCubit extends Cubit<Locale> {
  final Prefs prefs;
  
  LocaleCubit(this.prefs) : super(const Locale('ar')); // Default: Arabic
  
  // Initialize from saved preference
  void init(BuildContext context) {
    final savedLocale = prefs.locale; // Get from SharedPreferences
    if (savedLocale != null) {
      final locale = Locale(savedLocale);
      emit(locale); // Emit the saved locale
      context.setLocale(locale); // Update easy_localization
    }
  }
  
  // Change language
  Future<void> changeLocale(BuildContext context, String languageCode) async {
    final newLocale = Locale(languageCode);
    
    await context.setLocale(newLocale); // Update translations
    emit(newLocale); // Trigger UI rebuilds
    
    await prefs.saveLocale(languageCode); // Persist to SharedPreferences
  }
  
  // Convenience getters
  bool get isArabic => state.languageCode == 'ar';
  bool get isEnglish => state.languageCode == 'en';
}
```

**How UI Uses It:**

```dart
// Option 1: BlocBuilder (rebuilds when state changes)
BlocBuilder<LocaleCubit, Locale>(
  builder: (context, locale) {
    return Text(locale.languageCode == 'ar' ? 'مرحبا' : 'Hello');
  },
);

// Option 2: context.read (one-time access, no rebuild)
final isArabic = context.read<LocaleCubit>().isArabic;

// Option 3: context.watch (rebuilds on state change)
final currentLocale = context.watch<LocaleCubit>().state;
```

---

### 4.4 Example: ThemeCubit Deep Dive

**Location:** `lib/core/themes/cubit/theme_cubit.dart`

**State:** `ThemeMode` (light, dark, system)

```dart
class ThemeCubit extends Cubit<ThemeMode> {
  final Prefs prefs;
  
  ThemeCubit(this.prefs) : super(ThemeMode.light);
  
  void init() {
    final themeMode = prefs.themeMode; // "dark" or "light"
    emit(themeMode == "dark" ? ThemeMode.dark : ThemeMode.light);
  }
  
  void toggleTheme() {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    emit(newMode);
    prefs.saveThemeMode(newMode == ThemeMode.dark ? "dark" : "light");
  }
}
```

**Usage in MaterialApp:**

```dart
BlocBuilder<ThemeCubit, ThemeMode>(
  builder: (context, themeMode) {
    return MaterialApp(
      themeMode: themeMode, // light, dark, or system
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: HomePage(),
    );
  },
);
```

When `toggleTheme()` is called, the entire app rebuilds with the new theme.

---

### 4.5 Dependency lifetimes

[AppRepositories](../lib/app/app_repositories.dart) makes shared services available to routes. Read them with Flutter Bloc's context helpers. Create route-specific Cubits with a local BlocProvider. The application owns the global audio player, so closing a listening route only releases subscriptions owned by that route.

[ResumeJourneyScope](../lib/core/widgets/resume_journey_scope.dart) lets a reader save progress without subscribing to its own updates. The Home card and Quran landing page subscribe to display new progress. A route that writes on disposal must acquire the service during initialization.

### 4.6 Bookmarks and achievements

[BookmarkRepository](../lib/features/reading/domain/repo/bookmark_repository.dart) returns plain decimal surah keys. Its SQLite implementation merges legacy padded and unpadded keys, then updates the map in a Drift transaction. Removing a selection is idempotent. Settings observes bookmark changes through user progress and ignores superseded loads. [VerseLibrary](../lib/features/settings/data/verse_library.dart) groups verse lookups by surah for both downloads and bookmarks.

The achievement grid listens to one query joining definitions, unlocks and month state. The UI receives typed summaries. It keeps the subscription alive across ordinary widget rebuilds.

## 5. USER TRACKING SYSTEM

### Overview

Your app tracks user actions in **three dimensions**:

1. **Cumulative Progress** (all-time stats)
2. **Daily Progress** (today's activity)
3. **Streak** (consecutive days active)

---

### 5.1 Data Flow Architecture

```
User Action (e.g., read ayah)
      ↓
UserProgressRepository.applyUserActivity()
      ↓
Transaction:
  1. Update Cumulative Table (user_progress_table)
  2. Update Daily Table (user_daily_progress_table)
  3. Calculate Streak (StreakService)
  4. Check Achievements (AchievementEngine)
      ↓
SQLite (Drift) emits changes
      ↓
Stream (watchUserProgress())
      ↓
Cubit (UserProgressCubit) listens
      ↓
UI rebuilds automatically
```

---

### 5.2 Activity Types

The repository recognizes these activity types:

| Activity Type | What it tracks | Meaningful for Streak? |
|--------------|----------------|------------------------|
| `read_ayah` | Single ayah read | ✅ Yes |
| `read_ayahs` | Multiple ayahs read | ✅ Yes |
| `mark_surah_completed` | Finished a surah | ✅ Yes |
| `listening_time` | Audio listening duration | ✅ Yes |
| `zikr` | Counter increments (dhikr) | ✅ Yes |
| `dua` | Dua recited | ✅ Yes |
| `read_hadith` | Hadith read | ✅ Yes |
| Manual activities | Challenges (prayer, fasting) | ✅ Yes |

---

### 5.3 How Streak Works

**Location:** `lib/core/services/streak_service.dart`

**Core Logic:**

```dart
StreakResult calculateStreakOnActivity({
  required int currentStreak,
  required int bestStreak,
  DateTime? lastActiveDate,
  DateTime? activityDate,
}) {
  final today = activityDate ?? DateTime.now();
  
  // First activity ever
  if (lastActiveDate == null) {
    return StreakResult(
      currentStreak: 1,
      bestStreak: max(bestStreak, 1),
      lastActiveDate: today,
      wasUpdated: true,
    );
  }
  
  final daysDiff = _daysDifference(lastActiveDate, today);
  
  if (daysDiff == 0) {
    // Same day - no change
    return StreakResult(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      lastActiveDate: lastActiveDate,
      wasUpdated: false,
    );
  } else if (daysDiff == 1) {
    // Consecutive day - increment streak
    final newStreak = currentStreak + 1;
    return StreakResult(
      currentStreak: newStreak,
      bestStreak: max(bestStreak, newStreak),
      lastActiveDate: today,
      wasUpdated: true,
    );
  } else {
    // Missed day(s) - reset to 1
    return StreakResult(
      currentStreak: 1,
      bestStreak: bestStreak,
      lastActiveDate: today,
      wasUpdated: true,
    );
  }
}
```

**Rules:**
- Streak increments only if user was active **yesterday**
- Multiple activities in the same day don't increase streak
- Missing a day resets streak to 1
- Best streak is never lost (historical record)

---

### 5.4 Streak Calculation Example

**Scenario:**

| Date | User Active? | Streak Before | Streak After |
|------|-------------|---------------|--------------|
| Jan 1 | ❌ No | 0 | 0 |
| Jan 2 | ✅ Yes | 0 | 1 (first activity) |
| Jan 3 | ✅ Yes | 1 | 2 (consecutive) |
| Jan 4 | ❌ No | 2 | 2 (no change - day not over) |
| Jan 5 | ✅ Yes | 2 | 1 (reset - missed Jan 4) |
| Jan 6 | ✅ Yes | 1 | 2 |
| Jan 7 | ✅ Yes | 2 | 3 |

---

### 5.5 Database Update Flow

**Example: User reads an ayah**

```dart
// 1. UI calls
await context.read<UserProgressCubit>().applyActivity(
  activityType: 'read_ayah',
  payload: ReadAyahPayload(surahId: 1, ayahId: 1),
);

// 2. Cubit forwards to Repository
await repository.applyUserActivity(
  activityType: 'read_ayah',
  payload: payload,
);

// 3. Repository processes
Future<void> _handleReadAyah(ReadAyahPayload p) async {
  // A. Update Cumulative
  final progress = await _userProgressDao.getOrCreateProgress(_userId);
  final currentAyahs = Map<String, List<int>>.from(progress.ayahsRead);
  
  // Add ayah to map
  if (!currentAyahs.containsKey(p.surahId.toString())) {
    currentAyahs[p.surahId.toString()] = [];
  }
  if (!currentAyahs[p.surahId.toString()]!.contains(p.ayahId)) {
    currentAyahs[p.surahId.toString()]!.add(p.ayahId);
  }
  
  // Save to DB
  await _userProgressDao.updateProgress(_userId, UserProgressTableCompanion(
    ayahsRead: Value(currentAyahs),
    totalAyahsRead: Value(progress.totalAyahsRead + 1),
    updatedAt: Value(DateTime.now()),
  ));
  
  // B. Update Daily
  await _dailyProgressDao.incrementAyahsRead(_userId, 1);
  
  // C. Update Streak
  await _updateStreakOnActivity();
  
  // D. Check Achievements
  await _achievementEngine.autoCheckAchievements();
}
```

---

### 5.6 Achievement System

**Location:** `lib/core/services/achievement_engine.dart`

**How Achievements Work:**

```
User performs action
      ↓
Repository calls: achievementEngine.autoCheckAchievements()
      ↓
Engine queries user progress from DB
      ↓
For each achievement:
  - Check if conditions met
  - If yes & not already unlocked:
      → Insert into unlocked_achievements_table
      → Set celebrated = 0 (needs celebration)
      ↓
Cubit calls: achievementEngine.getNewlyUnlockedAchievements()
      ↓
Returns achievements where celebrated = 0
      ↓
UI shows celebration dialog
      ↓
After showing: achievementEngine.markAsCelebrated(achievementId)
```

**Achievement Types:**

```dart
enum AchievementConditionType {
  totalAyahsRead,
  totalSurahsCompleted,
  currentStreak,
  totalReadingMinutes,
  totalDhikr,
  totalHadithsRead,
  totalDuas,
  challengesCompleted,
}
```

**Example Achievement:**

```json
{
  "id": "first_ayah",
  "title": "First Steps",
  "description": "Read your first ayah",
  "condition_type": "totalAyahsRead",
  "condition_value": 1,
  "reward_hasanat": 100,
  "icon": "book",
  "rarity": "common"
}
```

**Check Logic:**

```dart
Future<void> autoCheckAchievements() async {
  final progress = await _db.getUserProgress(userId);
  final achievements = await _db.getAllAchievements();
  
  for (final achievement in achievements) {
    final isUnlocked = await _db.isAchievementUnlocked(userId, achievement.id);
    if (isUnlocked) continue; // Skip if already unlocked
    
    final conditionMet = _checkCondition(achievement, progress);
    
    if (conditionMet) {
      await _db.unlockAchievement(
        userId: userId,
        achievementId: achievement.id,
        unlockedAt: DateTime.now(),
      );
    }
  }
}

bool _checkCondition(Achievement achievement, UserProgress progress) {
  switch (achievement.conditionType) {
    case 'totalAyahsRead':
      return progress.totalAyahsRead >= achievement.conditionValue;
    case 'currentStreak':
      return progress.currentStreak >= achievement.conditionValue;
    // ... more conditions
  }
}
```

---

## 6. ANIMATIONS

### Overview

Flutter animations are built on these core concepts:

1. **AnimationController** - Drives the animation (0.0 → 1.0)
2. **Tween** - Defines value range (e.g., 0.0 → 1.0, or Offset(0,1) → Offset(0,0))
3. **Curve** - Easing function (linear, easeIn, easeOut, bounce, etc.)
4. **AnimatedWidget / AnimatedBuilder** - Rebuilds when animation value changes

---

### 6.1 AnimationController

**What it does:**
- Generates values from 0.0 to 1.0 over a duration
- Can go forward, reverse, repeat, or stop

**Example:**

```dart
class _MyWidgetState extends State<MyWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,                          // Provides ticker (animation frame callbacks)
      duration: const Duration(seconds: 2), // 2 seconds long
    );
    _controller.forward(); // Start animation (0.0 → 1.0)
  }
  
  @override
  void dispose() {
    _controller.dispose(); // Clean up
    super.dispose();
  }
}
```

**What is `vsync`?**
- Synchronizes animation with screen refresh rate (60fps)
- Prevents off-screen animations from consuming resources
- `SingleTickerProviderStateMixin` provides the ticker

---

### 6.2 Tween

**What it does:**
- Maps 0.0→1.0 to any value range you want

**Examples:**

```dart
// Opacity animation (0.0 → 1.0)
final opacityTween = Tween<double>(begin: 0.0, end: 1.0);

// Scale animation (0.5 → 1.0)
final scaleTween = Tween<double>(begin: 0.5, end: 1.0);

// Color animation (red → blue)
final colorTween = ColorTween(begin: Colors.red, end: Colors.blue);

// Position animation (off-screen → on-screen)
final slideTween = Tween<Offset>(begin: Offset(0, 1), end: Offset.zero);
```

**Creating an Animation:**

```dart
final _controller = AnimationController(vsync: this, duration: Duration(seconds: 1));

final _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
```

Now `_fadeAnimation.value` goes from 0.0 to 1.0 as the controller runs.

---

### 6.3 AnimatedBuilder

**What it does:**
- Rebuilds widgets whenever animation value changes
- Optimizes performance (only rebuilds specified widget, not entire tree)

**Example:**

```dart
AnimatedBuilder(
  animation: _controller,
  builder: (context, child) {
    return Opacity(
      opacity: _controller.value, // 0.0 → 1.0
      child: child,
    );
  },
  child: const Text('Fading Text'), // Child doesn't rebuild (optimization)
);
```

**How it works:**
1. `_controller` notifies listeners every frame
2. `AnimatedBuilder` rebuilds `builder` function
3. `child` widget is reused (not rebuilt)

---

### 6.4 TweenAnimationBuilder

**What it does:**
- Simplified animation widget - no need to manage controller manually
- Automatically animates from current value to target value

**Example:**

```dart
TweenAnimationBuilder<double>(
  tween: Tween(begin: 0.0, end: 1.0),
  duration: const Duration(milliseconds: 500),
  curve: Curves.easeOut,
  builder: (context, value, child) {
    return Transform.translate(
      offset: Offset(-20 * (1 - value), 0), // Slide in from left
      child: Opacity(
        opacity: value,
        child: child,
      ),
    );
  },
  child: const Text('Animated Text'),
);
```

**When to use:**
- One-off animations (e.g., widget appearing on screen)
- Don't need to control animation manually (no play/pause/reverse)

---

### 6.5 Built-in Animated Widgets

Flutter provides ready-made animated widgets:

| Widget | What it animates | Example |
|--------|------------------|---------|
| `FadeTransition` | Opacity | Fade in/out |
| `SlideTransition` | Position | Slide from side |
| `ScaleTransition` | Size | Grow/shrink |
| `RotationTransition` | Rotation | Spin |
| `AnimatedContainer` | Any property | Smooth property changes |
| `AnimatedOpacity` | Opacity | Fade with auto-controller |
| `AnimatedPositioned` | Position | Move in Stack |

**Example: SlideTransition**

```dart
final _controller = AnimationController(vsync: this, duration: Duration(milliseconds: 500));
final _slideAnimation = Tween<Offset>(
  begin: const Offset(0, 0.2), // Start 20% below
  end: Offset.zero,              // End at normal position
).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

SlideTransition(
  position: _slideAnimation,
  child: MyWidget(),
);

_controller.forward(); // Trigger animation
```

---

### 6.6 Curves (Easing Functions)

**Common curves:**

```dart
Curves.linear       // Constant speed
Curves.easeIn       // Slow start, fast end
Curves.easeOut      // Fast start, slow end
Curves.easeInOut    // Slow start and end, fast middle
Curves.bounceIn     // Bounces at start
Curves.bounceOut    // Bounces at end
Curves.elasticOut   // Overshoots and bounces back
```

**Applying curves:**

```dart
final animation = Tween<double>(begin: 0, end: 1).animate(
  CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut, // Apply easing
  ),
);
```

---

### 6.7 Real Example from Your App: Splash Screen

**Location:** `lib/features/splash/presentation/splash.dart`

```dart
class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _glowController;
  
  late Animation<double> _backgroundFade;
  late Animation<double> _mushafScale;
  late Animation<double> _titleOpacity;
  
  @override
  void initState() {
    super.initState();
    
    // Main timeline: 5 seconds
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
    );
    
    // Continuous glow pulse
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    // Phase 1: Background fade (0.0 - 0.15)
    _backgroundFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.15, curve: Curves.easeOut),
      ),
    );
    
    // Phase 2: Mushaf scale (0.1 - 0.35)
    _mushafScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.1, 0.35, curve: Curves.easeOutCubic),
      ),
    );
    
    // Phase 3: Title opacity (0.6 - 0.8)
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.6, 0.8, curve: Curves.easeOut),
      ),
    );
    
    // Start animation
    _mainController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 800), widget.onComplete);
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_mainController, _glowController]),
      builder: (context, child) {
        return Stack(
          children: [
            // Background with fade-in
            Opacity(
              opacity: _backgroundFade.value,
              child: Container(color: Colors.blue),
            ),
            
            // Mushaf image with scale
            Center(
              child: Transform.scale(
                scale: _mushafScale.value,
                child: Image.asset('assets/mushaf.png'),
              ),
            ),
            
            // Title with fade-in
            Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: Opacity(
                opacity: _titleOpacity.value,
                child: const Text('FurQan', style: TextStyle(fontSize: 48)),
              ),
            ),
          ],
        );
      },
    );
  }
  
  @override
  void dispose() {
    _mainController.dispose();
    _glowController.dispose();
    super.dispose();
  }
}
```

**What happens:**
1. **0-0.15s:** Background fades in
2. **0.1-0.35s:** Mushaf scales from 70% to 100%
3. **0.6-0.8s:** Title fades in
4. **Continuous:** Glow pulses repeatedly
5. **After 5s:** Calls `onComplete()` callback

**Key takeaways:**
- **Interval:** Allows staggered animations on one controller
- **Multiple controllers:** One for timeline, one for loops
- **Listenable.merge:** Rebuild when ANY animation changes
- **Dispose:** Always clean up controllers to prevent memory leaks

---

## 7. BACKGROUND DESIGN & UI

### 7.1 Gradient Backgrounds

**Common pattern in your app:**

```dart
Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF10B981), // Emerald green
        Color(0xFF059669), // Darker green
        Color(0xFF065F46), // Even darker
      ],
    ),
  ),
);
```

**Gradient types:**
- `LinearGradient` - Straight line gradient
- `RadialGradient` - Circular gradient from center
- `SweepGradient` - Rotational gradient (like radar)

---

### 7.2 Reusable Background Component

**Location:** `lib/core/bgs/bgs.dart`

```dart
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});
  
  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground> with TickerProviderStateMixin {
  late AnimationController _patternController;
  late bool _animationsEnabled;
  
  @override
  void initState() {
    super.initState();
    _animationsEnabled = Prefs.animationsNotifier.value;
    
    _patternController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 120),
    );
    
    if (_animationsEnabled) {
      _patternController.repeat();
    }
    
    // Listen for animation toggle
    Prefs.animationsNotifier.addListener(_onAnimationToggle);
  }
  
  void _onAnimationToggle() {
    setState(() {
      _animationsEnabled = Prefs.animationsNotifier.value;
      if (_animationsEnabled) {
        _patternController.repeat();
      } else {
        _patternController.stop();
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Stack(
      children: [
        // Base gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark 
                ? [Color(0xFF0F172A), Color(0xFF1E293B)]
                : [Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
            ),
          ),
        ),
        
        // Animated pattern overlay
        if (_animationsEnabled)
          AnimatedBuilder(
            animation: _patternController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _patternController.value * 2 * 3.14159,
                child: Opacity(
                  opacity: 0.05,
                  child: child,
                ),
              );
            },
            child: CustomPaint(
              painter: IslamicPatternPainter(),
              size: Size.infinite,
            ),
          ),
      ],
    );
  }
}
```

**Used in screens:**

```dart
Scaffold(
  body: Stack(
    children: [
      Positioned.fill(child: AnimatedBackground()), // Background
      SafeArea(child: YourContent()),              // Foreground
    ],
  ),
);
```

---

### 7.3 Card Design Patterns

**Glass morphism effect:**

```dart
Container(
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.1), // Semi-transparent
    borderRadius: BorderRadius.circular(20),
    border: Border.all(color: Colors.white.withOpacity(0.2)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.1),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  ),
  child: BackdropFilter(
    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
    child: YourContent(),
  ),
);
```

**Neumorphism (soft UI):**

```dart
Container(
  decoration: BoxDecoration(
    color: backgroundColor,
    borderRadius: BorderRadius.circular(20),
    boxShadow: [
      // Light shadow (top-left)
      BoxShadow(
        color: Colors.white.withOpacity(0.8),
        offset: const Offset(-5, -5),
        blurRadius: 10,
      ),
      // Dark shadow (bottom-right)
      BoxShadow(
        color: Colors.black.withOpacity(0.2),
        offset: const Offset(5, 5),
        blurRadius: 10,
      ),
    ],
  ),
);
```

---

### 7.4 Responsive Design Pattern

**Location:** Throughout the app (using Responsive class)

```dart
final responsive = Responsive(context);

// Spacing
SizedBox(height: responsive.sp(16)); // Scales with screen size

// Font size
Text(
  'Title',
  style: TextStyle(fontSize: responsive.sp(24)),
);

// Layout decisions
if (responsive.isLandscape) {
  return Row(...); // Horizontal layout
} else {
  return Column(...); // Vertical layout
}
```

---

## 8. SEARCH FEATURE FLOW

[NormalizedSearchDataSource](../lib/features/search/data/data_source/normalized_search_data_source.dart) opens recent history separately from the Quran index. On first search it requests rows from the canonical Quran database and normalizes them in a worker isolate. The in-memory index retains original text for display. Ranked searches group phrase matches, all-term matches and any-term matches before applying the offset and limit.

History is stored in `search_history.db` and retains ten recent queries. A new installation can search offline. Changes to normalization or ranking should pass the [search regression tests](../test/features/search/) and the [bundled data benchmark](../scripts/performance_test.dart).
