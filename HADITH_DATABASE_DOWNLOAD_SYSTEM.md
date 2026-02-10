# Hadith Database Download System

## Overview

The Hadith database (118 MB) is no longer bundled in the APK/AAB to reduce app size. Instead, it's downloaded from GitHub Releases on first app launch.

## Size Reduction

- **Previous bundle size:** 153 MB
- **Current bundle size:** 130 MB  
- **Size reduction:** 23 MB (15%)
- **Hadith database:** 118 MB (now downloaded on demand)

## Implementation

### 1. Download Service
**File:** `lib/core/services/hadith_download_service.dart`

- Downloads database from GitHub Releases
- Provides progress callbacks (0.0 to 1.0)
- Handles errors and connection issues
- User-friendly error messages
- Automatic cleanup on failure

**Download URL:**
```
https://github.com/Sofianemad4405/furQan_ahadith/releases/download/v1/hadith.db
```

### 2. Modified Database Initialization
**File:** `lib/features/hadith/data/database/hadith_database.dart`

- Removed asset copying logic
- Now checks if database exists locally
- Throws error if database missing (triggers download)

**File:** `lib/features/hadith/data/services/hadith_init_service.dart`

- Checks if database already downloaded
- Downloads if missing
- Shows progress during download
- Handles download failures

### 3. First-Time Setup Screen
**File:** `lib/features/setup/presentation/screens/first_time_setup_screen.dart`

**Features:**
- Download progress bar (0-100%)
- Download status messages
- Error handling with user-friendly messages
- Retry button on failure
- Visual error indicators

**Error States:**
- Connection timeout
- Network unavailable  
- Server errors
- Download interruption

## User Experience

### First Launch (No Database)
1. App shows setup screen
2. "Downloading Hadith Database..." message
3. Progress bar shows download progress
4. On completion: "Setup Complete" → Main app

### First Launch (Download Failed)
1. Error message displayed
2. "Download Failed" with reason
3. "Retry" button to restart download
4. User can retry until successful

### Subsequent Launches
- Database already exists locally
- Instant initialization (no download)
- App works offline

## Technical Details

### Storage Location
Database saved to: `{app_documents_directory}/databases/hadith.db`

### Download Specifications
- **File size:** 118 MB
- **Timeout:** 5 minutes
- **Connection timeout:** 30 seconds
- **Protocol:** HTTPS
- **Retry:** Manual (user-triggered)

### Error Handling
```dart
// Automatic cleanup on failure
try {
  await downloadDatabase();
} catch (e) {
  // Delete partial download
  await deleteDatabase();
  // Show retry option
}
```

### Offline Support
- Database downloaded once
- Stored permanently in app storage
- No internet required after download
- Database persists across app updates

## Testing

### Test Download Flow
1. Clean app data
2. Launch app
3. Verify download starts automatically
4. Check progress updates
5. Verify database works after download

### Test Error Handling
1. Turn off internet
2. Launch app
3. Verify error message appears
4. Tap "Retry"
5. Turn on internet
6. Verify retry works

### Test Offline Mode
1. Download database successfully
2. Turn off internet
3. Close and reopen app
4. Verify Hadith features work offline

## File Changes

### Created
- `lib/core/services/hadith_download_service.dart`

### Modified
- `lib/features/hadith/data/database/hadith_database.dart`
- `lib/features/hadith/data/services/hadith_init_service.dart`
- `lib/features/setup/presentation/screens/first_time_setup_screen.dart`

### Removed
- `assets/quran/db/hadith.db` (118 MB)

## Future Enhancements

### Possible Improvements
1. **Background download** - Download while showing splash screen
2. **Pause/Resume** - Support pausing large downloads
3. **WiFi-only option** - Only download on WiFi
4. **Version checking** - Update database when new version available
5. **Compression** - Compress during download, decompress after

### Version Management
To update the database:
1. Upload new `hadith.db` to GitHub Releases
2. Update version tag (v1 → v2)
3. Update URL in `hadith_download_service.dart`
4. App will download new version on next clean install

## Benefits

✅ **Reduced APK size** - 23 MB smaller bundle  
✅ **Faster updates** - Database updates without app update  
✅ **Offline support** - Works without internet after download  
✅ **User control** - Retry on failure  
✅ **Better UX** - Progress feedback during download  
✅ **Error resilience** - Graceful failure handling  

## Requirements

- Internet connection on first launch
- ~118 MB storage space
- User must complete download before using Hadith features
