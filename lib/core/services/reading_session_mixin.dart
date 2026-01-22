import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:furqan/core/services/reading_session_service.dart';

/// Mixin to simplify integration with ReadingSessionService in reading widgets.
/// 
/// Usage:
/// ```dart
/// class _MyReadingScreenState extends State<MyReadingScreen> 
///     with ReadingSessionMixin {
///   
///   @override
///   void initState() {
///     super.initState();
///     startReadingSession(surahNumber: widget.surahNumber, mode: ReadingMode.page);
///   }
///   
///   @override
///   void dispose() {
///     endReadingSession();
///     super.dispose();
///   }
///   
///   void _onPageChanged(int page) {
///     reportPageChange(page);
///   }
/// }
/// ```
mixin ReadingSessionMixin<T extends StatefulWidget> on State<T> {
  Timer? _scrollDebounceTimer;
  
  /// Start a reading session
  void startReadingSession({
    required int surahNumber,
    required ReadingMode mode,
  }) {
    ReadingSessionService.instance.startSession(
      surahNumber: surahNumber,
      mode: mode,
    );
  }

  /// End the current reading session
  Future<void> endReadingSession() async {
    _scrollDebounceTimer?.cancel();
    await ReadingSessionService.instance.endSession();
  }

  /// Switch reading mode (e.g., from page to scroll)
  void switchReadingMode(ReadingMode newMode) {
    ReadingSessionService.instance.switchMode(newMode);
  }

  /// Report a page change (for page mode)
  void reportPageChange(int pageIndex) {
    ReadingSessionService.instance.reportPageViewed(pageIndex);
  }

  /// Report an ayah is visible
  /// Returns true if this is a NEW ayah (first time in session)
  bool reportAyahVisible(int surahNumber, int ayahNumber) {
    return ReadingSessionService.instance.reportAyahVisible(
      surahNumber,
      ayahNumber,
    );
  }

  /// Report scroll activity (debounced)
  /// Call this from scroll listeners
  void reportScrollActivity() {
    // Debounce to avoid flooding with events
    _scrollDebounceTimer?.cancel();
    _scrollDebounceTimer = Timer(const Duration(milliseconds: 100), () {
      ReadingSessionService.instance.reportScrollActivity();
    });
  }

  /// Get current session stats (for UI display if needed)
  ReadingSessionState? get currentSessionState {
    return ReadingSessionService.instance.currentSession;
  }
}

/// A widget wrapper that automatically manages reading session lifecycle.
/// 
/// Use this to wrap your reading screen for automatic session management:
/// ```dart
/// ReadingSessionScope(
///   surahNumber: 1,
///   mode: ReadingMode.page,
///   child: MyReadingScreen(),
/// )
/// ```
class ReadingSessionScope extends StatefulWidget {
  final int surahNumber;
  final ReadingMode mode;
  final Widget child;

  const ReadingSessionScope({
    super.key,
    required this.surahNumber,
    required this.mode,
    required this.child,
  });

  @override
  State<ReadingSessionScope> createState() => _ReadingSessionScopeState();
}

class _ReadingSessionScopeState extends State<ReadingSessionScope> {
  @override
  void initState() {
    super.initState();
    ReadingSessionService.instance.startSession(
      surahNumber: widget.surahNumber,
      mode: widget.mode,
    );
  }

  @override
  void dispose() {
    ReadingSessionService.instance.endSession();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
