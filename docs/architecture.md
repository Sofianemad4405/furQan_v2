# FurQan App - Complete Technical Architecture Guide

> A comprehensive deep-dive into the internal workings of the FurQan Quran application

---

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
- **Hive** for caching Surah metadata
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
| Surah Metadata | Hive | Fast in-memory cache, simple key-value |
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

You have **4 main API clients**:

1. **`ApiService`** - Main Quran API (`quranapi.pages.dev`)
   - Get surahs list
   - Get surah details with ayahs
   - Get verse audio URLs
   - Get reciters list

2. **`TafsirClient`** - Tafsir API (`api.quran-tafseer.com`)
   - Get tafsir providers
   - Get verse tafsir by provider

3. **`PrayerTimesClient`** - Prayer times API (`api.aladhan.com`)
   - Get prayer times by location and date

4. **`AdhkarClient`** - Adhkar API (GitHub-hosted JSON)
   - Get adhkar by category

---

### 2.3 How HTTP Requests Work

**Example: Fetching Prayer Times**

**Step 1: Define API Interface**

```dart
// prayer_times_client.dart
@RestApi(baseUrl: 'https://api.aladhan.com/v1')
abstract class PrayerTimesClient {
  factory PrayerTimesClient(Dio dio) = _PrayerTimesClient;

  @GET("/timings/{date}")
  Future<PrayerResponse> getPrayerTimings(
    @Path("date") String date,
    @Query("latitude") double latitude,
    @Query("longitude") double longitude,
    @Query("method") int method,
  );
}
```

**Step 2: Retrofit Generates Implementation**

Run `build_runner`:
```bash
flutter pub run build_runner build
```

This creates `prayer_times_client.g.dart` with the actual HTTP code:

```dart
class _PrayerTimesClient implements PrayerTimesClient {
  final Dio _dio;
  
  @override
  Future<PrayerResponse> getPrayerTimings(...) async {
    final _options = Options(method: 'GET');
    final _result = await _dio.fetch<Map<String, dynamic>>(_options);
    return PrayerResponse.fromJson(_result.data!);
  }
}
```

**Step 3: Dependency Injection**

```dart
// get_it_service.dart
sl.registerLazySingleton<PrayerTimesClient>(
  () => PrayerTimesClient(sl<DioFactory>().getDio()),
);
```

**Step 4: Repository Uses Client**

```dart
// prayer_times_repo_impl.dart
class PrayerTimesRepoImpl {
  final PrayerTimesClient datasource;
  
  @override
  Future<PrayerResponseEntity> getPrayerTimings(...) async {
    try {
      final response = await datasource.getPrayerTimings(...);
      return response.toEntity();
    } catch (e) {
      throw ServerFailure();
    }
  }
}
```

**Step 5: Cubit Calls Repository**

```dart
// prayer_times_cubit.dart
Future<void> getPrayerTimes() async {
  emit(PrayerTimesLoading());
  
  try {
    final result = await repository.getPrayerTimings(...);
    emit(PrayerTimesLoaded(result));
  } catch (e) {
    emit(PrayerTimesError(e.toString()));
  }
}
```

---

### 2.4 Response Parsing

**Models use `fromJson` factories:**

```dart
class PrayerResponse {
  final PrayerData data;
  
  factory PrayerResponse.fromJson(Map<String, dynamic> json) {
    return PrayerResponse(
      data: PrayerData.fromJson(json['data']),
    );
  }
}
```

When Dio receives JSON, Retrofit automatically calls `.fromJson()`.

---

### 2.5 Error Handling

**Three levels of error handling:**

1. **Network Level (Dio Interceptor)**
   ```dart
   // dio_factory.dart
   dio.interceptors.add(LogInterceptor(
     requestBody: true,
     responseBody: true,
   ));
   ```

2. **Repository Level (Try-Catch)**
   ```dart
   try {
     final response = await datasource.getApi();
     return Right(response); // Success
   } on DioException catch (e) {
     return Left(ServerFailure()); // Network error
   } catch (e) {
     return Left(CacheFailure()); // Other error
   }
   ```

3. **Cubit Level (State Emission)**
   ```dart
   try {
     final result = await repo.fetch();
     emit(Success(result));
   } catch (e) {
     emit(Error('errors_network'));
   }
   ```

---

### 2.6 Caching Strategy

**Prayer Times Example:**

```dart
// Cache last fetched times in SharedPreferences
final prefs = await SharedPreferences.getInstance();
final cached = prefs.getString('prayer_times_cache');

if (cached != null) {
  final cachedData = jsonDecode(cached);
  final cacheDate = DateTime.parse(cachedData['date']);
  
  // Use cache if less than 1 day old
  if (DateTime.now().difference(cacheDate).inDays < 1) {
    return PrayerResponse.fromJson(cachedData);
  }
}

// Otherwise fetch from API
final response = await client.getPrayerTimings(...);
prefs.setString('prayer_times_cache', jsonEncode(response.toJson()));
return response;
```

---

## 3. AUDIO SYSTEM

### Overview

Your audio system uses:
- **just_audio** - Core audio playback engine
- **audio_service** - Background audio support (Android/iOS media controls)
- **AudioCubit** - Global singleton state manager

---

### 3.1 Architecture

```
AudioCubit (Singleton)
      ↓
AudioPlayer (just_audio)
      ↓
AudioHandler (audio_service)
      ↓
System Media Controls (Android/iOS)
```

---

### 3.2 Audio Loading Flow

**Example: Playing a Surah**

```
1. User taps "Play" on Surah Al-Fatiha
      ↓
2. UI calls: context.read<AudioCubit>().loadSurah(...)
      ↓
3. AudioCubit adds command to queue
      ↓
4. Queue processor picks up command
      ↓
5. AudioCubit calls: _audioHandler.loadSurah(...)
      ↓
6. AudioHandler creates MediaItem with metadata
      ↓
7. AudioHandler calls: _player.setUrl(audioUrl)
      ↓
8. just_audio loads audio file (HTTP or local)
      ↓
9. AudioPlayer streams position updates
      ↓
10. AudioCubit listens to stream → emits new AudioState
      ↓
11. UI rebuilds (BlocBuilder) → updates progress bar
```

---

### 3.3 Key Components

#### 3.3.1 AudioCubit (lib/core/services/audio_cubit.dart)

**Responsibilities:**
- Manage audio state (playing, paused, position, duration)
- Queue audio commands (prevents race conditions)
- Handle skip next/previous
- Track listening time for user progress

**State Model:**

```dart
class AudioState {
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration? duration;
  final int currentSurahNumber;
  final String currentSurahName;
  final String reciterName;
  final AudioType audioType; // quran, tafsir, adhkar
  // ... more fields
}
```

**Command Queue System:**

The cubit uses a queue to prevent simultaneous operations:

```dart
final _commandQueue = Queue<_AudioCommand>();
bool _isProcessingQueue = false;

Future<bool> _enqueueCommand(_AudioCommandType type, Map params) async {
  final command = _AudioCommand(type, params);
  _commandQueue.add(command);
  _processQueue(); // Process asynchronously
  return command.completer.future;
}

Future<void> _processQueue() async {
  if (_isProcessingQueue || _commandQueue.isEmpty) return;
  
  _isProcessingQueue = true;
  
  while (_commandQueue.isNotEmpty) {
    final command = _commandQueue.removeFirst();
    try {
      await _executeCommand(command);
      command.completer.complete(true);
    } catch (e) {
      command.completer.complete(false);
    }
  }
  
  _isProcessingQueue = false;
}
```

This ensures audio commands execute **one at a time** in order.

---

#### 3.3.2 AudioHandler (QuranAudioHandler)

**Responsibilities:**
- Interface with `audio_service` package
- Provide system media controls (notification, lock screen)
- Manage AudioPlayer lifecycle

**Key Methods:**

```dart
class QuranAudioHandler extends BaseAudioHandler {
  final AudioPlayer _player;
  
  Future<void> loadSurah(String url, Map<String, String> metadata) async {
    // Create media item for system notification
    mediaItem.add(MediaItem(
      id: url,
      title: metadata['title'],
      artist: metadata['artist'],
      artUri: Uri.parse(metadata['artUri']),
    ));
    
    // Load audio
    await _player.setUrl(url);
    
    // Update playback state
    playbackState.add(PlaybackState(
      playing: false,
      controls: [MediaControl.play, MediaControl.stop],
      processingState: AudioProcessingState.ready,
    ));
  }
  
  @override
  Future<void> play() => _player.play();
  
  @override
  Future<void> pause() => _player.pause();
}
```

---

### 3.4 Background Audio

**How it works:**

1. **AudioHandler registers as a service:**
   ```dart
   // In main.dart
   final audioCubit = sl<AudioCubit>();
   await audioCubit.init(); // Initializes AudioHandler
   ```

2. **AudioHandler keeps audio playing when app is in background:**
   - `audio_service` runs in a separate isolate
   - AudioPlayer continues even when UI is destroyed
   - System shows persistent notification with controls

3. **User taps notification → triggers handler methods:**
   ```dart
   @override
   Future<void> play() async {
     await _player.play();
     playbackState.add(playbackState.value.copyWith(playing: true));
   }
   ```

---

### 3.5 Audio State Management

**How UI stays in sync:**

```dart
// In any widget
BlocBuilder<AudioCubit, AudioState>(
  builder: (context, state) {
    return Text('${state.position.inSeconds}s / ${state.duration?.inSeconds}s');
  },
);
```

**Position Updates:**

```dart
// In AudioCubit
_player.positionStream.listen((position) {
  emit(state.copyWith(position: position));
});

_player.durationStream.listen((duration) {
  emit(state.copyWith(duration: duration));
});
```

Every time the audio position changes, the cubit emits a new state, and all `BlocBuilder` widgets rebuild automatically.

---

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

### 4.5 Cubit Lifecycle & Provider Pattern

**Where Cubits are Provided:**

1. **Global Cubits (main.dart):**
   ```dart
   MultiBlocProvider(
     providers: [
       BlocProvider(create: (_) => ThemeCubit(sl<Prefs>())..init()),
       BlocProvider(create: (_) => LocaleCubit(sl<Prefs>())..init(context)),
       BlocProvider.value(value: sl<AudioCubit>()), // Singleton from DI
     ],
     child: Furqan(),
   );
   ```

2. **Per-Session Cubits (RootPage - after login):**
   ```dart
   MultiBlocProvider(
     providers: [
       BlocProvider(create: (_) => sl<UserProgressCubit>()..load()),
       BlocProvider(create: (_) => sl<HomeCubit>()..loadHome()),
       BlocProvider(create: (_) => sl<StatsCubit>()),
     ],
     child: HomeScreen(),
   );
   ```

3. **Per-Screen Cubits (when navigating):**
   ```dart
   Navigator.push(context, MaterialPageRoute(
     builder: (_) => BlocProvider(
       create: (_) => SearchCubit(sl<SearchRepository>()),
       child: SearchScreen(),
     ),
   ));
   ```

---

### 4.6 Why Factory vs Singleton?

**Factory (per-session):**
```dart
sl.registerFactory<UserProgressCubit>(
  () => UserProgressCubit(sl<UserProgressRepository>()),
);
```
- New instance created every time `sl<UserProgressCubit>()` is called
- Used for user-specific data (login → fresh cubit → logout → dispose → login → new fresh cubit)

**Singleton (global):**
```dart
sl.registerLazySingleton<AudioCubit>(() => AudioCubit());
```
- Single instance shared across entire app
- Used for global state (audio player, theme, locale)

---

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

### 8.1 Complete Flow Diagram

```
┌─────────────────────────────────────────────┐
│          USER INTERFACE                      │
│  (SearchScreen with TextField)              │
└─────────────────┬───────────────────────────┘
                  │ User types "الرحمن"
                  ▼
┌─────────────────────────────────────────────┐
│          SEARCH CUBIT                        │
│  search(keyword: "الرحمن")                  │
│  • Emit SearchLoading state                 │
│  • Call repository                          │
└─────────────────┬───────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────┐
│       SEARCH REPOSITORY                      │
│  • Choose: Online or Offline?               │
│  • If offline → LocalSearchDataSource       │
│  • If online → SearchClient (Retrofit)      │
└─────────────────┬───────────────────────────┘
                  │ Using offline (local SQLite)
                  ▼
┌─────────────────────────────────────────────┐
│    LOCAL SEARCH DATA SOURCE                  │
│  1. Normalize keyword (remove diacritics)   │
│  2. Query SQLite FTS table                  │
│  3. Map results to SearchAyah models        │
└─────────────────┬───────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────┐
│          SQLITE DATABASE                     │
│  Table: quran_ayah_table_fts (FTS5)        │
│  Query:                                     │
│    SELECT * FROM quran_ayah_table_fts      │
│    WHERE text_normalized MATCH 'الرحمن'    │
│    LIMIT 20 OFFSET 0                       │
└─────────────────┬───────────────────────────┘
                  │ Returns 15 ayahs
                  ▼
┌─────────────────────────────────────────────┐
│       REPOSITORY (returns results)          │
└─────────────────┬───────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────┐
│          SEARCH CUBIT                        │
│  • Emit SearchSuccess(results, hasMore)    │
└─────────────────┬───────────────────────────┘
                  │
                  ▼
┌─────────────────────────────────────────────┐
│          USER INTERFACE                      │
│  BlocBuilder rebuilds ListView with results │
│  • Shows ayah cards                         │
│  • Shows "Load More" button if hasMore     │
└─────────────────────────────────────────────┘
```

---

### 8.2 Code Walkthrough

**Step 1: User Input (UI)**

```dart
// search_screen.dart
TextField(
  onChanged: (value) {
    if (value.isEmpty) {
      context.read<SearchCubit>().emit(SearchInitial());
    }
  },
  onSubmitted: (value) {
    context.read<SearchCubit>().search(value); // Trigger search
  },
);
```

---

**Step 2: Cubit Processes Request**

```dart
// search_cubit.dart
Future<void> search(String keyword, {bool exactSearch = false}) async {
  if (keyword.trim().isEmpty) {
    emit(SearchInitial());
    return;
  }
  
  // Reset pagination
  _lastKeyword = keyword;
  _currentOffset = 0;
  _allResults = [];
  
  emit(SearchLoading());
  
  try {
    final response = await repository.search(
      keyword: keyword,
      exactSearch: exactSearch,
      limit: 20,
      offset: 0,
    );
    
    if (response.data.ayahs.isEmpty) {
      emit(SearchEmpty(keyword));
    } else {
      _allResults = response.data.ayahs;
      emit(SearchSuccess(
        results: _allResults,
        totalCount: response.data.count,
        hasMore: _allResults.length < response.data.count,
        keyword: keyword,
      ));
    }
  } catch (e) {
    emit(SearchError('errors_network'));
  }
}
```

---

**Step 3: Repository Delegates to Data Source**

```dart
// search_repository.dart
class SearchRepositoryImpl implements SearchRepository {
  final LocalSearchDataSource localDataSource;
  
  @override
  Future<SearchResponse> search({
    required String keyword,
    required bool exactSearch,
    required int limit,
    required int offset,
  }) async {
    try {
      // Use local database for search
      return await localDataSource.search(
        keyword: keyword,
        exactSearch: exactSearch,
        limit: limit,
        offset: offset,
      );
    } catch (e) {
      throw ServerException();
    }
  }
}
```

---

**Step 4: Local Data Source Queries SQLite**

```dart
// local_search_data_source.dart
Future<SearchResponse> search({
  required String keyword,
  required bool exactSearch,
  required int limit,
  required int offset,
}) async {
  // 1. Normalize keyword (remove diacritics, hamzas)
  final normalized = ArabicNormalizer.normalize(keyword);
  
  // 2. Build FTS query
  final query = exactSearch 
    ? '"$normalized"'  // Exact phrase match
    : normalized;       // Any word match
  
  // 3. Query SQLite FTS table
  final results = await _db.customSelect(
    '''
    SELECT 
      a.number as ayahNumber,
      a.text as ayahText,
      a.surah_number as surahNumber,
      s.name as surahName,
      s.transliteration as surahTransliteration
    FROM quran_ayah_table_fts fts
    JOIN quran_ayah_table a ON fts.rowid = a.rowid
    JOIN quran_surah_table s ON a.surah_number = s.number
    WHERE fts.text_normalized MATCH ?
    ORDER BY rank
    LIMIT ? OFFSET ?
    ''',
    variables: [
      Variable.withString(query),
      Variable.withInt(limit),
      Variable.withInt(offset),
    ],
  ).get();
  
  // 4. Map to models
  final ayahs = results.map((row) => SearchAyah(
    ayahNumber: row.read<int>('ayahNumber'),
    text: row.read<String>('ayahText'),
    surahNumber: row.read<int>('surahNumber'),
    surahName: row.read<String>('surahName'),
    surahTransliteration: row.read<String>('surahTransliteration'),
  )).toList();
  
  // 5. Count total matches
  final countResult = await _db.customSelect(
    'SELECT COUNT(*) as count FROM quran_ayah_table_fts WHERE text_normalized MATCH ?',
    variables: [Variable.withString(query)],
  ).getSingle();
  
  final totalCount = countResult.read<int>('count');
  
  return SearchResponse(
    data: SearchData(
      ayahs: ayahs,
      count: totalCount,
    ),
  );
}
```

---

**Step 5: UI Rebuilds with Results**

```dart
// search_screen.dart
BlocBuilder<SearchCubit, SearchState>(
  builder: (context, state) {
    if (state is SearchLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (state is SearchSuccess) {
      return ListView.builder(
        itemCount: state.results.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.results.length) {
            // Load more button
            return TextButton(
              onPressed: () => context.read<SearchCubit>().loadMore(),
              child: const Text('Load More'),
            );
          }
          
          final ayah = state.results[index];
          return AyahCard(
            ayah: ayah,
            onTap: () => navigateToAyah(ayah),
          );
        },
      );
    }
    
    if (state is SearchEmpty) {
      return Center(
        child: Text('No results for "${state.keyword}"'),
      );
    }
    
    if (state is SearchError) {
      return Center(
        child: Text(state.message.tr()),
      );
    }
    
    return const SizedBox.shrink();
  },
);
```

---

### 8.3 Pagination (Load More)

```dart
// search_cubit.dart
Future<void> loadMore() async {
  if (state is! SearchSuccess || _lastKeyword == null) return;
  
  final currentState = state as SearchSuccess;
  if (!currentState.hasMore) return;
  
  emit(SearchLoadingMore(_allResults)); // Show loading indicator
  
  try {
    final response = await repository.search(
      keyword: _lastKeyword!,
      exactSearch: false,
      limit: _limit,
      offset: _currentOffset, // Next page
    );
    
    _allResults.addAll(response.data.ayahs); // Append results
    _currentOffset += _limit;
    
    emit(SearchSuccess(
      results: _allResults,
      totalCount: response.data.count,
      hasMore: _allResults.length < response.data.count,
      keyword: _lastKeyword!,
    ));
  } catch (e) {
    emit(SearchError('errors_network'));
  }
}
```

---

### 8.4 Search Optimization: Full-Text Search (FTS5)

**Why FTS?**
- Normal SQLite `LIKE '%word%'` is slow on large datasets
- FTS5 creates an inverted index (like Google search)
- Instant results even with millions of ayahs

**How FTS works:**

1. **Create FTS table:**
   ```sql
   CREATE VIRTUAL TABLE quran_ayah_table_fts USING fts5(
     text_normalized,
     content=quran_ayah_table,
     content_rowid=rowid
   );
   ```

2. **Populate FTS table:**
   ```sql
   INSERT INTO quran_ayah_table_fts(rowid, text_normalized)
   SELECT rowid, normalize_arabic(text)
   FROM quran_ayah_table;
   ```

3. **Search using MATCH:**
   ```sql
   SELECT * FROM quran_ayah_table_fts
   WHERE text_normalized MATCH 'الرحمن'
   ORDER BY rank;
   ```

**Rank:** FTS5 ranks results by relevance (more matches = higher rank).

---

## Summary

Your FurQan app is a well-architected Flutter application with:

1. **Multi-layer database strategy** (Drift, raw SQLite, Hive, SharedPreferences)
2. **Clean architecture** (Cubit → Repository → Data Source → Database/API)
3. **Robust audio system** with background playback
4. **Reactive state management** using Bloc/Cubit
5. **Comprehensive user tracking** (progress, streaks, achievements)
6. **Sophisticated animations** with controllers and tweens
7. **Beautiful UI** with gradients, glass morphism, and responsive design
8. **Powerful search** with FTS5 and pagination

Each system is modular, testable, and follows Flutter best practices.

---

**Questions? Need deeper explanation on any section?**
