# FurQan App - Technical Deep Dive

This document provides a comprehensive, line-by-line technical explanation of the FurQan app's core systems. It is intended for developers maintaining the codebase.

---

## 1. RenderFlex Errors

### What is a RenderFlex Error?

In Flutter, a `RenderFlex overflow` occurs when a Flex widget (Row or Column) attempts to render children that exceed its main axis available space. Unlike the web, Flutter layouts are strict about constraints. If a Column has 100px height but children need 120px, it throws an error.

### Experience in this App

**Scenario**: In `tafsir_surah_selection_page.dart` (and similar grid items like `ayah_card.dart`), we faced overflow errors when Arabic text or dynamic content expanded beyond the allocated card height in the Grid.

**Concrete Example**: `_buildSurahGridCard`
A `Column` inside a `Container` (acting as a grid tile) contained:

- Arabic Name (Large font)
- English Name
- Audio Count

**The Cause**:
Using a fixed `childAspectRatio` in `SliverGridDelegateWithFixedCrossAxisCount` restricts the height of each tile. If the Arabic font scales up (accessibility) or the text is long, the children of the `Column` exceed that fixed height.

**The Fix**:
We applied the following pattern:

1.  **`MainAxisSize.min`**: Tells the Column to shrink-wrap its children, though in a fixed-height Grid tile, this is less critical than the next step.
2.  **`Flexible` or `Expanded`**: Wrapping text widgets in `Flexible(child: Text(...))`.
    - _Why_: This forces the Text widget to negotiate its size within the remaining space rather than demanding full intrinsic height.
3.  **`TextOverflow.ellipsis`**: Preventing multi-line expansion that breaks the layout.

**Code Reference**: `lib/features/tafsir/presentation/screens/tafsir_surah_selection_page.dart`

```dart
Column(
  mainAxisAlignment: MainAxisAlignment.center,
  mainAxisSize: MainAxisSize.min, // 1. Compact vertical arrangement
  children: [
    Flexible( // 2. Allow shrinking if space is tight
      child: Text(
        item.suraNameArabic,
        maxLines: 1, // 3. Enforce single line
        overflow: TextOverflow.ellipsis,
      ),
    ),
    // ... other children
  ],
)
```

---

## 2. NextPrayerCard Data Flow

This feature displays the next upcoming prayer time, updating every minute.

### Logic Flow

1.  **Data Source**: `PrayerTimesCubit`
    - The card listens to `PrayerTimesState`.
    - When `state` is `PrayerTimesLoaded`, it lets access `state.prayerResponseEntity.timings`.

2.  **Calculation Logic**: `_calculateNextPrayer` in `next_prayer_card.dart`
    - **Inputs**: Current system time (`DateTime.now()`) and Prayer Timings (Strings "HH:MM").
    - **Conversion**: Both are converted to "minutes from midnight" (e.g., 05:00 = 300 min).
    - **Loop**: Iterates through Fajr, Dhuhr, Asr, Maghrib, Isha.
    - **Comparison**: The first prayer with `prayerMinutes > currentMinutes` is selected.
    - **Fallback**: If no prayer is left today (i.e., after Isha), it defaults to **Fajr of the next day**. The time remaining is calculated as `(Minutes until Midnight) + (Fajr Minutes)`.

3.  **Updates & Rebuilds**:
    - **`_startCountdownTimer`**: A `Timer.periodic` runs every 1 minute.
    - It calls `_calculateNextPrayer`, which calls `setState`.
    - `setState` updates `_remainingMinutes` and `_nextPrayerKey`.
    - The UI simply re-renders the text based on these variables.

**Code Reference**: `lib/features/home/presentation/widgets/next_prayer_card.dart`

---

## 3. UserProgress Storage & Updates

User progress is tracked cumulatively (all-time) and daily.

### Storage Architecture

- **Engine**: SQLite (via `drift` package).
- **Tables**: `user_progress_table` (Cumulative) and `user_daily_progress_table` (Daily).
- **Persistence**: Local-only (device file structure `furqan.db`).

### Data Model (`UserProgress`)

Located in `lib/core/models/main_models/user_progress.dart`. Key fields:

- `ayahsRead`: Map<String, List<int>> (SurahID -> List of AyahIDs).
- `surahsReadIds`: List<int> (Completed Surahs).
- `duasAndAzkar`: int (Total count).
- `readingTime`: double (Minutes).

### Update Lifecycle

1.  **Trigger**: User performs an action (e.g., finishes reading a page).
2.  **Repository**: `LocalUserProgressRepository.applyUserActivity` is called.
3.  **Switch Case**: Determines activity type (`read_ayah`, `listening_time`, `zikr`).
4.  **Transaction**:
    - Updates **Cumulative** table (adds to total).
    - Updates **Daily** table (adds to today's stats).
    - Updates **Streak** (calculates if streak continues).
5.  **Synchronization**:
    - The repository exposes `watchUserProgress()` which returns a `Stream<UserProgress>`.
    - Cubits (like `StatsCubit`) listen to this stream.
    - When SQLite updates, Drift emits a new value, auto-updating the UI.

**Code Reference**: `lib/data/local/repos/local_user_progress_repo.dart`

---

## 4. Daily Challenges System

A system that generates 3 unique challenges per day.

### Generation Logic (`_ensureTodayChallenges`)

Located in `LocalHomeRepository` (`lib/data/local/repos/local_home_repo.dart`).

1.  **Check Condition**: Called when Home loads. Checks `UserDailyChallengesTable` for the current user and date.
2.  **Invalidation Rules**:
    - If challenges belong to a past date (`stale`).
    - If count is not exactly 3.
    - If challenges have "old IDs" (legacy data).
    - _Action_: Delete existing rows.
3.  **Generation**:
    - If no valid challenges exist, it loads `kDailyChallengesTemplates` (static list).
    - **Shuffle**: Randomizes the list `templates.shuffle(random)`.
    - **Selection**: Takes the top 3 items `templates.take(3)`.
4.  **Persist**: Inserts these 3 rows into `UserDailyChallengesTable`.

### Storage

- Table: `user_daily_challenges_table`
- Fields: `id`, `day`, `title`, `target` (e.g., Read 10 ayahs), `progress`, `completed`.

---

## 5. Challenge Completion Tracking

### How Completion is Detected

1.  **User Action**: User clicks a checkbox or the system detects an event (if tied to auto-tracking, though currently `updateDailyChallengeProgress` handles manual/specific updates).
2.  **Repository Call**: `LocalHomeRepository.updateDailyChallengeProgress(id, progress)`.
3.  **DB Update**: `UserDailyChallengesDao` updates the `progress` column for that challenge row.

### Immediate UI Reflection

1.  **Stream Pattern**: The Home screen (via `HomeCubit`) listens to `watchTodayChallenges()` from the repository.
2.  **Drift Magic**: Since `watchTodayChallenges` is a Drift Stream, any SQL `UPDATE` to the challenges table **immediately** pushes a new list of objects to the Stream.
3.  **BlocBuilder**: The UI receives the new state with updated progress and rebuilds the Challenge Card instantly, showing the completion checkmark or progress bar.

---

## 6. Search System (Full Flow)

### Flow Overview

**UI** (`SearchPage`) -> **Cubit** (`SearchCubit`) -> **Repo** (`SearchRepository`) -> **Source** (`LocalSearchDataSource`) -> **SQLite**

### Detailed Steps

1.  **Input Starts**: User types in `SearchPage` (`text_field_search`).
2.  **Processing**: `SearchCubit.search(keyword)` is called.
    - Resets offset to 0.
    - Emits `SearchLoading`.
3.  **Fetching**:
    - `SearchRepository` calls `LocalSearchDataSource`.
    - **The Magic**: `LocalSearchDataSource` constructs a **raw SQL query**. It typically uses `fmm` (FTS) or standard `LIKE %query%` clauses to find Ayahs containing the text in the active quran DB.
4.  **Pagination**:
    - Initial fetch gets 20 results (`limit: 20`).
    - `loadMore()` fetches the next 20 (`offset: 20`).
5.  **UI Update**:
    - Results are mapped to `SearchAyah` models.
    - Cubit emits `SearchSuccess(results: [...])`.
    - `ListView.builder` renders `AyahSearchItem`.

**Code Reference**: `lib/features/search/presentation/cubit/search_cubit.dart`

---

## 7. Cubits & UI State Flow

All features follow the **BLoC/Cubit** pattern.

### 1. HomeCubit

- **State**: `HomeState` (Loading, Loaded with `DailyProgress` & `DailyChallenges`, Error).
- **Triggers**: `loadHomeData()` (App start), `refresh()` (Pull to refresh).
- **Reacts To**: Streams from `LocalHomeRepository`. If DB changes, `HomeCubit` emits new `Loaded` state automatically.

### 2. PrayerTimesCubit

- **State**: `PrayerTimesLoading`, `PrayerTimesLoaded` (contains `Timings`), `PrayerTimesError`.
- **Triggers**: `getPrayerTimes()`.
- **Loop**: Fetch coordinates -> Calc Times -> Emit Loaded -> UI (NextPrayerCard) calculates countdown.

### 3. SearchCubit

- **State**: `SearchInitial`, `SearchLoading`, `SearchSuccess` (has results list), `SearchEmpty`.
- **Triggers**: `search(text)`, `loadMore()`.
- **Loop**: Input -> Repo Search -> State -> UI List.

### 4. AudioCubit (Global)

- **State**: `AudioState` (isPlaying, position, duration, currentSurah).
- **Triggers**: `loadSurah`, `play`, `pause`, `skip`.
- **Loop**: `AudioService` streams position -> `AudioCubit` listens -> Emits `AudioState` -> `MiniPlayer` rebuilds progress bar.

---

## 8. SQLite Data Handling

We use **Drift** (formerly Moor) as the ORM layer over SQLite.

### 1. Setup

- **File**: `lib/data/local/databases/app_data_base.dart`.
- **Tables**: Defined in Dart classes extending `Table` (e.g., `UserProgressTable`).

### 2. Fetching Step-by-Step

1.  **Query**: DAOs (Data Access Objects) construct queries.
    - Example: `select(userProgressTable).watchSingle()`.
2.  **Conversion (Raw -> Dart)**:
    - Drift generates a "Data Class" (e.g., `UserProgressEntry`) holding raw values (String, int, Blob).
    - Complex types (Lists, Maps) are stored as JSON strings using `JSONConverter`.
3.  **Mapping (Data Class -> Domain Model)**:
    - Repositories perform the final mapping.
    - Example: `_mapEntryToUserProgress` in `LocalUserProgressRepository` takes the auto-generated `UserProgressEntry` and returns the clean `UserProgress` domain object.

---

## 9. Listening Session & Sheikhs

### Fetching Sheikhs

- **Source**: Local JSON Assets.
- **File**: `lib/features/listening/data/datasources/reciters_data_source.dart`.
- **Files**: `assets/quran/reciters_en.json` & `reciters_ar.json`.
- **Process**:
  1.  Loads both JSONs.
  2.  Parses English list.
  3.  Maps Arabic names by ID.
  4.  Merges them into `ReciterModel`.
  5.  Caches the result in memory.

### Audio Session Logic

- **Manager**: `AudioCubit` (Core Service) wraps `QuranAudioHandler`.
- **Playback**: Uses `just_audio` package.
- **Background**: `audio_service` package keeps the app alive and handles Notification Center logic.
- **Sync**:
  - `AudioPlayer` streams `position`.
  - `AudioCubit` listens to stream -> `emit(state.copyWith(position: p))`.
  - `Stats`: When playing, `_startTracking` runs a timer to increment `listeningMinutes` in SQLite every 10 seconds.
