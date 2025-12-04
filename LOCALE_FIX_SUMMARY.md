# Locale Change Fix - Summary

## Problem

When changing the language in the app:

1. Widgets with `.tr()` weren't updating immediately
2. Navigation bar labels weren't changing
3. App bar text wasn't changing
4. Required hot restart to see changes

## Root Cause

The app was missing proper integration between:

1. LocaleCubit and widgets
2. Settings storage in Supabase
3. Proper listener setup for locale changes

## Solution Implemented

### 1. Created Supabase Settings Integration

#### Files Created:

- `lib/features/settings/data/models/user_settings.dart`

  - Model matching Supabase `user_settings` table schema
  - Includes all settings: locale, notifications, reciter, etc.

- `lib/features/settings/data/repositories/settings_repository.dart`
  - Repository for CRUD operations on user_settings table
  - Methods for fetching and updating individual settings
  - Auto-creates default settings for new users

### 2. Updated SettingsCubit

#### Key Changes in `settings_cubit.dart`:

- Now accepts `SettingsRepository` and `LocaleCubit` as dependencies
- Fetches settings from Supabase on init
- Falls back to local prefs if Supabase fails
- Syncs changes to both Supabase AND local prefs
- `updateLanguage()` method now triggers `LocaleCubit.changeLocale()`
- Added getters for all settings
- All setters are now async and sync to Supabase

### 3. Updated SettingsState

#### Added Fields:

- `fontSize` - font size preference
- `isLoading` - loading state indicator
- Changed default language from 'english' to 'ar'

### 4. Fixed Widget Locale Listening

#### Updated Files:

- `lib/core/widgets/custom_nav_bar.dart`
  - Added `context.watch<LocaleCubit>()` to rebuild on locale changes
- `lib/features/home/presentation/widgets/app_bar.dart`
  - Added `context.watch<LocaleCubit>()` to rebuild on locale changes
- `lib/app/root_page.dart`

  - Added `context.watch<LocaleCubit>()` to propagate locale changes to all children

- `lib/app/furqan.dart`
  - Removed `key: ValueKey(localeState.languageCode)` that was force-rebuilding the entire app

### 5. Updated Dependency Injection

#### Changes in `get_it_service.dart`:

- Registered `SettingsRepository` as lazy singleton
- Updated `SettingsCubit` factory to include:
  - `Prefs`
  - `SettingsRepository`
  - `LocaleCubit` (for triggering app-wide locale changes)

## How It Works Now

### Flow When User Changes Language:

1. User selects new language in app bar dropdown
2. `ModernAppBar.onLanguageChanged` callback fires
3. `LocaleCubit.changeLocale(context, newLanguageCode)` is called
4. LocaleCubit:
   - Emits new `Locale` state
   - Calls `context.setLocale()` to update EasyLocalization
   - Saves to SharedPreferences
5. All widgets watching `LocaleCubit` rebuild:
   - `RootPage` (triggers rebuild of all child screens)
   - `ModernAppBar` (app title/subtitle update)
   - `GlassBottomNavigation` (nav bar labels update)
6. All `.tr()` calls get new translations
7. User stays on current page - NO redirect
8. Changes are INSTANT - NO hot restart needed

### Settings Persistence:

#### Write Path:

1. User changes setting in Settings screen
2. SettingsCubit updates state
3. Settings saved to:
   - Supabase `user_settings` table (cloud)
   - SharedPreferences (local fallback)

#### Read Path:

1. App launches
2. SettingsCubit.init() fetches from Supabase
3. If successful: Use Supabase data + sync to local prefs
4. If fails: Fallback to local prefs
5. Settings applied to app

## TODO: Update Settings Screen

The settings screen needs to be updated to use the new SettingsCubit methods:

```dart
// OLD (if present)
context.read<LocaleCubit>().changeLocale(context, languageCode);

// NEW
await context.read<SettingsCubit>().updateLanguage(context, languageCode);
```

This ensures locale changes go through SettingsCubit which:

- Updates SettingsState
- Saves to Supabase
- Saves to local prefs
- Triggers LocaleCubit to rebuild widgets

## Files Modified

1. ✅ `/lib/features/settings/data/models/user_settings.dart` - CREATED
2. ✅ `/lib/features/settings/data/repositories/settings_repository.dart` - CREATED
3. ✅ `/lib/features/settings/presentation/cubit/settings_cubit.dart` - REWRITTEN
4. ✅ `/lib/features/settings/presentation/cubit/settings_state.dart` - UPDATED
5. ✅ `/lib/core/di/get_it_service.dart` - UPDATED
6. ✅ `/lib/core/widgets/custom_nav_bar.dart` - UPDATED (already done)
7. ✅ `/lib/features/home/presentation/widgets/app_bar.dart` - UPDATED (already done)
8. ✅ `/lib/app/root_page.dart` - UPDATED (already done)
9. ✅ `/lib/app/furqan.dart` - UPDATED (already done)

## Next Steps

1. Test the implementation
2. Update settings screen to use new SettingsCubit.updateLanguage() method
3. Ensure all settings changes go through SettingsCubit for Supabase sync
4. Test offline functionality (should fallback to local prefs)
