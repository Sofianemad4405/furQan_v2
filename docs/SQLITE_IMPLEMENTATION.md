# SQLite Implementation Guide

This document describes the local SQLite implementation that replaces the Supabase backend for user stats, daily challenges, and user activity tracking.

## Overview

The app uses **Drift ORM** (formerly Moor) for SQLite database management. All user progress, daily stats, and challenges are stored locally in a SQLite database file (`furqan.db`).

## Database Schema

### 1. User Progress Table (`user_progress_table`)

Stores cumulative (all-time) user statistics.

```sql
CREATE TABLE user_progress_table (
    user_id TEXT PRIMARY KEY,
    total_hassanat INTEGER DEFAULT 0,
    ayahs_read TEXT, -- JSON: {"surah_id": [ayah_ids]}
    surahs_read_ids TEXT, -- JSON: [surah_ids]
    surahs_listened_ids TEXT, -- JSON: [surah_ids]
    duas_and_azkar INTEGER DEFAULT 0,
    ahadith_read INTEGER DEFAULT 0,
    reading_time REAL DEFAULT 0.0, -- in minutes
    listening_minutes REAL DEFAULT 0.0,
    current_streak INTEGER DEFAULT 0,
    best_streak INTEGER DEFAULT 0,
    liked_ayahs TEXT, -- JSON: {surah_id: [ayah_ids]}
    total_surahs_read INTEGER DEFAULT 0,
    unique_surahs_read INTEGER DEFAULT 0,
    total_ayahs_read INTEGER DEFAULT 0,
    total_reading_minutes INTEGER DEFAULT 0,
    total_dhikr INTEGER DEFAULT 0,
    total_duas INTEGER DEFAULT 0,
    challenges_completed INTEGER DEFAULT 0,
    longest_streak INTEGER DEFAULT 0,
    last_activity_date INTEGER, -- Unix timestamp
    time_based_actions TEXT DEFAULT '{}', -- JSON
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

### 2. User Daily Progress Table (`user_daily_progress_table`)

Stores per-day user statistics for historical tracking.

```sql
CREATE TABLE user_daily_progress_table (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    day DATETIME NOT NULL, -- Normalized to midnight (00:00:00)
    total_hassanat INTEGER DEFAULT 0,
    daily_challenges_completed INTEGER DEFAULT 0,
    completed_challenges_ids TEXT, -- JSON: [challenge_ids]
    ayahs_read TEXT, -- JSON: {"surah_id": [ayah_ids]}
    surahs_read_ids TEXT, -- JSON: [surah_ids]
    surahs_listened_ids TEXT, -- JSON: [surah_ids]
    duas_and_azkar INTEGER DEFAULT 0,
    ahadith_read INTEGER DEFAULT 0,
    reading_time REAL DEFAULT 0.0,
    listening_minutes REAL DEFAULT 0.0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, day)
);
```

### 3. User Daily Challenges Table (`user_daily_challenges_table`)

Stores the daily challenges assigned to users.

```sql
CREATE TABLE user_daily_challenges_table (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    day DATETIME NOT NULL,
    challenge_id INTEGER NOT NULL,
    title_en TEXT NOT NULL,
    title_ar TEXT NOT NULL,
    description_en TEXT DEFAULT '',
    description_ar TEXT DEFAULT '',
    icon TEXT DEFAULT '📖',
    type TEXT NOT NULL, -- 'read_quran', 'dhikr', 'dua', 'prayer', etc.
    target INTEGER NOT NULL,
    progress INTEGER DEFAULT 0,
    reward INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, day, challenge_id)
);
```

### 4. Achievements Table (`achievements_table`)

Stores achievement definitions (loaded from `assets/data/achievements.json`).

```sql
CREATE TABLE achievements_table (
    id TEXT PRIMARY KEY,
    category TEXT NOT NULL,
    title TEXT NOT NULL,
    title_ar TEXT NOT NULL,
    description TEXT NOT NULL,
    description_ar TEXT NOT NULL,
    icon TEXT NOT NULL,
    condition_type TEXT NOT NULL,
    condition_value INTEGER NOT NULL,
    rarity TEXT NOT NULL,
    points INTEGER DEFAULT 0
);
```

### 5. Unlocked Achievements Table (`unlocked_achievements_table`)

Tracks which achievements a user has unlocked.

```sql
CREATE TABLE unlocked_achievements_table (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id TEXT NOT NULL,
    achievement_id TEXT NOT NULL,
    unlocked_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    celebrated INTEGER DEFAULT 0, -- Boolean: 0 or 1
    UNIQUE(user_id, achievement_id)
);
```

## Repository Interfaces & Implementations

### StatsRepository

**Interface:** `lib/core/dumb/stats/domain/repo/stats_repo.dart`

```dart
abstract class StatsRepository {
  Future<MonthlyStats> getMonthlyStats();
  Future<List<DailyStatPoint>> getLast7DaysStats();
  Future<List<WeeklyStatPoint>> getMonthlyWeeklyStats();
  Future<TodayStats> getStatsByDate(DateTime date);
}
```

**Implementation:** `lib/data/local/repos/local_stats_repo.dart`

### HomeRepository

**Interface:** `lib/core/dumb/home/data/repo/home_repo_abstract.dart`

```dart
abstract class HomeRepository {
  Future<UserDailyProgress> getTodayDailyProgress();
  Future<List<DailyChallengeView>> getTodayDailyChallenges();
  Future<List<DailyChallengeView>> refreshDailyChallenges();
  Future<void> updateDailyChallengeProgress({
    required int challengeId,
    required int newProgress,
  });
  Future<void> applyUserActivity({
    required String activityType,
    required Map<String, dynamic> payload,
  });
  Stream<UserDailyProgress> watchTodayProgress();
  Stream<List<DailyChallengeView>> watchTodayChallenges();
}
```

**Implementation:** `lib/data/local/repos/local_home_repo.dart`

### UserProgressRepository

**Interface:** `lib/core/user_progress/domain/user_progress_repo.dart`

```dart
abstract class UserProgressRepository {
  Future<UserProgress> getUserProgress();
  Future<void> applyUserActivity({
    required String activityType,
    required ActivityPayload payload,
  });
  Stream<UserProgress> watchUserProgress();
}
```

**Implementation:** `lib/data/local/repos/local_user_progress_repo.dart`

## SQL Query Equivalents for Supabase RPCs

### 1. `get_stats_by_date(p_day)` → `getStatsByDate(DateTime date)`

```dart
// In UserDailyProgressDao
Future<UserDailyProgressEntry?> getDailyProgress(String userId, DateTime day) {
  final date = _normalizedDate(day);
  return (select(userDailyProgressTable)
        ..where((t) => t.userId.equals(userId) & t.day.equals(date)))
      .getSingleOrNull();
}
```

**Equivalent SQL:**
```sql
SELECT * FROM user_daily_progress_table 
WHERE user_id = ? AND date(day) = date(?)
LIMIT 1;
```

### 2. `get_last_7_days_stats` → `getLast7DaysStats()`

```dart
// In UserDailyProgressDao
Future<List<UserDailyProgressEntry>> getLast7DaysStats(String userId) {
  final weekAgo = _normalizedDate(DateTime.now().subtract(const Duration(days: 6)));
  return (select(userDailyProgressTable)
        ..where((t) => t.userId.equals(userId) & t.day.isBiggerOrEqualValue(weekAgo))
        ..orderBy([(t) => OrderingTerm.asc(t.day)]))
      .get();
}
```

**Equivalent SQL:**
```sql
SELECT * FROM user_daily_progress_table 
WHERE user_id = ? AND day >= date('now', '-6 days')
ORDER BY day ASC;
```

### 3. `get_monthly_stats` → `getMonthlyStats()`

Aggregates data from both `user_progress_table` (cumulative) and `user_daily_progress_table` (monthly).

```dart
// In LocalStatsRepository.getMonthlyStats()
final progress = await _userProgressDao.getOrCreateProgress(_userId);
final dailyEntries = await _dailyProgressDao.getMonthlyStats(_userId, DateTime.now());

// Aggregate monthly data
for (final e in dailyEntries) {
  monthlyChallengesCompleted += e.dailyChallengesCompleted;
  monthlyChallengesIds.addAll(e.completedChallengesIds);
  monthlySurahsIds.addAll(e.surahsReadIds);
}
```

**Equivalent SQL:**
```sql
-- Get cumulative progress
SELECT * FROM user_progress_table WHERE user_id = ?;

-- Get this month's daily entries
SELECT * FROM user_daily_progress_table 
WHERE user_id = ? 
  AND day >= date('now', 'start of month')
  AND day <= date('now', 'start of month', '+1 month', '-1 day');
```

### 4. `get_monthly_weekly_stats` → `getMonthlyWeeklyStats()`

```dart
// In UserDailyProgressDao
Future<List<UserDailyProgressEntry>> getCurrentMonthStats(String userId) {
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, 1);
  final end = DateTime(now.year, now.month + 1, 0);
  return (select(userDailyProgressTable)
        ..where((t) => t.userId.equals(userId) & 
                       t.day.isBiggerOrEqualValue(start) & 
                       t.day.isSmallerOrEqualValue(end))
        ..orderBy([(t) => OrderingTerm.asc(t.day)]))
      .get();
}
```

**Equivalent SQL:**
```sql
SELECT * FROM user_daily_progress_table 
WHERE user_id = ? 
  AND day >= date('now', 'start of month')
  AND day <= date('now', 'start of month', '+1 month', '-1 day')
ORDER BY day ASC;
```

The repository then groups these entries by week:
```dart
// Group by week of month
final dayOfMonth = entry.day.day;
final weekIndex = ((dayOfMonth - 1) / 7).floor();
```

### 5. `get_today_stats` → `getTodayDailyProgress()`

```dart
// In UserDailyProgressDao
Future<UserDailyProgressEntry> getOrCreateTodayProgress(String userId) async {
  final today = _normalizedDate(DateTime.now());
  final existing = await getDailyProgress(userId, today);
  if (existing != null) return existing;

  // Create new entry for today
  await into(userDailyProgressTable).insert(
    UserDailyProgressTableCompanion.insert(
      userId: userId,
      day: today,
      // ... default values
    ),
  );
  return (await getDailyProgress(userId, today))!;
}
```

**Equivalent SQL:**
```sql
-- Check if today's entry exists
SELECT * FROM user_daily_progress_table 
WHERE user_id = ? AND date(day) = date('now')
LIMIT 1;

-- If not exists, insert
INSERT INTO user_daily_progress_table (user_id, day, total_hassanat, ...)
VALUES (?, date('now'), 0, ...);
```

### 6. `get_or_create_today_daily_challenges` → `getTodayDailyChallenges()`

```dart
// In LocalHomeRepository
Future<void> _ensureTodayChallenges() async {
  final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  final existing = await _challengesDao.getTodayChallenges(_userId);
  
  // Check for stale or old challenges
  final hasStaleData = existing.isNotEmpty && 
      existing.any((e) => e.day.year != today.year || 
                         e.day.month != today.month || 
                         e.day.day != today.day);
  
  if (hasStaleData || existing.isEmpty || existing.length < 6) {
    // Clear old challenges
    await _challengesDao.deleteAllUserChallenges(_userId);
    
    // Pick 6 random challenges from templates
    final random = math.Random();
    final templates = List.from(kDailyChallengesTemplates);
    templates.shuffle(random);
    final selectedTemplates = templates.take(6).toList();
    
    // Insert new challenges
    await _challengesDao.createChallenges(/* mapped companions */);
  }
}
```

**Equivalent SQL:**
```sql
-- Get today's challenges
SELECT * FROM user_daily_challenges_table 
WHERE user_id = ? AND date(day) = date('now');

-- If empty or stale, delete old
DELETE FROM user_daily_challenges_table WHERE user_id = ?;

-- Insert new challenges (6 random from templates)
INSERT INTO user_daily_challenges_table 
(user_id, day, challenge_id, title_en, title_ar, ...) VALUES (?, ?, ?, ?, ?, ...);
```

### 7. `apply_user_activity` → `applyUserActivity()`

This is the most complex RPC. It's implemented in `LocalUserProgressRepository`:

```dart
Future<void> applyUserActivity({
  required String activityType,
  required ActivityPayload payload,
}) async {
  switch (activityType) {
    case 'read_ayah':
      await _handleReadAyah(payload as ReadAyahPayload);
      break;
    case 'finish_surah':
      await _handleFinishSurah(payload as FinishSurahPayload);
      break;
    case 'zikr':
    case 'dhikr':
    case 'dua':
      await _handleDuasAndAzkar(payload as CountPayload);
      break;
    case 'reading_time':
      await _handleReadingTime(payload as ReadingTimePayload);
      break;
    case 'listening_time':
      await _handleListeningTime(payload as ListeningTimePayload);
      break;
  }
  // Auto-check achievements
  await _achievementEngine.autoCheckAchievements();
}
```

Each handler updates:
1. **Cumulative progress** (`user_progress_table`)
2. **Daily progress** (`user_daily_progress_table`)
3. **Related challenges** (`user_daily_challenges_table`)

### 8. `update_daily_challenge_progress` → `updateDailyChallengeProgress()`

```dart
// In UserDailyChallengesDao
Future<void> updateChallengeProgress(String userId, int challengeId, int progress) async {
  final today = _normalizedDate(DateTime.now());
  await (update(userDailyChallengesTable)
        ..where((t) => t.userId.equals(userId) & 
                       t.challengeId.equals(challengeId) & 
                       t.day.equals(today)))
      .write(UserDailyChallengesTableCompanion(
        progress: Value(progress),
        updatedAt: Value(DateTime.now()),
      ));
}
```

**Equivalent SQL:**
```sql
UPDATE user_daily_challenges_table 
SET progress = ?, updated_at = datetime('now')
WHERE user_id = ? AND challenge_id = ? AND date(day) = date('now');
```

## Data Flow

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│     Cubit       │────▶│   Repository    │────▶│      DAO        │
│  (Presentation) │     │   (Interface)   │     │   (Data Layer)  │
└─────────────────┘     └─────────────────┘     └─────────────────┘
                                                        │
                                                        ▼
                                                ┌─────────────────┐
                                                │  SQLite (Drift) │
                                                │   furqan.db     │
                                                └─────────────────┘
```

## Dependency Injection

User-specific dependencies are registered in `setupUserDependencies()`:

```dart
Future<void> setupUserDependencies(String userId) async {
  final db = sl<AppDatabase>();
  
  final userProgressDao = UserProgressDao(db);
  final dailyProgressDao = UserDailyProgressDao(db);
  final challengesDao = UserDailyChallengesDao(db);

  // User Progress Repository (LOCAL)
  sl.registerLazySingleton<UserProgressRepository>(
    () => LocalUserProgressRepository(
      userProgressDao, dailyProgressDao, challengesDao,
      sl<AchievementEngine>(), userId,
    ),
  );

  // Home Repository (LOCAL)
  sl.registerLazySingleton<HomeRepository>(
    () => LocalHomeRepository(dailyProgressDao, challengesDao, userId),
  );

  // Stats Repository (LOCAL)
  sl.registerLazySingleton<StatsRepository>(
    () => LocalStatsRepository(userProgressDao, dailyProgressDao, userId),
  );
}
```

## Migration from Supabase

The following Supabase files have been removed:

- `lib/core/dumb/home/domain/repo/home_repo_impl.dart` ❌
- `lib/core/dumb/stats/data/repo/stats_repo_impl.dart` ❌
- `lib/core/user_progress/data/user_progress_repo_impl.dart` ❌

Replaced with:

- `lib/data/local/repos/local_home_repo.dart` ✅
- `lib/data/local/repos/local_stats_repo.dart` ✅
- `lib/data/local/repos/local_user_progress_repo.dart` ✅

## File Structure

```
lib/data/local/
├── databases/
│   ├── app_data_base.dart           # Main Drift database
│   ├── app_data_base.g.dart         # Generated code
│   ├── converters/
│   │   └── json_converter.dart      # JSON type converters
│   ├── daos/
│   │   ├── user_progress_dao.dart
│   │   ├── user_daily_progress_dao.dart
│   │   ├── user_daily_challenges_dao.dart
│   │   └── *.g.dart                 # Generated DAO code
│   └── tables/
│       ├── user_progress_table.dart
│       ├── user_daily_progress_table.dart
│       ├── user_daily_challenges_table.dart
│       ├── achievements_table.dart
│       └── unlocked_achievements_table.dart
└── repos/
    ├── local_home_repo.dart
    ├── local_stats_repo.dart
    └── local_user_progress_repo.dart
```

## Regenerating Drift Code

After modifying tables or DAOs, run:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Empty State Behavior

All repositories return zeroed/empty models when no data exists:

- `MonthlyStats.empty()`
- `UserDailyProgress.empty()`
- `UserProgress.empty(userId)`
- `TodayStats(hassanat: 0, ...)`

No mock data is returned - only real user data or empty states.
