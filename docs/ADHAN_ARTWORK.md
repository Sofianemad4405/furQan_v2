# Adhan Notification Artwork

## Overview
Custom notification artwork designed for Adhan (prayer call) playback notifications in the FurQan app. The artwork matches the app's Islamic theme with emerald/teal/cyan color palette and glassy design style.

## Artwork Files

### **adhan_notification_artwork.png** (1024x1024)
- High-resolution version for maximum quality
- Optimized for modern Android devices
- File size: ~200-300 KB

### **adhan_notification_artwork_small.png** (512x512)
- Optimized version used in actual notifications
- Better performance with minimal quality loss
- File size: ~50-100 KB
- **This is the version used in the app**

## Design Features

1. **Gradient Background**
   - Diagonal gradient from emerald-600 (#059669) to cyan-600 (#0891B2)
   - Matches the app's Islamic color palette
   - Optimized for dark theme notifications

2. **Islamic Geometric Pattern**
   - Subtle 8-pointed star pattern overlay
   - 10% white opacity for elegance
   - Provides spiritual ambiance without being busy

3. **Ornamental Frame**
   - Double rounded-rectangle border with 20% opacity
   - Corner decorative elements
   - Adds sophistication and structure

4. **Central Design**
   - Large glassy circular badge at center
   - Contains the FurQan app logo
   - Outer glow effect for depth
   - Semi-transparent black background for contrast

5. **Arabic Text**
   - "الأذان" (Adhan) displayed at the bottom
   - 80% white opacity for readability
   - Text shadow for depth
   - Positioned with 15% bottom margin

## Color Palette

```python
EMERALD_600 = #059669
TEAL_500    = #14B8A6
CYAN_500    = #06B6D4
CYAN_600    = #0891B2
```

## Regenerating the Artwork

If you need to regenerate or customize the artwork:

### Requirements
```bash
pip install Pillow
```

### Run the Generator
```bash
cd scripts
python3 generate_adhan_artwork.py
```

### Customization Options

Edit `generate_adhan_artwork.py` to customize:

- **SIZE**: Change the output dimensions (default: 1024)
- **Color gradients**: Modify EMERALD_600, CYAN_600 for different colors
- **Pattern density**: Change `star_spacing` in `draw_islamic_pattern()`
- **Circle size**: Adjust `circle_radius` in `draw_central_design()`
- **Text**: Modify `arabic_text` variable or font size

### Example Customizations

**Different color scheme:**
```python
EMERALD_600 = (10, 100, 200)  # Blueish theme
CYAN_600 = (50, 150, 250)
```

**Larger central logo:**
```python
circle_radius = 220  # Increase from 180
logo_size = 320      # Increase from 280
```

**Different text:**
```python
arabic_text = "الصلاة"  # Change to "Prayer"
```

## Integration

The artwork is integrated into the notification system via:

**File**: `lib/core/services/notification_service.dart`

**Method**: `_loadAdhanArtwork()`
```dart
Future<ByteArrayAndroidBitmap?> _loadAdhanArtwork() async {
  final ByteData data = await rootBundle.load(
    'assets/images/adhan_notification_artwork_small.png',
  );
  final Uint8List bytes = data.buffer.asUint8List();
  return ByteArrayAndroidBitmap(bytes);
}
```

**Usage**: Applied to `AndroidNotificationDetails.largeIcon`

## Technical Details

- **Format**: PNG with RGB color mode
- **Optimization**: Quality 95 with optimize=True
- **Small version**: Downscaled using LANCZOS resampling
- **Performance**: Loaded once and cached by Flutter
- **Compatibility**: Works on Android API 21+ (Lollipop and above)

## Visual Hierarchy

1. Background gradient (base layer)
2. Islamic geometric pattern (subtle overlay)
3. Ornamental frame (border)
4. Central glassy circle with logo (focal point)
5. Arabic text label (bottom)

## Design Philosophy

**Calm & Spiritual**: Uses soft gradients and minimal elements to create a peaceful, Islamic ambiance suitable for prayer call notifications.

**Professional**: Polished glassy effects and ornamental details match modern Islamic app design standards.

**Recognizable**: Central logo placement ensures users immediately identify the notification as coming from FurQan.

**Dark-Optimized**: White elements and emerald/cyan colors work beautifully on dark notification backgrounds.

## Notes

- The Python script attempts to find Arabic fonts automatically. If not found, it uses a default font (text may not render correctly).
- For best results on Linux: Install `fonts-noto-arabic` package
- Logo must exist at `assets/images/logo.png` for the script to include it
- The artwork is displayed as the large icon in Android notifications, appearing on the right side of the notification

## Future Enhancements

Potential improvements:

- Animated gradient version for supported devices
- Different artworks for different prayer times
- Seasonal variants (Ramadan, Eid, etc.)
- Localized text versions (English "Adhan" option)
- Integration with user theme preferences
