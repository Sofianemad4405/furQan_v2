---
description: How to make background animations toggle sync immediately across the app
---

# Background Animation Toggle - Real-Time Sync

## Problem

When the user toggled the "Background Animations" switch in Settings, the change was not immediately visible. The user had to navigate to a new page for the animation to start/stop.

## Root Cause

The `AnimatedBackground` widget was reading the animation preference value only once during build. It had no way to know when the preference changed.

```dart
// OLD: Only reads once
class AnimatedBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final animationsEnabled = sl<Prefs>().animationsEnabled; // Read once!
    // ...
  }
}
```

## Solution: ValueNotifier Pattern

### Step 1: Add ValueNotifier to Prefs (`lib/core/services/prefs.dart`)

```dart
import 'package:flutter/foundation.dart';

class Prefs {
  // Static notifier that broadcasts animation state changes
  static final ValueNotifier<bool> animationsNotifier = ValueNotifier<bool>(true);

  Future<void> saveAnimationsEnabled(bool value) async {
    await _prefs.setBool('animations_enabled', value);
    animationsNotifier.value = value; // Notify listeners immediately!
  }

  bool get animationsEnabled => _prefs.getBool('animations_enabled') ?? true;

  /// Initialize on app startup
  void initAnimationsNotifier() {
    animationsNotifier.value = animationsEnabled;
  }
}
```

### Step 2: Update AnimatedBackground (`lib/core/bgs/bgs.dart`)

Convert from `StatelessWidget` to `StatefulWidget` and listen to the notifier:

```dart
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground> {
  late bool _animationsEnabled;

  @override
  void initState() {
    super.initState();
    _animationsEnabled = Prefs.animationsNotifier.value;
    Prefs.animationsNotifier.addListener(_onAnimationToggle);
  }

  @override
  void dispose() {
    Prefs.animationsNotifier.removeListener(_onAnimationToggle);
    super.dispose();
  }

  void _onAnimationToggle() {
    if (mounted) {
      setState(() {
        _animationsEnabled = Prefs.animationsNotifier.value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedSwitcher(
      key: ValueKey('$isDark-$_animationsEnabled'),
      duration: const Duration(milliseconds: 300),
      child: isDark
          ? _ShootingStars(key: ValueKey(_animationsEnabled), animate: _animationsEnabled)
          : _FloatingParticles(key: ValueKey(_animationsEnabled), animate: _animationsEnabled),
    );
  }
}
```

### Step 3: Handle Dynamic Start/Stop in Animation Widgets

Add `didUpdateWidget` to start/stop animations when the `animate` prop changes:

```dart
class _ShootingStarsState extends State<_ShootingStars> {
  // ... existing code ...

  @override
  void didUpdateWidget(_ShootingStars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate != oldWidget.animate) {
      if (widget.animate) {
        _startAnimation();
      } else {
        _controller?.stop();
        _controller?.dispose();
        _controller = null;
      }
    }
  }
}
```

### Step 4: Initialize on App Startup (`lib/main.dart`)

```dart
Future<void> main() async {
  // ... other initialization ...

  await setupLocator();

  // Initialize animation notifier with stored preference value
  sl<Prefs>().initAnimationsNotifier();

  runApp(/* ... */);
}
```

## How It Works

1. **User toggles switch** → `saveAnimationsEnabled(value)` is called
2. **Prefs updates** → Both SharedPreferences AND `animationsNotifier.value` are updated
3. **Notifier fires** → All `AnimatedBackground` widgets listening receive the update
4. **setState called** → Widgets rebuild with new animation state
5. **didUpdateWidget** → Animation controllers start/stop immediately

## Key Benefits

- ✅ Instant sync across all screens
- ✅ No need to navigate away and back
- ✅ Memory efficient (animation controller disposed when disabled)
- ✅ Persists across app restarts
