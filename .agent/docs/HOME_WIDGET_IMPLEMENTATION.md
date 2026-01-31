# Furqan Home Widget Implementation Guide

This document explains how the Android Home Screen Widgets for the Furqan app are implemented, covering the architecture, data flow, adaptive layout system, and stability features.

---

## 📋 Overview

The Furqan App provides two premium, adaptive home screen widgets:

1.  **Prayer Times Widget**:
    - Displays all 5 daily prayers (Fajr, Dhuhr, Asr, Maghrib, Isha).
    - Highlighted "Next Prayer" with visual emphasis.
    - App Branding: App logo and name integrated.
    - Spiritual Motif: Mosque icon for a more respectful design.
    - User stats (streak, daily progress) shown conditionally based on size.

2.  **Daily Challenges Widget**:
    - Previews the 3 daily challenges for the day.
    - Shows real-time progress for each challenge (e.g., 5/10).
    - Visual status: Pending vs. Completed icons.
    - Motivational footer text that updates based on progress.

Both widgets are:

- **Adaptive**: Responds to different widget sizes and orientations.
- **Stable**: Survives app kills, device reboots, and updates.
- **Lightweight**: Zero network calls or DB queries; uses cached sync data.

---

## 🏗️ Architecture

### Shared Components

| Component           | Location                                     | Purpose                                                |
| :------------------ | :------------------------------------------- | :----------------------------------------------------- |
| `WidgetSyncService` | `lib/core/services/widget_sync_service.dart` | Saves data to SharedPreferences and triggers updates.  |
| `WidgetSyncManager` | `lib/core/services/widget_sync_manager.dart` | Observes Bloc/Cubit states and orchestrates data sync. |

### Prayer Widget Files

| Component                 | Location                                                  |
| :------------------------ | :-------------------------------------------------------- |
| `FurqanWidgetProvider.kt` | `android/app/src/main/kotlin/.../FurqanWidgetProvider.kt` |
| `furqan_widget.xml`       | `android/app/src/main/res/layout/furqan_widget.xml`       |
| `furqan_widget_info.xml`  | `android/app/src/main/res/xml/furqan_widget_info.xml`     |

### Challenges Widget Files

| Component                     | Location                                                      |
| :---------------------------- | :------------------------------------------------------------ |
| `ChallengesWidgetProvider.kt` | `android/app/src/main/kotlin/.../ChallengesWidgetProvider.kt` |
| `challenges_widget.xml`       | `android/app/src/main/res/layout/challenges_widget.xml`       |
| `challenges_widget_info.xml`  | `android/app/src/main/res/xml/challenges_widget_info.xml`     |

---

## � Data Flow

The widgets rely on a "Synchronizer" pattern where the Flutter app pushes state updates to the native layer.

1.  **Observing State**: `WidgetSyncManager` initializes subscriptions to `PrayerTimesCubit`, `UserProgressCubit`, and `HomeCubit`.
2.  **Calculating Logic**: It determines the next prayer or counts completed challenges.
3.  **Persisting Data**: Data is saved into a specific SharedPreferences bucket (`HomeWidgetPreferences`) with keys used by the `home_widget` plugin.
4.  **Notifying Native**: The native `AppWidgetProvider`'s `onUpdate` is triggered, which reads the shared values and applies them to `RemoteViews`.

---

## 🎨 Adaptive Layout System

Custom adaptive logic is implemented in the `onAppWidgetOptionsChanged` method of each Kotlin provider.

### Prayer Widget Resizing Logic:

- **Height < 90dp**: Hides the top branding/next-prayer card.
- **Width < 200dp**: Hides the mosque icon.
- **Height < 130dp**: Hides the stats footer.

### Challenges Widget Resizing Logic:

- **Height < 120dp**: Hides the motivational footer text.

---

## 🌟 Visual Hierarchy and Design

### Typography & Colors

- **Primary Color**: Emerald Green (`#34D399`) for highlighting and progress.
- **Background**: Slate Dark (`#0F172A`) with rounded corners (24dp).
- **Secondary Text**: Dimmed white (`80% opacity`) for labels.

### Spiritual Elements

- A vector-based **Mosque Icon** (`ic_mosque.xml`) provides a spiritual atmosphere.
- Progress indicators use a "badge" style background to look premium.

---

## 🛡️ Technical Stability

### survival Across Reboots

The widgets are registered as `receivers` in `AndroidManifest.xml` with the context-aware `BOOT_COMPLETED` action indirectly handled by the OS for widgets.

### Type-Safe SharedPreferences

Since Flutter and Native communicate via basic types, the Kotlin side uses robust getters with fallbacks:

```kotlin
private fun getNumberValue(prefs: SharedPreferences, flutterKey: String, fallbackKey: String, default: Int): Int {
    // Handles Long, Double, Int, and String conversions to ensure no crash
}
```

### Fallback UI

A `try-catch` block wraps the entire `updateWidget` call. If any layout or data error occurs, `RemoteViews` are reset to a clean default state instead of crashing or showing "Error loading widget".

---

## 🔧 Installation & Refreshing

### Manual Re-build

When modifying the layout XML or adding a new receiver, a full `flutter build apk` is required.

### Data Refresh

Data is synced:

- Every time the app is opened/closed.
- When prayer times are fetched.
- When a challenge progress is updated in-app.
