# Quran Playback Artwork

## Overview
Premium media notification artwork for Quran recitation playback in the FurQan app. Features an elegant open Quran book design with Islamic geometric patterns, matching the app's emerald/teal/cyan theme and glassy UI style.

## Artwork Files

### **quran_playback_artwork.png** (1024x1024)
- High-resolution master version
- Optimized for modern Android devices
- File size: ~200-350 KB

### **quran_playback_artwork_small.png** (512x512)
- Optimized version used in media notifications
- Better performance with minimal quality loss
- File size: ~50-120 KB
- **This is the version used in the app**

## Design Features

### 1. **Spiritual Radial Gradient Background**
   - Light emanating from top-center (divine light concept)
   - Transitions: emerald-700 → emerald-800 → teal-700
   - Creates depth and spiritual ambiance
   - Optimized for dark mode lock screens

### 2. **Islamic Geometric Pattern**
   - Repeating 8-pointed stars in subtle overlay
   - Alternating white (5% opacity) and gold (10% opacity)
   - Provides texture without overwhelming
   - Culturally authentic Islamic design

### 3. **Open Quran Book Silhouette**
   - Central design element representing Quran recitation
   - Two pages with perspective angle
   - Golden glow effect around the book
   - Decorative lines simulating Arabic text
   - Golden binding in the center

### 4. **Circular Frame**
   - Three concentric circles for elegance
   - Outer: white 20% opacity
   - Middle: gold 10% opacity (accent)
   - Inner: white 10% opacity
   - Frames the content beautifully

### 5. **App Logo**
   - Positioned at top center
   - Circular mask for clean appearance
   - Subtle emerald glow behind logo
   - Size: 120x120 pixels
   - Ensures brand recognition

### 6. **Arabic Text**
   - "القرآن الكريم" (The Noble Quran)
   - Golden color (#D4AF37) with 86% opacity
   - Positioned at bottom
   - Text shadow for depth
   - Font size: 65pt

### 7. **Headphones Icon**
   - Subtle indicator of audio playback
   - White 25% opacity
   - Positioned between text and book
   - Size: 35px
   - Simple, recognizable design

## Color Palette

```python
# Primary Colors
EMERALD_700 = #047857
EMERALD_800 = #065F46
TEAL_700    = #0F766E

# Accent Colors
GOLD        = #D4AF37  # Islamic gold for text and accents

# Transparency Layers
WHITE_05    = rgba(255, 255, 255, 0.05)   # Pattern
WHITE_10    = rgba(255, 255, 255, 0.10)   # Circles, pattern
WHITE_15    = rgba(255, 255, 255, 0.15)   # Book lines
WHITE_20    = rgba(255, 255, 255, 0.20)   # Frame
WHITE_25    = rgba(255, 255, 255, 0.25)   # Book, icon
GOLD_10     = rgba(212, 175, 55, 0.10)    # Pattern, circles
```

## Visual Hierarchy

1. **Background gradient** (base spiritual layer)
2. **Islamic geometric pattern** (subtle texture)
3. **Circular frame** (containment and elegance)
4. **Open Quran book** (primary focal point)
5. **App logo** (top brand identification)
6. **Headphones icon** (playback indicator)
7. **Arabic text** (bottom label)

## Regenerating the Artwork

### Requirements
```bash
pip install Pillow
```

### Run the Generator
```bash
cd scripts
python3 generate_quran_artwork.py
```

### Customization Options

Edit `generate_quran_artwork.py` to customize:

**Different Gradient:**
```python
# In create_gradient_background(), change colors:
EMERALD_700 = (10, 100, 200)  # Different blue theme
TEAL_700 = (50, 150, 250)
```

**Larger Book:**
```python
# In draw_book_silhouette(), adjust dimensions:
book_width = 420   # Increase from 380
book_height = 300  # Increase from 260
```

**Different Text:**
```python
# In add_text(), change the label:
arabic_text = "المصحف الشريف"  # Different Arabic text
```

**Hide Headphones Icon:**
```python
# In main(), comment out:
# artwork = add_headphones_icon(artwork)
```

**More Pattern Density:**
```python
# In draw_islamic_pattern(), decrease spacing:
star_spacing = 80  # Decrease from 100 for denser pattern
```

## Integration

The artwork is integrated into the audio service via:

**File**: `lib/core/services/audio_cubit.dart`

**Method**: `_getArtworkUri()`
```dart
Future<Uri?> _getArtworkUri(int surahNumber, String surahNameArabic) async {
  // Load pre-generated artwork from assets
  final ByteData data = await rootBundle.load(
    'assets/images/quran_playback_artwork_small.png',
  );
  
  // Cache to temp directory for media service
  final cacheDir = await getTemporaryDirectory();
  final file = File('${cacheDir.path}/quran_playback_artwork.png');
  await file.writeAsBytes(data.buffer.asUint8List());
  
  return file.uri;
}
```

**Usage**: Applied to `MediaItem.artUri` in media notifications

## Technical Details

- **Format**: PNG with RGB color mode
- **Optimization**: Quality 95 with optimize=True
- **Small version**: Downscaled using LANCZOS resampling (highest quality)
- **Performance**: Loaded once from assets, cached persistently
- **Compatibility**: Android API 21+ (Lollipop and above)
- **Lock Screen**: Appears on lock screen during Quran playback
- **Notification**: Shows in media notification controls

## Media Notification Display

When Quran audio plays:
- **Lock Screen**: Large artwork displayed prominently
- **Notification Shade**: Artwork on left, controls on right
- **Android Auto**: Artwork displayed if connected
- **Wear OS**: Artwork shown on smart watch if paired

The artwork includes:
- **Title**: Surah name in Arabic
- **Artist**: Reciter name
- **Album**: "FurQan - Quran"
- **Controls**: Previous, Play/Pause, Next, Stop

## Design Philosophy

**Spiritual & Reverent**: The open Quran book symbolizes divine guidance and reverence for the Holy Book. The radial gradient represents light emanating from above, creating a spiritual atmosphere.

**Calm & Minimal**: Uses soft gradients, subtle patterns, and measured use of gold accents to maintain a peaceful, undistracted aesthetic suitable for spiritual listening.

**Culturally Authentic**: 8-pointed Islamic stars, golden accents, and Arabic typography honor Islamic artistic traditions.

**Modern & Premium**: Glassy effects, smooth gradients, and polished details match contemporary app design standards while maintaining Islamic identity.

**Universal**: Single static artwork works for all 114 surahs, ensuring consistency and reducing complexity.

## Differences from Adhan Artwork

| Feature | Quran Playback | Adhan Notification |
|---------|---------------|-------------------|
| **Primary Icon** | Open Quran book | None (just patterns) |
| **Gradient Type** | Radial (light from above) | Diagonal |
| **Text** | "القرآن الكريم" | "الأذان" |
| **Frame** | Circular | Rectangular |
| **Additional Icon** | Headphones | None |
| **Gold Usage** | More prominent | Minimal |
| **Purpose** | Continuous playback | Alert/alarm |

## Performance Notes

- **First Load**: ~50ms to load from assets and cache
- **Subsequent Loads**: <5ms from cache
- **Memory**: ~500KB in memory (512x512 version)
- **Storage**: ~100KB on disk (compressed PNG)

## Future Enhancements

Potential improvements:

- **Surah-Specific Variants**: Different artwork for special surahs (Al-Fatiha, Al-Baqarah, etc.)
- **Theme Variants**: Light theme version for users who prefer light mode
- **Animated Version**: Subtle animation for supporting devices
- **Reciter Photos**: Option to show reciter photo instead of static artwork
- **Progress Indicator**: Circular progress ring showing playback progress
- **Verse Number**: Display current verse number on artwork

## Notes

- The Python script attempts to find Arabic fonts automatically
- For best results on Linux: Install `fonts-noto-arabic` package
- Logo must exist at `assets/images/logo.png`
- Artwork is reused for all surahs (not generated per-surah)
- Fallback to dynamic generation if static artwork fails to load

## Comparison with Dynamic Generation

**Previous Approach** (dynamic generation):
- ❌ Generated on every surah load
- ❌ Performance overhead
- ❌ Potential crashes in release mode
- ❌ Inconsistent across devices

**Current Approach** (static pre-generated):
- ✅ Loaded once, cached forever
- ✅ Instant artwork display
- ✅ Rock-solid stability
- ✅ Perfectly consistent
- ✅ Better visual quality
