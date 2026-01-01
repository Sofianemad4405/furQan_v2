---
description:
---

# Shareable Verse Card Feature - Implementation Plan

## Overview

This feature allows users to share Quranic verses as beautifully designed Islamic-themed images. When a user taps the share icon on a verse card during reading, a bottom sheet appears with a preview of the shareable card and a "Share as Image" button.

---

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         USER INTERACTION                             │
│                                                                      │
│   Reading Session Screen                                             │
│   └── AyahCard (existing widget)                                     │
│       └── Share Icon (GestureDetector)                               │
│           └── _showShareSheet() → Opens Bottom Sheet                 │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         SHARE BOTTOM SHEET                           │
│                                                                      │
│   Container (modal)                                                  │
│   ├── Handle Bar                                                     │
│   ├── "Share Verse" Title                                            │
│   ├── ShareableVerseCard (preview)                                   │
│   │   └── RepaintBoundary (key: _shareCardKey)                       │
│   │       └── Islamic-styled card layout                             │
│   └── "Share as Image" Button                                        │
│       └── VerseShareUtils.shareVerse()                               │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────┐
│                         IMAGE CAPTURE & SHARE                        │
│                                                                      │
│   VerseShareUtils.shareVerse()                                       │
│   ├── 1. Find RenderRepaintBoundary from GlobalKey                   │
│   ├── 2. Capture widget as ui.Image (3x pixel ratio)                 │
│   ├── 3. Convert to PNG bytes                                        │
│   ├── 4. Save to temp directory                                      │
│   └── 5. Share via SharePlus API                                     │
│                                                                      │
└─────────────────────────────────────────────────────────────────────┘
```

---

## Files Modified / Created

### 1. NEW: `shareable_verse_card.dart`

**Location:** `/lib/core/dumb/reading/presentation/widgets/shareable_verse_card.dart`

**Purpose:** Contains the shareable card widget and sharing utility class.

**Components:**

- `IslamicPatternPainter` - CustomPainter for background geometric patterns
- `ShareableVerseCard` - The beautiful Islamic-themed card widget
- `VerseShareUtils` - Static utility class for capturing and sharing

### 2. MODIFIED: `ayah_card.dart`

**Location:** `/lib/core/dumb/reading/presentation/widgets/ayah_card.dart`

**Changes Made:**

- Added import for `shareable_verse_card.dart`
- Added `_shareCardKey` GlobalKey for widget capture
- Added `_showShareSheet()` method
- Wrapped share icon in `GestureDetector` with `onTap` handler

### 3. ADDED DEPENDENCY: `share_plus`

**Location:** `pubspec.yaml`

**Command Used:**

```bash
flutter pub add share_plus
```

---

## Detailed Implementation Steps

### Step 1: Add share_plus dependency

```bash
cd /home/sofiii/furQan_v2
flutter pub add share_plus
```

### Step 2: Create ShareableVerseCard Widget

The widget structure:

```dart
ShareableVerseCard
├── RepaintBoundary (with GlobalKey)
│   └── Container (gradient background + border)
│       └── Stack
│           ├── CustomPaint (IslamicPatternPainter)  // Background patterns
│           └── Column (main content)
│               ├── _buildOrnament()         // Top decorative line
│               ├── Content Block Container
│               │   ├── Header (Surah name + Verse number)
│               │   ├── Arabic Text
│               │   └── Translation (if available)
│               ├── _buildOrnament()         // Bottom decorative line
│               └── Branding ("FurQan")
```

### Step 3: Create IslamicPatternPainter

This CustomPainter draws decorative Islamic geometric patterns:

- **8-pointed stars** - Classic Islamic motif placed at corners and edges
- **Geometric circles** - Concentric circles with radial lines
- **Arabesque curves** - Corner embellishments

### Step 4: Create VerseShareUtils

```dart
class VerseShareUtils {
  static Future<void> shareVerse({...}) async {
    // 1. Get RenderRepaintBoundary from GlobalKey
    final boundary = repaintBoundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;

    // 2. Capture as high-resolution image (3x for quality)
    final ui.Image image = await boundary.toImage(pixelRatio: 3.0);

    // 3. Convert to PNG bytes
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final Uint8List pngBytes = byteData.buffer.asUint8List();

    // 4. Save to temporary directory
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(pngBytes);

    // 5. Share using SharePlus
    await SharePlus.instance.share(ShareParams(
      files: [XFile(file.path)],
      text: shareText,
      subject: 'Quran Verse - FurQan App',
    ));
  }
}
```

### Step 5: Integrate into AyahCard

**a) Add GlobalKey for capture:**

```dart
class _AyahCardState extends State<AyahCard> {
  final GlobalKey _shareCardKey = GlobalKey();
  // ...
}
```

**b) Add share sheet method:**

```dart
void _showShareSheet(BuildContext context, dynamic surah, dynamic verse) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetContext) {
      return Container(
        // Modal content with ShareableVerseCard
      );
    },
  );
}
```

**c) Make share icon tappable:**

```dart
GestureDetector(
  onTap: () => _showShareSheet(context, surah, verse),
  child: Icon(Icons.share_outlined, ...),
)
```

---

## Data Flow

```
1. User taps share icon on AyahCard
   │
   ▼
2. _showShareSheet() called with (context, surah, verse)
   │
   ▼
3. Bottom sheet opens with ShareableVerseCard
   - verse.text (Arabic)
   - verse.translation (English)
   - surah.name
   - verse.verseNumber (0 for Basmala)
   │
   ▼
4. User taps "Share as Image" button
   │
   ▼
5. VerseShareUtils.shareVerse() called
   │
   ├── a. RepaintBoundary captured via GlobalKey
   ├── b. Rendered to 3x resolution PNG
   ├── c. Saved to temp directory
   └── d. System share sheet opens
   │
   ▼
6. User selects share target (WhatsApp, Instagram, etc.)
```

---

## Key Design Decisions

### 1. RepaintBoundary for Widget Capture

We use `RepaintBoundary` wrapped around the card with a `GlobalKey`. This creates a separate render layer that can be captured as an image without affecting the rest of the widget tree.

### 2. 3x Pixel Ratio

Capturing at 3x pixel ratio ensures high-quality images suitable for social media sharing, especially on high-DPI screens.

### 3. Temporary File Storage

Images are saved to the app's temp directory (`getTemporaryDirectory()`), which is automatically cleaned by the system. No manual cleanup needed.

### 4. Basmala Detection

When `verse.verseNumber == 0`, it's the Basmala. The card displays "بِسْمِ اللَّهِ" instead of a verse number.

### 5. Islamic Geometric Patterns

Custom-painted patterns include:

- 8-pointed stars (Rub el Hizb-inspired)
- Concentric geometric circles
- Corner arabesque curves

---

## Design Elements

### Color Palette

| Element           | Color        | Hex                      |
| ----------------- | ------------ | ------------------------ |
| Background Dark   | Dark Teal    | `#0A2E2E`                |
| Background Medium | Deep Teal    | `#0F3D3E`                |
| Background Light  | Medium Teal  | `#134E4E`                |
| Gold Accents      | Islamic Gold | `#D4AF37`                |
| Text Primary      | White        | `#FFFFFF`                |
| Text Secondary    | White 85%    | `rgba(255,255,255,0.85)` |

### Typography

- **Arabic Text:** Amiri font, 22px, height 1.7
- **Header:** Amiri font, 13px, gold color
- **Translation:** System italic, 12px, height 1.5
- **Branding:** System font, 10px, letter-spacing 2

### Dimensions

- **Card Width:** 340px (compact)
- **Padding:** 20px
- **Border Radius:** 20px
- **Border:** 1.5px gold with 40% opacity

---

## Error Handling

```dart
try {
  await VerseShareUtils.shareVerse(...);
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Error sharing: $e'),
      backgroundColor: Colors.red,
    ),
  );
}
```

---

## Testing Checklist

- [ ] Share icon is tappable on verse card
- [ ] Bottom sheet opens with card preview
- [ ] Card displays correct surah name
- [ ] Card displays correct verse number (Arabic numerals)
- [ ] Arabic text is properly right-to-left
- [ ] Translation shows (if available)
- [ ] Basmala displays correctly for verse 0
- [ ] "Share as Image" button triggers share
- [ ] System share sheet appears
- [ ] Shared image is high quality
- [ ] Islamic patterns visible in background
- [ ] Works on both light and dark themes (card is always dark teal)

---

## Future Enhancements

1. **Multiple Card Styles** - Allow users to choose from different Islamic patterns/colors
2. **Custom Text Size** - Let users adjust font size before sharing
3. **Include Audio QR** - Add QR code linking to verse recitation
4. **Multiple Verse Selection** - Share a range of verses as one image
5. **Story Format** - 9:16 aspect ratio option for Instagram Stories
