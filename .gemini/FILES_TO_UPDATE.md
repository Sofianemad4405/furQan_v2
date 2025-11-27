# Files That Need Updates

## Files Accessing Removed UserProgress Fields

### 1. Profile Image Access
These files access `userProgress.profileImage` which no longer exists:

- `lib/features/settings/presentation/screens/settings_screen.dart` (lines 111, 204)
- `lib/features/home/presentation/widgets/home_header.dart` (line 47)

**Action Needed**: Update these to use `UserMetadata` instead

### 2. User Name/Email/Bio Access
Search for files accessing:
- `userProgress.userName`
- `userProgress.email`
- `userProgress.bio`

**Action Needed**: Update these to use `UserMetadata` instead

### 3. Settings Access
Search for files accessing:
- `userProgress.showTranslation`
- `userProgress.fontSize`
- `userProgress.arabicFont`
- `userProgress.selectedReciterId`
- `userProgress.autoPlay`
- `userProgress.notificationsPrayer`
- `userProgress.notificationsReading`
- `userProgress.notificationsChallenges`

**Action Needed**: Update these to use `UserSettings` instead

## Recommended Approach

1. **Create Services First**:
   ```dart
   // lib/features/user_data/services/user_metadata_service.dart
   // lib/features/user_data/services/user_settings_service.dart
   ```

2. **Create Cubits**:
   ```dart
   // lib/features/user_data/cubit/user_metadata_cubit.dart
   // lib/features/user_data/cubit/user_settings_cubit.dart
   ```

3. **Update UI Components**:
   - Replace `BlocBuilder<UserProgressCubit, UserProgressState>` with appropriate cubit for metadata/settings
   - Or use `MultiBlocBuilder` if you need both progress and metadata/settings

## Quick Fix for Immediate Compilation

If you need the app to compile immediately, you can:

1. Add temporary getters to `UserProgress` that return null/default values
2. Or comment out the problematic UI sections
3. Or update the UI to use `prefs` directly as a temporary measure

However, the proper solution is to implement the separate services and cubits as outlined above.
