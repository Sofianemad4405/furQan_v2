import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/user_progress/domain/user_progress_repo.dart';

/// Configuration for reading session tracking
class ReadingSessionConfig {
  /// Minimum time on a page before it counts as "read" (prevents accidental flips)
  static const Duration minDwellTime = Duration(seconds: 2);

  /// Idle timeout - stop counting time after this period of inactivity
  static const Duration idleTimeout = Duration(seconds: 30);

  /// How often to persist progress to database (debounce)
  static const Duration persistInterval = Duration(seconds: 10);

  /// Minimum time delta to persist (avoid micro-updates)
  static const Duration minPersistDelta = Duration(seconds: 5);
}

/// Represents a unique ayah identifier
class AyahId {
  final int surahNumber;
  final int ayahNumber;

  const AyahId(this.surahNumber, this.ayahNumber);

  String get key => '$surahNumber:$ayahNumber';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AyahId &&
          surahNumber == other.surahNumber &&
          ayahNumber == other.ayahNumber;

  @override
  int get hashCode => surahNumber.hashCode ^ ayahNumber.hashCode;

  @override
  String toString() => key;
}

/// Reading mode determines how we track activity
enum ReadingMode {
  page, // Page-by-page flipping
  scroll, // Continuous scrolling
}

/// State of a reading session - survives widget rebuilds
class ReadingSessionState {
  final String sessionId;
  final int surahNumber;
  final Set<AyahId> visitedAyahs = {};
  final Set<int> visitedPages = {};
  DateTime? _activityStartTime;
  Duration _accumulatedTime = Duration.zero;
  Duration _lastPersistedTime = Duration.zero;
  int _lastPersistedAyahCount = 0;
  bool _isActive = false;
  ReadingMode mode;

  ReadingSessionState({
    required this.sessionId,
    required this.surahNumber,
    required this.mode,
  });

  /// Total reading time accumulated in this session
  Duration get accumulatedTime => _accumulatedTime;

  /// Number of unique ayahs read in this session
  int get uniqueAyahsRead => visitedAyahs.length;

  /// Whether the user is currently actively reading
  bool get isActive => _isActive;

  /// Time that hasn't been persisted yet
  Duration get unpersisted => _accumulatedTime - _lastPersistedTime;

  /// Ayahs that haven't been persisted yet
  int get unpersistedAyahCount => visitedAyahs.length - _lastPersistedAyahCount;
}

/// Service that manages reading session tracking
///
/// This service is the SINGLE SOURCE OF TRUTH for reading progress.
/// UI widgets emit events to this service, which:
/// 1. Tracks unique ayahs read (no duplicates)
/// 2. Tracks reading time (only during active reading)
/// 3. Persists progress to database (debounced)
/// 4. Handles app lifecycle (pause on background)
class ReadingSessionService with WidgetsBindingObserver {
  static ReadingSessionService? _instance;
  static ReadingSessionService get instance {
    _instance ??= ReadingSessionService._();
    return _instance!;
  }

  ReadingSessionService._() {
    WidgetsBinding.instance.addObserver(this);
  }

  ReadingSessionState? _currentSession;
  Timer? _idleTimer;
  Timer? _persistTimer;
  Timer? _timeAccumulationTimer;

  /// Get current session state (null if no active session)
  ReadingSessionState? get currentSession => _currentSession;

  /// Start a new reading session
  ///
  /// Call this when entering a reading screen (Mushaf or scroll view)
  void startSession({required int surahNumber, required ReadingMode mode}) {
    // End any existing session first
    if (_currentSession != null) {
      endSession();
    }

    final sessionId = '${surahNumber}_${DateTime.now().millisecondsSinceEpoch}';
    _currentSession = ReadingSessionState(
      sessionId: sessionId,
      surahNumber: surahNumber,
      mode: mode,
    );

    log('📖 Reading session started: $sessionId (mode: ${mode.name})');
  }

  /// Switch reading mode without losing progress
  void switchMode(ReadingMode newMode) {
    if (_currentSession == null) return;

    // Pause current tracking
    _pauseTimeTracking();

    // Update mode
    _currentSession!.mode = newMode;

    log('📖 Reading mode switched to: ${newMode.name}');
  }

  /// Report that a page was viewed (for page mode)
  ///
  /// Call this when PageView.onPageChanged fires
  void reportPageViewed(int pageIndex) {
    if (_currentSession == null) return;

    // Check if this is a new page (user interaction)
    final isNewPage = !_currentSession!.visitedPages.contains(pageIndex);

    if (isNewPage) {
      // Pause previous page tracking
      _pauseTimeTracking();

      // Mark page as visited
      _currentSession!.visitedPages.add(pageIndex);

      // Start tracking time for new page after minimum dwell time
      _startTimeTrackingWithDelay();

      log(
        '📖 Page $pageIndex viewed (total: ${_currentSession!.visitedPages.length})',
      );
    } else {
      // Returning to a previously visited page - still counts as activity
      _resetIdleTimer();
    }
  }

  /// Report that an ayah is visible on screen
  ///
  /// Call this when an ayah becomes visible (in either mode)
  /// Returns true if this is a NEW ayah (first time in session)
  bool reportAyahVisible(int surahNumber, int ayahNumber) {
    if (_currentSession == null) return false;

    // Skip basmala (verse 0)
    if (ayahNumber == 0) return false;

    final ayahId = AyahId(surahNumber, ayahNumber);

    // Check if already visited in this session
    if (_currentSession!.visitedAyahs.contains(ayahId)) {
      // Still counts as activity for time tracking
      _resetIdleTimer();
      return false;
    }

    // New ayah - add to visited set
    _currentSession!.visitedAyahs.add(ayahId);

    // Reset idle timer (user is active)
    _resetIdleTimer();

    // Ensure time tracking is active
    if (!_currentSession!._isActive) {
      _startTimeTracking();
    }

    log(
      '📖 Ayah $surahNumber:$ayahNumber read (total: ${_currentSession!.uniqueAyahsRead})',
    );

    // Schedule persistence if needed
    _schedulePersistence();

    return true;
  }

  /// Report scroll activity (for scroll mode)
  ///
  /// Call this on scroll events (debounced in UI)
  void reportScrollActivity() {
    if (_currentSession == null) return;
    if (_currentSession!.mode != ReadingMode.scroll) return;

    // Reset idle timer
    _resetIdleTimer();

    // Ensure time tracking is active
    if (!_currentSession!._isActive) {
      _startTimeTracking();
    }
  }

  /// End the current reading session and persist final state
  Future<void> endSession() async {
    if (_currentSession == null) return;

    // Stop all timers
    _pauseTimeTracking();
    _idleTimer?.cancel();
    _persistTimer?.cancel();
    _timeAccumulationTimer?.cancel();

    // Persist final state
    await _persistProgress(force: true);

    log(
      '📖 Reading session ended. Total time: ${_currentSession!.accumulatedTime.inSeconds}s, Ayahs: ${_currentSession!.uniqueAyahsRead}',
    );

    _currentSession = null;
  }

  /// Start tracking reading time
  void _startTimeTracking() {
    if (_currentSession == null) return;
    if (_currentSession!._isActive) return;

    _currentSession!._isActive = true;
    _currentSession!._activityStartTime = DateTime.now();

    // Start accumulation timer (ticks every second)
    _timeAccumulationTimer?.cancel();
    _timeAccumulationTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _accumulateTime(),
    );

    _resetIdleTimer();

    log('📖 Time tracking started');
  }

  /// Start time tracking after minimum dwell time (for page mode)
  void _startTimeTrackingWithDelay() {
    Timer(ReadingSessionConfig.minDwellTime, () {
      if (_currentSession != null) {
        _startTimeTracking();
      }
    });
  }

  /// Pause time tracking
  void _pauseTimeTracking() {
    if (_currentSession == null) return;
    if (!_currentSession!._isActive) return;

    // Accumulate any remaining time
    _accumulateTime();

    _currentSession!._isActive = false;
    _currentSession!._activityStartTime = null;
    _timeAccumulationTimer?.cancel();

    log(
      '📖 Time tracking paused. Total: ${_currentSession!.accumulatedTime.inSeconds}s',
    );
  }

  /// Accumulate elapsed time since last accumulation
  void _accumulateTime() {
    if (_currentSession == null) return;
    if (!_currentSession!._isActive) return;
    if (_currentSession!._activityStartTime == null) return;

    final now = DateTime.now();
    final elapsed = now.difference(_currentSession!._activityStartTime!);

    _currentSession!._accumulatedTime += elapsed;
    _currentSession!._activityStartTime = now;
  }

  /// Reset the idle timer
  void _resetIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(ReadingSessionConfig.idleTimeout, () {
      log('📖 Idle timeout - pausing time tracking');
      _pauseTimeTracking();
    });
  }

  /// Schedule persistence (debounced)
  void _schedulePersistence() {
    if (_persistTimer?.isActive == true) return;

    _persistTimer = Timer(ReadingSessionConfig.persistInterval, () {
      _persistProgress();
    });
  }

  /// Persist progress to database
  Future<void> _persistProgress({bool force = false}) async {
    if (_currentSession == null) return;

    // Check if there's enough delta to persist
    if (!force) {
      if (_currentSession!.unpersisted < ReadingSessionConfig.minPersistDelta &&
          _currentSession!.unpersistedAyahCount == 0) {
        return;
      }
    }

    try {
      final repo = sl<UserProgressRepository>();

      // Calculate deltas (what's new since last persist)
      final timeDelta = _currentSession!.unpersisted;

      if (timeDelta.inSeconds > 0) {
        // Persist reading time to database (convert to minutes)
        final minutes = timeDelta.inSeconds / 60.0;
        await repo.incrementReadingTime(minutes);

        // Update last persisted markers
        _currentSession!._lastPersistedTime = _currentSession!._accumulatedTime;
        _currentSession!._lastPersistedAyahCount =
            _currentSession!.visitedAyahs.length;

        log(
          '📖 Progress persisted: +${timeDelta.inSeconds}s (${minutes.toStringAsFixed(2)} min)',
        );
      }
    } catch (e) {
      log('📖 Error persisting progress: $e');
    }
  }

  /// Handle app lifecycle changes
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        // App going to background - pause tracking and persist
        _pauseTimeTracking();
        _persistProgress(force: true);
        log('📖 App backgrounded - progress saved');
        break;
      case AppLifecycleState.resumed:
        // App returning to foreground - resume if session exists
        if (_currentSession != null) {
          _startTimeTracking();
          log('📖 App resumed - tracking restarted');
        }
        break;
    }
  }

  /// Dispose the service (call on app termination)
  void dispose() {
    endSession();
    WidgetsBinding.instance.removeObserver(this);
    _instance = null;
  }
}
