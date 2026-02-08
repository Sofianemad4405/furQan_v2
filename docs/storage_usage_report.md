# FurQan App - Storage Usage Report

## App Size

### APK/Bundle Components

- **Flutter Framework**: ~15-20 MB (core Flutter engine, Dart runtime)
- **Application Code**: ~5-8 MB (compiled Dart code, business logic)
- **Assets**: ~25-35 MB
  - **Quran Text Data**: ~8-10 MB (114 surahs, 6236 ayahs in JSON/SQLite)
  - **Fonts**: ~3-5 MB (Amiri, Outfit, Arabic fonts)
  - **Translations**: ~1-2 MB (English, Arabic localization files)
  - **Topics/Azkar Data**: ~2-3 MB (JSON files for topics, adhkar, duaas)
  - **Audio Metadata**: ~1 MB (reciter info, tafsir metadata)
  - **Images/Icons**: ~2-3 MB (app icons, illustrations, backgrounds)
- **Native Libraries**: ~5-10 MB (platform-specific code, plugins)

**Total App Size**: ~50-70 MB (varies by platform and build configuration)

---

## Data

### What is Stored

Data represents **permanent user-generated content** that persists across app sessions and should **never** be automatically deleted.

#### SQLite Databases (`/data/data/com.furqan.app/databases/`)

1. **`app_database.db`** (~15-25 MB, grows with usage)
   - **User Progress**: Reading sessions, ayahs read, surahs completed, Hassanat earned
   - **Daily Progress**: Daily stats, challenges, streaks
   - **Bookmarks**: Liked ayahs with surah/ayah numbers
   - **User Profile**: Name, preferences, settings
   - **Prayer Times Cache**: Calculated prayer times for current location

2. **`quran_search.db`** (~12-15 MB, static)
   - **Normalized Ayah Text**: Indexed for fast search ($O(\log n)$ prefix, $O(n)$ substring)
   - **Surah Metadata**: Names, revelation types, verse counts

#### SharedPreferences (`/data/data/com.furqan.app/shared_prefs/`)

- **`FlutterSharedPreferences.xml`** (~5-10 KB)
  - Theme preference (light/dark)
  - Language selection (ar/en)
  - Font size settings
  - Notification preferences
  - Last known location (lat/long)
  - Iqama delay settings

### When Data is Saved

- **User Progress**: After each ayah read, surah completed, challenge finished
- **Bookmarks**: Immediately when user likes/unlikes an ayah
- **Settings**: Immediately on change
- **Prayer Times**: Daily at midnight or when location changes
- **Profile**: On user edit

### Data Lifecycle

- **Permanent**: Never auto-deleted
- **User Control**: Can be cleared via "Clear Data" in app settings (destructive)
- **Backup**: Should be backed up if cloud sync is implemented

---

## Cache

### What is Stored

Cache represents **temporary, regenerable content** used to improve performance. Safe to delete; will be re-downloaded/regenerated on demand.

#### Audio Files (`/data/data/com.furqan.app/cache/audio/`)

- **Recitation Audio**: ~2-5 MB per surah (MP3, 128kbps)
  - Downloaded on-demand when user plays a surah
  - Cached to avoid re-downloading
  - **Total**: Can grow to 500+ MB if all surahs are downloaded
- **Tafsir Audio**: ~10-30 MB per surah (MP3)
  - Downloaded when user listens to tafsir
  - **Total**: Can grow to 1-2 GB if all tafsir is downloaded

#### Image Cache (`/data/data/com.furqan.app/cache/images/`)

- **Shareable Verse Cards**: ~200-500 KB per generated image
  - Created when user shares an ayah as image
  - Temporary; deleted after share or on cache clear
  - **Total**: ~5-20 MB (limited to last 20-30 images)

#### Network Cache (`/data/data/com.furqan_v2/cache/http/`)

- **API Responses**: ~1-5 MB
  - Cached API responses (transliterations, translations)
  - Expires after 7 days or on version update

### When Cache is Used

- **Audio**: On first playback, reused on subsequent plays
- **Images**: On share action, deleted after 24 hours
- **Network**: On API call, reused within expiry window

### Cache Lifecycle

- **Temporary**: Auto-deleted based on LRU (Least Recently Used) policy
- **Size Limits**:
  - Audio cache: 1 GB max
  - Image cache: 50 MB max
  - Network cache: 10 MB max
- **Expiry**:
  - Images: 24 hours
  - Network: 7 days
  - Audio: Never (until manually cleared or size limit reached)

---

## File Classification

### Permanent Files (Never Auto-Delete)

- ✅ `app_database.db` - User progress, bookmarks, profile
- ✅ `quran_search.db` - Search index
- ✅ `FlutterSharedPreferences.xml` - Settings
- ✅ App assets (bundled with APK)

### Temporary Files (Safe to Delete)

- 🗑️ `/cache/audio/*` - Downloaded recitations
- 🗑️ `/cache/images/*` - Shareable verse cards
- 🗑️ `/cache/http/*` - API response cache
- 🗑️ `/cache/libCachedImageData` - Cached network images

---

## When It's Safe to Clear Cache

### ✅ Always Safe

- **User Action**: Via "Clear Cache" in Android Settings → Apps → FurQan → Storage
- **Low Storage**: When device storage is critically low
- **After App Update**: Old cache may be incompatible
- **Performance Issues**: If app feels sluggish or unresponsive

### ⚠️ Consequences of Clearing Cache

- **Audio re-download**: Recitations will need to be downloaded again (uses data)
- **Slower first load**: API responses will be fetched again
- **No data loss**: User progress, bookmarks, settings remain intact

### ❌ Never Clear Data (Unless Intentional)

- Clearing "Data" (not cache) will:
  - ❌ Delete all user progress
  - ❌ Delete all bookmarks
  - ❌ Reset all settings
  - ❌ Require re-onboarding

---

## Recommendations to Reduce Storage Usage

### For Users

1. **Clear Audio Cache Regularly**
   - Go to Settings → Storage → Clear Audio Cache
   - Removes downloaded recitations (~500 MB potential savings)

2. **Stream Instead of Download**
   - Use streaming mode for recitations (if implemented)
   - Only download frequently-listened surahs

3. **Limit Downloaded Content**
   - Download only favorite reciters
   - Delete old tafsir audio after listening

4. **Clear App Cache Monthly**
   - Android Settings → Apps → FurQan → Storage → Clear Cache
   - Safe and recommended

### For Developers

1. **Implement Selective Download**
   - Allow users to choose which surahs to download
   - Add "Download All" vs "Stream" toggle

2. **Optimize Audio Compression**
   - Use 64kbps for recitations (vs current 128kbps) = 50% size reduction
   - Use Opus codec instead of MP3 = 30% size reduction

3. **Implement Cache Size Limits**
   - Auto-delete oldest audio files when cache exceeds 500 MB
   - Prompt user: "Audio cache is 500 MB. Delete old files?"

4. **Lazy Load Assets**
   - Don't bundle all topics/azkar in APK
   - Download on first use, cache locally

5. **Image Optimization**
   - Compress shareable verse cards (JPEG 80% quality vs PNG)
   - Use WebP format = 25-35% smaller than PNG

6. **Database Optimization**
   - Run `VACUUM` on SQLite monthly to reclaim space
   - Archive old daily progress (>90 days) to separate table

---

## Storage Breakdown Summary

| Category       | Size               | Type      | Safe to Clear? |
| -------------- | ------------------ | --------- | -------------- |
| App Size       | 50-70 MB           | Permanent | ❌ No          |
| User Data (DB) | 15-25 MB           | Permanent | ❌ No          |
| Settings       | 5-10 KB            | Permanent | ❌ No          |
| Audio Cache    | 0-1 GB             | Temporary | ✅ Yes         |
| Image Cache    | 5-50 MB            | Temporary | ✅ Yes         |
| Network Cache  | 1-10 MB            | Temporary | ✅ Yes         |
| **Total**      | **70 MB - 1.2 GB** | Mixed     | Partial        |

**Minimum Storage**: ~70 MB (fresh install, no cache)  
**Typical Usage**: ~200-400 MB (moderate audio downloads)  
**Maximum**: ~1.2 GB (all surahs + tafsir downloaded)
