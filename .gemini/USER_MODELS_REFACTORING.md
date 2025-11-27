# User Models Refactoring Summary

## Overview
Refactored the user data models to match the new Supabase database schema with separate tables for user progress, user metadata, and user settings.

## Changes Made

### 1. Created/Updated Models with JSON Serialization

#### `UserProgress` (`lib/core/models/main_models/user_progress.dart`)
- **Uses**: `@JsonSerializable` with custom parsers for complex types
- **Fields**:
  - `userId` (String)
  - Progress tracking: `totalHassanat`, `surahsRead`, `readingMinutes`, `duasRecited`, `zikrCount`, `ayahsRead`
  - Streaks: `currentStreak`, `bestStreak`
  - Collections: `surahsReadIds`, `dailyChallenges`, `weeklyHassanat`, `likedAyahs`
  - Timestamps: `createdAt`, `updatedAt`
- **Removed**: All user metadata fields (profileImage, userName, email, bio) and settings fields (showTranslation, fontSize, arabicFont, selectedReciterId, autoPlay, notifications)
- **Generated**: `user_progress.g.dart`

#### `UserMetadata` (`lib/core/models/main_models/user_metadata.dart`)
- **Uses**: `@JsonSerializable`
- **Fields**:
  - `userId` (String)
  - `userName` (String)
  - `email` (String)
  - `bio` (String?)
  - `profileImage` (String?)
  - `createdAt`, `updatedAt` (DateTime)
- **Includes**: `copyWith` method for immutability
- **Generated**: `user_metadata.g.dart`

#### `UserSettings` (`lib/core/models/main_models/user_settings.dart`)
- **Uses**: `@JsonSerializable`
- **Fields**:
  - `userId` (int) - matches Supabase INT type
  - `autoPlay` (bool)
  - `notificationsPrayer`, `notificationsReading`, `notificationsChallenges` (bool)
  - `fontSize` (String)
  - `defaultReciterId` (String)
  - `translationLanguage` (String)
- **Includes**: `copyWith` method and default values
- **Generated**: `user_settings.g.dart`

### 2. Updated UserProgressCubit

#### Modified Methods:
- `_getUpdatedUserProgress`: Removed all references to metadata and settings fields
- `updateProfileInfo`: Added TODO comments - should use UserMetadataService
- `uploadProfileImage`: Added TODO comments - should use UserMetadataService
- `toggleShowTranslation`, `updateFontSize`, `updateArabicFont`, `updateReciter`, `toggleAutoPlay`, `updateNotifications`: Added TODO comments - should use UserSettingsService

#### Fixed Imports:
- Updated all imports from `package:furqan/features/user_data/models/user_progress.dart` to `package:furqan/core/models/main_models/user_progress.dart`
- Fixed `VerseModel` import path

### 3. Database Schema Alignment

The models now match these Supabase tables:

```sql
-- user_progress table (existing, with removed columns)
-- Removed: profile_image, user_name, email, bio, show_translation, font_size, 
--          arabic_font, selected_reciter_id, auto_play, notifications_*

-- user_metadata table (new)
CREATE TABLE user_metadata (
  user_id VARCHAR PRIMARY KEY,
  user_name VARCHAR,
  email VARCHAR,
  bio TEXT,
  profile_image VARCHAR,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

-- user_settings table (new)
CREATE TABLE user_settings (
  user_id INT UNIQUE,
  auto_play BOOLEAN,
  notifications_prayer BOOLEAN,
  notifications_reading BOOLEAN,
  notifications_challenges BOOLEAN,
  font_size VARCHAR(50),
  default_reciter_id VARCHAR(100),
  translation_language VARCHAR(100),
  FOREIGN KEY (user_id) REFERENCES users(id)
);
```

## Next Steps (TODO)

1. **Create UserMetadataService**:
   - Handle CRUD operations for user_metadata table
   - Manage profile image uploads
   - Update user profile information

2. **Create UserSettingsService**:
   - Handle CRUD operations for user_settings table
   - Manage all user preferences and settings

3. **Create Corresponding Cubits**:
   - `UserMetadataCubit` for managing user metadata state
   - `UserSettingsCubit` for managing user settings state

4. **Update UI Components**:
   - Update components that access `userProgress.profileImage`, `userProgress.userName`, etc.
   - Connect to new UserMetadata and UserSettings cubits

5. **Database Migration**:
   - Migrate existing data from user_progress to user_metadata and user_settings tables
   - Remove old columns from user_progress table

## Files Modified

- `lib/core/models/main_models/user_progress.dart`
- `lib/core/models/main_models/user_metadata.dart`
- `lib/core/models/main_models/user_settings.dart`
- `lib/core/models/main_models/main_models.dart` (new barrel file)
- `lib/features/home/presentation/cubit/user_progress_cubit.dart`
- All files importing `user_progress.dart` (import paths updated)

## Generated Files

- `lib/core/models/main_models/user_progress.g.dart`
- `lib/core/models/main_models/user_metadata.g.dart`
- `lib/core/models/main_models/user_settings.g.dart`
