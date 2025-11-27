# Data Integrity Issue - Fix Summary

## Problem Statement
When logging in with different accounts, users were seeing data from other accounts. This is a **critical security and data integrity issue**.

## Root Causes

### 1. **Real-time Subscription Not Filtering by User ID** ⚠️ CRITICAL
**Location:** `lib/core/supabase/real_time_subsctiption.dart`

**Issue:** The real-time subscription was listening to ALL changes in the `user_progress` table without filtering by `user_id`.

```dart
// BEFORE (WRONG) ❌
.channel('public:user_progress')
.onPostgresChanges(
  event: PostgresChangeEvent.update,
  schema: 'public',
  table: 'user_progress',
  callback: (payload) {
    final data = payload.newRecord;
    onUpdate(data);
  },
)
```

**Problem:** When User A updated their progress, ALL connected users (including User B, User C, etc.) received User A's data through the real-time subscription, causing their UI to display wrong data!

**Fix:**
```dart
// AFTER (CORRECT) ✅
.channel('user_progress:$userId')  // Unique channel per user
.onPostgresChanges(
  event: PostgresChangeEvent.update,
  schema: 'public',
  table: 'user_progress',
  filter: PostgresChangeFilter(  // Filter by user_id
    type: PostgresChangeFilterType.eq,
    column: 'user_id',
    value: userId,
  ),
  callback: (payload) {
    final data = payload.newRecord;
    onUpdate(data);
  },
)
```

### 2. **Singleton Cubits with Stale User Data** ⚠️ CRITICAL
**Location:** `lib/core/di/get_it_service.dart`

**Issue:** User-specific cubits (`UserProgressCubit`, `StatsCubit`, `SettingsCubit`) were registered as **lazy singletons**, meaning they were created once and reused across different login sessions.

**Timeline of the bug:**
1. User A logs in → `UserProgressCubit` is created with `userId = "user-a-id"`
2. User A logs out
3. User B logs in → Same `UserProgressCubit` instance is reused, but it still has `userId = "user-a-id"` cached
4. User B sees User A's data!

**Fix:**
```dart
// BEFORE (WRONG) ❌
sl.registerLazySingleton<UserProgressCubit>(
  () => UserProgressCubit(sl<UserDataController>(), sl<Prefs>()),
);
sl.registerLazySingleton<StatsCubit>(
  () => StatsCubit(sl<UserDataController>(), sl<Prefs>()),
);
sl.registerLazySingleton<SettingsCubit>(
  () => SettingsCubit(sl<Prefs>()),
);

// AFTER (CORRECT) ✅
sl.registerFactory<UserProgressCubit>(  // Factory creates fresh instances
  () => UserProgressCubit(sl<UserDataController>(), sl<Prefs>()),
);
sl.registerFactory<StatsCubit>(
  () => StatsCubit(sl<UserDataController>(), sl<Prefs>()),
);
sl.registerFactory<SettingsCubit>(
  () => SettingsCubit(sl<Prefs>()),
);
```

### 3. **Global Cubit Providers in main.dart**
**Location:** `lib/main.dart`

**Issue:** User-specific cubits were provided globally at app startup in `main.dart`, before any user logged in.

**Fix:** Moved user-specific cubit providers from `main.dart` to `RootPage`, which is only displayed when a user is logged in. This ensures:
- Fresh cubit instances are created when `RootPage` is built
- Old cubit instances are automatically disposed when `RootPage` is disposed (on logout)

```dart
// In main.dart - REMOVED user-specific cubits
MultiBlocProvider(
  providers: [
    BlocProvider(create: (context) => sl<ThemeCubit>()..init()),
    BlocProvider(create: (context) => sl<ReadingCubit>()),
    BlocProvider(create: (context) => sl<AuthCubit>()),
    BlocProvider(create: (context) => sl<AdhkarCubit>()),
    BlocProvider(create: (context) => sl<PrayerTimesCubit>()),
    // ❌ Removed: UserProgressCubit, StatsCubit, SettingsCubit
  ],
  child: Furqan(isLoggedIn: isLoggedIn),
)

// In RootPage - ADDED user-specific cubits
MultiBlocProvider(
  providers: [
    BlocProvider(create: (context) => sl<UserProgressCubit>()..init()),
    BlocProvider(create: (context) => sl<StatsCubit>()..init()),
    BlocProvider(create: (context) => sl<SettingsCubit>()),
  ],
  child: Stack(...),
)
```

## Summary of Changes

| File | Change | Reason |
|------|--------|--------|
| `real_time_subsctiption.dart` | Added `userId` parameter and PostgreSQL filter | Ensure each user only receives their own real-time updates |
| `user_progress_cubit.dart` | Updated `initRealtime()` to pass `userId` | Provide user ID to the subscription |
| `get_it_service.dart` | Changed from `registerLazySingleton` to `registerFactory` | Create fresh cubit instances for each user session |
| `main.dart` | Removed user-specific cubit providers | Prevent global singleton creation |
| `root_page.dart` | Added `MultiBlocProvider` with user-specific cubits | Provide fresh cubits per user session |

## Testing Checklist

To verify the fix works:

1. ✅ Log in with User A
2. ✅ Navigate through the app and update some progress
3. ✅ Log out
4. ✅ Log in with User B
5. ✅ Verify User B sees ONLY their own data, not User A's data
6. ✅ (Optional) Have both users logged in on different devices simultaneously
7. ✅ Update progress on User A's device
8. ✅ Verify User B's device does NOT receive User A's updates

## Impact

**Security:** 🔴 Critical - Users could see other users' private data
**Data Integrity:** 🔴 Critical - User progress and stats were being corrupted
**User Experience:** 🔴 Critical - Users would lose trust in the app

This fix ensures complete data isolation between user accounts.
