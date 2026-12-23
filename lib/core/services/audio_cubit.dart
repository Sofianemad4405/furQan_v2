import 'dart:async';
import 'dart:collection';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/services/notification_artwork_generator.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';

/// Audio command types for the command queue
enum _AudioCommandType {
  init,
  loadSurah,
  loadTafsir,
  loadAdhkar,
  play,
  pause,
  stop,
  seek,
}

/// Command object for the audio queue
class _AudioCommand {
  final _AudioCommandType type;
  final Map<String, dynamic> params;
  final Completer<bool> completer;

  _AudioCommand(this.type, this.params) : completer = Completer<bool>();
}

/// Type of audio content being played
enum AudioType { quran, tafsir, adhkar }

/// State for the global audio player
class AudioState extends Equatable {
  final bool isPlaying;
  final bool isLoading;
  final Duration position;
  final Duration? duration;
  final int currentSurahNumber;
  final String currentSurahName;
  final String currentSurahNameArabic;
  final String reciterName;
  final String? audioUrl;
  final bool hasAudio;
  // For skip functionality
  final int? reciterId;
  final int? moshafId;
  final String? moshafServer;
  // Audio type (quran or tafsir)
  final AudioType audioType;
  // Tafsir-specific: audio title (lesson name)
  final String? tafsirTitle;
  // Adhkar-specific
  final String? adhkarTitle;
  final String? adhkarCategory;

  // Last played Surah info (persisted)
  final int? lastPlayedSurahNumber;
  final String? lastPlayedSurahName;
  final String? lastPlayedSurahNameArabic;
  final String? lastReciterName;
  final int? lastReciterId;
  final String? lastMoshafServer;
  final int? lastMoshafId;
  final String? lastAudioUrl;

  const AudioState({
    this.isPlaying = false,
    this.isLoading = false,
    this.position = Duration.zero,
    this.duration,
    this.currentSurahNumber = 0,
    this.currentSurahName = '',
    this.currentSurahNameArabic = '',
    this.reciterName = '',
    this.audioUrl,
    this.hasAudio = false,
    this.reciterId,
    this.moshafId,
    this.moshafServer,
    this.audioType = AudioType.quran,
    this.tafsirTitle,
    this.adhkarTitle,
    this.adhkarCategory,
    this.lastPlayedSurahNumber,
    this.lastPlayedSurahName,
    this.lastPlayedSurahNameArabic,
    this.lastReciterName,
    this.lastReciterId,
    this.lastMoshafServer,
    this.lastMoshafId,
    this.lastAudioUrl,
  });

  AudioState copyWith({
    bool? isPlaying,
    bool? isLoading,
    Duration? position,
    Duration? duration,
    int? currentSurahNumber,
    String? currentSurahName,
    String? currentSurahNameArabic,
    String? reciterName,
    String? audioUrl,
    bool? hasAudio,
    int? reciterId,
    int? moshafId,
    String? moshafServer,
    AudioType? audioType,
    String? tafsirTitle,
    String? adhkarTitle,
    String? adhkarCategory,
    int? lastPlayedSurahNumber,
    String? lastPlayedSurahName,
    String? lastPlayedSurahNameArabic,
    String? lastReciterName,
    int? lastReciterId,
    String? lastMoshafServer,
    int? lastMoshafId,
    String? lastAudioUrl,
  }) {
    return AudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      isLoading: isLoading ?? this.isLoading,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      currentSurahNumber: currentSurahNumber ?? this.currentSurahNumber,
      currentSurahName: currentSurahName ?? this.currentSurahName,
      currentSurahNameArabic:
          currentSurahNameArabic ?? this.currentSurahNameArabic,
      reciterName: reciterName ?? this.reciterName,
      audioUrl: audioUrl ?? this.audioUrl,
      hasAudio: hasAudio ?? this.hasAudio,
      reciterId: reciterId ?? this.reciterId,
      moshafId: moshafId ?? this.moshafId,
      moshafServer: moshafServer ?? this.moshafServer,
      audioType: audioType ?? this.audioType,
      tafsirTitle: tafsirTitle ?? this.tafsirTitle,
      adhkarTitle: adhkarTitle ?? this.adhkarTitle,
      adhkarCategory: adhkarCategory ?? this.adhkarCategory,
      lastPlayedSurahNumber:
          lastPlayedSurahNumber ?? this.lastPlayedSurahNumber,
      lastPlayedSurahName: lastPlayedSurahName ?? this.lastPlayedSurahName,
      lastPlayedSurahNameArabic:
          lastPlayedSurahNameArabic ?? this.lastPlayedSurahNameArabic,
      lastReciterName: lastReciterName ?? this.lastReciterName,
      lastReciterId: lastReciterId ?? this.lastReciterId,
      lastMoshafServer: lastMoshafServer ?? this.lastMoshafServer,
      lastMoshafId: lastMoshafId ?? this.lastMoshafId,
      lastAudioUrl: lastAudioUrl ?? this.lastAudioUrl,
    );
  }

  @override
  List<Object?> get props => [
    isPlaying,
    isLoading,
    position,
    duration,
    currentSurahNumber,
    currentSurahName,
    currentSurahNameArabic,
    reciterName,
    audioUrl,
    hasAudio,
    reciterId,
    moshafId,
    moshafServer,
    audioType,
    tafsirTitle,
    adhkarTitle,
    adhkarCategory,
    lastPlayedSurahNumber,
    lastPlayedSurahName,
    lastPlayedSurahNameArabic,
    lastReciterName,
    lastReciterId,
    lastMoshafServer,
    lastMoshafId,
    lastAudioUrl,
  ];
}

/// Quran Audio Handler for system media controls
class QuranAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  AudioPlayer get player => _player;

  // Callbacks for skip actions
  void Function()? onSkipToNext;
  void Function()? onSkipToPrevious;

  QuranAudioHandler() {
    _init();
  }

  Future<void> _init() async {
    try {
      _positionSubscription = _player.positionStream.listen((position) {
        try {
          playbackState.add(
            playbackState.value.copyWith(updatePosition: position),
          );
        } catch (e) {
          debugPrint('⚠️ Error updating position: $e');
        }
      }, onError: (e) => debugPrint('⚠️ Position stream error: $e'));

      _durationSubscription = _player.durationStream.listen((duration) {
        try {
          final currentItem = mediaItem.value;
          if (currentItem != null && duration != null) {
            mediaItem.add(currentItem.copyWith(duration: duration));
          }
        } catch (e) {
          debugPrint('⚠️ Error updating duration: $e');
        }
      }, onError: (e) => debugPrint('⚠️ Duration stream error: $e'));

      _playerStateSubscription = _player.playerStateStream.listen((state) {
        try {
          _updatePlaybackState();
        } catch (e) {
          debugPrint('⚠️ Error updating playback state: $e');
        }
      }, onError: (e) => debugPrint('⚠️ Player state stream error: $e'));

      _updatePlaybackState();
    } catch (e) {
      debugPrint('❌ QuranAudioHandler._init() error: $e');
    }
  }

  void _updatePlaybackState() {
    try {
      final playing = _player.playing;
      final processingState = _player.processingState;

      playbackState.add(
        PlaybackState(
          controls: [
            MediaControl.skipToPrevious,
            playing ? MediaControl.pause : MediaControl.play,
            MediaControl.stop,
            MediaControl.skipToNext,
          ],
          systemActions: const {
            MediaAction.seek,
            MediaAction.seekForward,
            MediaAction.seekBackward,
            MediaAction.play,
            MediaAction.pause,
            MediaAction.stop,
            MediaAction.skipToNext,
            MediaAction.skipToPrevious,
          },
          androidCompactActionIndices: const [0, 1, 3],
          processingState: _mapProcessingState(processingState),
          playing: playing,
          updatePosition: _player.position,
          bufferedPosition: _player.bufferedPosition,
          speed: _player.speed,
        ),
      );
    } catch (e) {
      debugPrint('❌ _updatePlaybackState error: $e');
    }
  }

  AudioProcessingState _mapProcessingState(ProcessingState state) {
    switch (state) {
      case ProcessingState.idle:
        return AudioProcessingState.idle;
      case ProcessingState.loading:
        return AudioProcessingState.loading;
      case ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case ProcessingState.ready:
        return AudioProcessingState.ready;
      case ProcessingState.completed:
        return AudioProcessingState.completed;
    }
  }

  /// Update the media notification info with custom artwork showing surah number
  Future<void> updateMediaInfo({
    required int surahNumber,
    required String surahNameArabic,
    required String surahNameEnglish,
    required String reciterName,
    Duration? duration,
  }) async {
    try {
      // Get artwork URI - now works in release mode!
      Uri? artUri;
      try {
        artUri = await _getArtworkUri(surahNumber, surahNameArabic);
      } catch (e) {
        debugPrint('⚠️ Artwork error (non-fatal): $e');
        artUri = null;
      }

      final item = MediaItem(
        id: 'surah_$surahNumber',
        album: 'FurQan - Quran',
        title: surahNameArabic,
        artist: reciterName,
        duration: duration ?? _player.duration,
        displayTitle: surahNameArabic,
        displaySubtitle: reciterName,
        displayDescription: 'Surah $surahNumber - $surahNameEnglish',
        artUri: artUri,
      );
      mediaItem.add(item);
    } catch (e) {
      debugPrint('❌ updateMediaInfo error: $e');
    }
  }

  /// Update the media notification info for Adhkar
  Future<void> updateAdhkarInfo({
    required String title,
    required String category,
    Duration? duration,
  }) async {
    try {
      // For Adhkar, we'll use a simple artwork (no surah number)
      Uri? artUri;
      try {
        artUri = await _getAdhkarArtworkUri();
      } catch (e) {
        debugPrint('⚠️ Artwork error (non-fatal): $e');
        artUri = null;
      }

      final item = MediaItem(
        id: 'adhkar_${title.hashCode}',
        album: 'FurQan - Adhkar',
        title: title,
        artist: category,
        duration: duration ?? _player.duration,
        displayTitle: title,
        displaySubtitle: category,
        displayDescription: category,
        artUri: artUri,
      );
      mediaItem.add(item);
    } catch (e) {
      debugPrint('❌ updateAdhkarInfo error: $e');
    }
  }

  /// Generate custom artwork with surah number displayed
  /// Creates unique artwork for each surah showing the surah number prominently
  Future<Uri?> _getArtworkUri(int surahNumber, String surahNameArabic) async {
    try {
      // Generate artwork with surah number (now works reliably!)
      final file = await NotificationArtworkGenerator.generateQuranArtwork(
        surahNumber: surahNumber,
        surahNameArabic: surahNameArabic,
      );

      if (file != null && await file.exists()) {
        debugPrint('✅ Generated artwork for Surah $surahNumber');
        return Uri.file(file.path);
      }
    } catch (e) {
      debugPrint('⚠️ Artwork generation failed: $e');
    }
    return null;
  }

  /// Get artwork for Adhkar (simpler version)
  Future<Uri?> _getAdhkarArtworkUri() async {
    // For now, return null - can be enhanced later
    return null;
  }

  @override
  Future<void> play() async {
    try {
      await _player.play();
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.play() error: $e');
    }
  }

  @override
  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.pause() error: $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
      // Clear media item to remove notification
      mediaItem.add(null);
      // Update playback state to completely idle
      playbackState.add(
        PlaybackState(
          processingState: AudioProcessingState.idle,
          playing: false,
          controls: [],
          updatePosition: Duration.zero,
        ),
      );
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.stop() error: $e');
    }
  }

  @override
  Future<void> seek(Duration position) async {
    try {
      await _player.seek(position);
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.seek() error: $e');
    }
  }

  @override
  Future<void> skipToNext() async {
    try {
      onSkipToNext?.call();
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.skipToNext() error: $e');
    }
  }

  @override
  Future<void> skipToPrevious() async {
    try {
      onSkipToPrevious?.call();
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.skipToPrevious() error: $e');
    }
  }

  @override
  Future<void> fastForward() async {
    try {
      final newPos = _player.position + const Duration(seconds: 10);
      final maxPos = _player.duration ?? Duration.zero;
      await seek(newPos > maxPos ? maxPos : newPos);
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.fastForward() error: $e');
    }
  }

  @override
  Future<void> rewind() async {
    try {
      final newPos = _player.position - const Duration(seconds: 10);
      await seek(newPos < Duration.zero ? Duration.zero : newPos);
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.rewind() error: $e');
    }
  }

  /// Called when the app is removed from recent apps / killed from background
  /// This ensures audio stops completely on all devices
  @override
  Future<void> onTaskRemoved() async {
    debugPrint('🛑 onTaskRemoved called - stopping audio');
    try {
      // Stop the player
      await _player.stop();
      // Clear media notification
      mediaItem.add(null);
      // Update state to idle
      playbackState.add(
        PlaybackState(
          processingState: AudioProcessingState.idle,
          playing: false,
          controls: [],
        ),
      );
      // Dispose resources
      await dispose();
      // Call parent to ensure service is properly stopped
      await super.onTaskRemoved();
    } catch (e) {
      debugPrint('❌ onTaskRemoved error: $e');
    }
  }

  Future<void> dispose() async {
    try {
      await _positionSubscription?.cancel();
      await _durationSubscription?.cancel();
      await _playerStateSubscription?.cancel();
      await _player.dispose();
    } catch (e) {
      debugPrint('❌ QuranAudioHandler.dispose() error: $e');
    }
  }
}

/// Global audio cubit that manages audio playback with system notification controls
///
/// RELEASE-SAFE ARCHITECTURE:
/// - All audio operations go through a command queue
/// - UI thread is NEVER blocked by audio operations
/// - Commands are processed sequentially in the background
/// - State updates happen immediately for responsive UI
class AudioCubit extends Cubit<AudioState> {
  QuranAudioHandler? _handler;

  /// Flag to track if initialization is in progress
  bool _isInitializing = false;

  /// Flag to track if initialization has been completed successfully
  bool _isInitialized = false;

  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

  /// Command queue for serializing audio operations
  final Queue<_AudioCommand> _commandQueue = Queue<_AudioCommand>();

  /// Flag to track if the command processor is running
  bool _isProcessing = false;
  // Target surah to load (updated on each skip request, only the final target is loaded)
  int? _targetSurahNumber;

  AudioPlayer? get player => _handler?.player;
  QuranAudioHandler? get handler => _handler;

  /// Check if the audio system is ready for playback
  bool get isReady => _isInitialized && _handler != null;

  // Background listening tracking
  Timer? _listeningTimer;
  int _accumulatedSeconds = 0;
  static const int _trackingInterval = 10; // Report every 10 seconds

  AudioCubit() : super(const AudioState());

  // ============================================================================
  // COMMAND QUEUE SYSTEM - Prevents ANR by serializing operations off UI thread
  // ============================================================================

  /// Enqueue a command and start processing if not already running
  /// Returns immediately - NEVER blocks the UI thread
  void _enqueueCommand(_AudioCommand command) {
    _commandQueue.add(command);
    _processQueue();
  }

  /// Process commands from the queue sequentially
  /// This runs in the background and never blocks the calling thread
  void _processQueue() {
    if (_isProcessing || _commandQueue.isEmpty) return;
    _isProcessing = true;

    // Use Future.microtask to ensure we don't block the current frame
    Future.microtask(() async {
      while (_commandQueue.isNotEmpty) {
        final command = _commandQueue.removeFirst();
        try {
          final result = await _executeCommand(command);
          if (!command.completer.isCompleted) {
            command.completer.complete(result);
          }
        } catch (e) {
          if (!command.completer.isCompleted) {
            command.completer.complete(false);
          }
          debugPrint('❌ Command ${command.type} failed: $e');
        }
      }
      _isProcessing = false;
    });
  }

  /// Execute a single command - this is where the actual work happens
  Future<bool> _executeCommand(_AudioCommand command) async {
    switch (command.type) {
      case _AudioCommandType.init:
        return await _doInit();
      case _AudioCommandType.loadSurah:
        return await _doLoadSurah(command.params);
      case _AudioCommandType.loadTafsir:
        return await _doLoadTafsir(command.params);
      case _AudioCommandType.loadAdhkar:
        return await _doLoadAdhkar(command.params);
      case _AudioCommandType.play:
        await _doPlay();
        return true;
      case _AudioCommandType.pause:
        await _doPause();
        return true;
      case _AudioCommandType.stop:
        await _doStop();
        return true;
      case _AudioCommandType.seek:
        await _doSeek(command.params['position'] as Duration);
        return true;
    }
  }

  // ============================================================================
  // INITIALIZATION - Fully non-blocking
  // ============================================================================

  /// Initialize the audio service - call this at app startup
  /// This method is idempotent and NON-BLOCKING for release builds
  Future<void> init() async {
    if (_isInitialized && _handler != null) return;
    if (_isInitializing) return; // Don't wait, just return

    // Fire-and-forget initialization via command queue
    final command = _AudioCommand(_AudioCommandType.init, {});
    _enqueueCommand(command);

    // Don't await - let it complete in background
  }

  /// Internal initialization - called from command queue
  Future<bool> _doInit() async {
    if (_isInitialized && _handler != null) return true;
    if (_isInitializing) return false;

    _isInitializing = true;

    try {
      _handler = await AudioService.init<QuranAudioHandler>(
        builder: () => QuranAudioHandler(),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.furqan.quran.audio',
          androidNotificationChannelName: 'Quran Audio',
          androidNotificationChannelDescription:
              'Audio playback for Quran recitation',
          androidNotificationOngoing: false,
          androidStopForegroundOnPause: true,
          androidNotificationIcon: 'drawable/ic_notification',
          fastForwardInterval: Duration(seconds: 10),
          rewindInterval: Duration(seconds: 10),
        ),
      );

      if (_handler != null) {
        _setupListeners();
        _isInitialized = true;

        // Register with GlobalAudioManager - non-blocking callback
        GlobalAudioManager().registerStopCallback('audio_cubit', () async {
          // Don't await - fire and forget
          stop();
        });

        debugPrint('✅ AudioCubit initialized successfully');
        return true;
      } else {
        debugPrint('❌ AudioService.init returned null handler');
        return false;
      }
    } catch (e, stack) {
      debugPrint('❌ Audio initialization failed: $e');
      debugPrint('Stack trace: $stack');
      return false;
    } finally {
      _isInitializing = false;
    }
  }

  /// Ensure the audio system is initialized before operations
  /// Returns true if ready, false if initialization failed
  Future<bool> _ensureInitialized() async {
    if (_isInitialized && _handler != null) return true;

    try {
      // Wait for initialization to complete
      final result = await _doInit();
      return result;
    } catch (e) {
      debugPrint('❌ Failed to ensure audio initialization: $e');
      return false;
    }
  }

  void _setupListeners() {
    final player = _handler?.player;
    if (player == null) return;

    // Track the previous playing state so we can detect play→pause transitions
    bool _wasPlaying = false;

    _playerStateSubscription = player.playerStateStream.listen((playerState) {
      final isNowPlaying = playerState.playing;
      emit(
        state.copyWith(
          isPlaying: isNowPlaying,
          isLoading:
              playerState.processingState == ProcessingState.loading ||
              playerState.processingState == ProcessingState.buffering,
        ),
      );

      // just_audio can keep playing=true during buffering and after completion.
      if (isNowPlaying && playerState.processingState == ProcessingState.ready) {
        _startTracking();
      } else {
        _stopTracking();
      }

      // ── Resume Journey auto-save ───────────────────────────────────────────
      // When Quran audio transitions from playing → stopped/paused, persist
      // the exact position so any stop trigger (notification, mini player,
      // app kill, in-app controls) is captured immediately.
      if (_wasPlaying && !isNowPlaying && state.audioType == AudioType.quran) {
        final surahNumber = state.currentSurahNumber;
        if (surahNumber > 0) {
          final posMs = player.position.inMilliseconds;
          debugPrint(
            '💾 AudioCubit: auto-saving position ${posMs}ms for surah $surahNumber',
          );
          try {
            sl<ResumeJourneyService>().saveListeningProgress(
              surah: surahNumber,
              ayah: 1,
              positionMs: posMs,
            );
          } catch (e) {
            debugPrint('⚠️ Failed to auto-save listening position: $e');
          }
        }
      }
      _wasPlaying = isNowPlaying;
    });

    _positionSubscription = player.positionStream.listen((position) {
      emit(state.copyWith(position: position));
    });

    _durationSubscription = player.durationStream.listen((duration) {
      emit(state.copyWith(duration: duration));
    });
  }

  /// Set callbacks for skip actions (for surah navigation)
  void setSkipCallbacks({
    void Function()? onSkipToNext,
    void Function()? onSkipToPrevious,
  }) {
    _handler?.onSkipToNext = onSkipToNext;
    _handler?.onSkipToPrevious = onSkipToPrevious;
  }

  // ============================================================================
  // PUBLIC LOAD METHODS - Non-blocking, enqueue commands
  // ============================================================================

  /// Load and optionally play a surah - NON-BLOCKING
  /// Returns immediately after enqueuing the command
  Future<bool> loadSurah({
    required String audioUrl,
    required int surahNumber,
    required String surahName,
    required String surahNameArabic,
    required String reciterName,
    String? moshafServer,
    int? reciterId,
    int? moshafId,
    bool autoPlay = false,
    bool isLocalFile = false,
  }) async {
    // Update target surah immediately (for rapid skip handling)
    _targetSurahNumber = surahNumber;

    // Emit loading state IMMEDIATELY - don't wait for queue
    emit(
      state.copyWith(
        isLoading: true,
        audioType: AudioType.quran,
        currentSurahNumber: surahNumber,
        currentSurahName: surahName,
        currentSurahNameArabic: surahNameArabic,
        reciterName: reciterName,
        audioUrl: audioUrl,
        hasAudio: true,
        moshafServer: moshafServer,
        reciterId: reciterId,
        moshafId: moshafId,
        tafsirTitle: null,
        adhkarTitle: null,
        adhkarCategory: null,
        lastPlayedSurahNumber: surahNumber,
        lastPlayedSurahName: surahName,
        lastPlayedSurahNameArabic: surahNameArabic,
        lastReciterName: reciterName,
        lastReciterId: reciterId,
        lastMoshafServer: moshafServer,
        lastMoshafId: moshafId,
        lastAudioUrl: audioUrl,
      ),
    );

    // Enqueue command - returns Future but we DON'T await on UI thread
    final command = _AudioCommand(_AudioCommandType.loadSurah, {
      'audioUrl': audioUrl,
      'surahNumber': surahNumber,
      'surahName': surahName,
      'surahNameArabic': surahNameArabic,
      'reciterName': reciterName,
      'moshafServer': moshafServer,
      'reciterId': reciterId,
      'moshafId': moshafId,
      'autoPlay': autoPlay,
      'isLocalFile': isLocalFile,
    });
    _enqueueCommand(command);

    // Return the future - callers CAN await if they want, but don't have to
    return command.completer.future;
  }

  /// Internal surah loading - called from command queue
  Future<bool> _doLoadSurah(Map<String, dynamic> params) async {
    final audioUrl = params['audioUrl'] as String;
    final surahNumber = params['surahNumber'] as int;
    final surahName = params['surahName'] as String;
    final surahNameArabic = params['surahNameArabic'] as String;
    final reciterName = params['reciterName'] as String;
    final autoPlay = params['autoPlay'] as bool;
    final isLocalFile = params['isLocalFile'] as bool? ?? false;

    try {
      // Ensure initialized - this is safe in command queue
      if (!await _ensureInitialized()) {
        debugPrint('❌ loadSurah failed: Audio system not initialized');
        emit(state.copyWith(isLoading: false));
        return false;
      }

      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadSurah: Handler or player is null');
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Check if target changed (rapid button presses)
      if (_targetSurahNumber != surahNumber) {
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Set up skip callbacks
      handler.onSkipToNext = () => skipToNextSurah();
      handler.onSkipToPrevious = () => skipToPreviousSurah();

      // Stop and clear any previous audio (including tafsir/adhkar)
      try {
        if (player.playing) {
          await player.stop();
        }
        // Clear previous media item if switching audio types
        if (state.audioType != AudioType.quran) {
          handler.mediaItem.add(null);
        }
      } catch (e) {
        debugPrint('⚠️ Error stopping player: $e');
      }

      // Double-check target hasn't changed
      if (_targetSurahNumber != surahNumber) {
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Stop other audio sources - fire and forget
      GlobalAudioManager().stopAllExcept('audio_cubit');

      // Set audio URL - handle local files vs remote URLs
      if (isLocalFile) {
        await player.setFilePath(audioUrl);
        debugPrint('📁 Playing from local file: $audioUrl');
      } else {
        await player.setUrl(audioUrl);
        debugPrint('🌐 Streaming from URL: $audioUrl');
      }

      // Update notification BEFORE playing (critical for foreground service)
      await handler.updateMediaInfo(
        surahNumber: surahNumber,
        surahNameArabic: surahNameArabic,
        surahNameEnglish: surahName,
        reciterName: reciterName,
        duration: player.duration,
      );

      emit(state.copyWith(isLoading: false, duration: player.duration));

      if (autoPlay) {
        await handler.play();
      }

      return true;
    } catch (e, stack) {
      debugPrint('❌ Playback error: $e');
      debugPrint('Stack: $stack');
      emit(state.copyWith(isLoading: false));
      return false;
    }
  }

  /// Load and optionally play Tafsir audio - NON-BLOCKING
  Future<bool> loadTafsir({
    required String audioUrl,
    required String title,
    required int surahNumber,
    required String surahName,
    required String surahNameArabic,
    bool autoPlay = true,
  }) async {
    // Emit loading state IMMEDIATELY
    emit(
      state.copyWith(
        isLoading: true,
        audioType: AudioType.tafsir,
        currentSurahNumber: surahNumber,
        currentSurahName: surahName,
        currentSurahNameArabic: surahNameArabic,
        reciterName: title,
        tafsirTitle: title,
        audioUrl: audioUrl,
        hasAudio: true,
        moshafServer: null,
        reciterId: null,
        moshafId: null,
        adhkarTitle: null,
        adhkarCategory: null,
      ),
    );

    // Enqueue command
    final command = _AudioCommand(_AudioCommandType.loadTafsir, {
      'audioUrl': audioUrl,
      'title': title,
      'surahNumber': surahNumber,
      'surahName': surahName,
      'surahNameArabic': surahNameArabic,
      'autoPlay': autoPlay,
    });
    _enqueueCommand(command);

    return command.completer.future;
  }

  /// Internal tafsir loading - called from command queue
  Future<bool> _doLoadTafsir(Map<String, dynamic> params) async {
    final audioUrl = params['audioUrl'] as String;
    final title = params['title'] as String;
    final surahNumber = params['surahNumber'] as int;
    final surahName = params['surahName'] as String;
    final surahNameArabic = params['surahNameArabic'] as String;
    final autoPlay = params['autoPlay'] as bool;

    try {
      if (!await _ensureInitialized()) {
        debugPrint('❌ loadTafsir failed: Audio system not initialized');
        emit(state.copyWith(isLoading: false));
        return false;
      }

      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadTafsir: Handler or player is null');
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Disable skip callbacks for tafsir
      handler.onSkipToNext = null;
      handler.onSkipToPrevious = null;

      // Stop and clear any previous audio
      try {
        if (player.playing) {
          await player.stop();
        }
        // Clear previous media item if switching audio types
        if (state.audioType != AudioType.tafsir) {
          handler.mediaItem.add(null);
        }
      } catch (e) {
        debugPrint('⚠️ Error stopping player: $e');
      }

      // Stop other audio sources
      GlobalAudioManager().stopAllExcept('audio_cubit');

      // Set audio URL
      await player.setUrl(audioUrl);

      // Update notification BEFORE playing
      await handler.updateMediaInfo(
        surahNumber: surahNumber,
        surahNameArabic: surahNameArabic,
        surahNameEnglish: surahName,
        reciterName: title,
        duration: player.duration,
      );

      emit(state.copyWith(isLoading: false, duration: player.duration));

      if (autoPlay) {
        await handler.play();
      }

      return true;
    } catch (e, stack) {
      debugPrint('❌ Tafsir playback error: $e');
      debugPrint('Stack: $stack');
      emit(state.copyWith(isLoading: false));
      return false;
    }
  }

  /// Load and play Adhkar audio - NON-BLOCKING
  Future<bool> loadAdhkar({
    required String audioUrl,
    required String title,
    required String category,
    bool autoPlay = true,
  }) async {
    // Emit loading state IMMEDIATELY
    emit(
      state.copyWith(
        isLoading: true,
        audioType: AudioType.adhkar,
        currentSurahNumber: 0,
        currentSurahName: '',
        currentSurahNameArabic: '',
        reciterName: '',
        tafsirTitle: null,
        adhkarTitle: title,
        adhkarCategory: category,
        audioUrl: audioUrl,
        hasAudio: true,
        moshafServer: null,
        reciterId: null,
        moshafId: null,
      ),
    );

    // Enqueue command
    final command = _AudioCommand(_AudioCommandType.loadAdhkar, {
      'audioUrl': audioUrl,
      'title': title,
      'category': category,
      'autoPlay': autoPlay,
    });
    _enqueueCommand(command);

    return command.completer.future;
  }

  /// Internal adhkar loading - called from command queue
  Future<bool> _doLoadAdhkar(Map<String, dynamic> params) async {
    final audioUrl = params['audioUrl'] as String;
    final title = params['title'] as String;
    final category = params['category'] as String;
    final autoPlay = params['autoPlay'] as bool;

    try {
      if (!await _ensureInitialized()) {
        debugPrint('❌ loadAdhkar failed: Audio system not initialized');
        emit(state.copyWith(isLoading: false));
        return false;
      }

      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadAdhkar: Handler or player is null');
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Disable skip callbacks for adhkar
      handler.onSkipToNext = null;
      handler.onSkipToPrevious = null;

      // Stop current playback
      try {
        if (player.playing) {
          await player.stop();
        }
      } catch (e) {
        debugPrint('⚠️ Error stopping player: $e');
      }

      // Stop other audio sources
      GlobalAudioManager().stopAllExcept('audio_cubit');

      // Set audio URL
      await player.setUrl(audioUrl);

      // Update notification BEFORE playing
      await handler.updateAdhkarInfo(
        title: title,
        category: category,
        duration: player.duration,
      );

      emit(state.copyWith(isLoading: false, duration: player.duration));

      if (autoPlay) {
        await handler.play();
      }

      return true;
    } catch (e, stack) {
      debugPrint('❌ Adhkar playback error: $e');
      debugPrint('Stack: $stack');
      emit(state.copyWith(isLoading: false));
      return false;
    }
  }

  // ============================================================================
  // SKIP METHODS
  // ============================================================================

  /// Skip to next surah (called from system media controls)
  Future<void> skipToNextSurah() async {
    if (state.currentSurahNumber >= 114) return;
    if (state.moshafServer == null) return;

    final nextSurah = state.currentSurahNumber + 1;
    final paddedNumber = nextSurah.toString().padLeft(3, '0');
    final newUrl = '${state.moshafServer}$paddedNumber.mp3';

    // Get surah name from a simple lookup (we'll use basic names)
    final surahNames = _getSurahNames();
    final surahName = surahNames[nextSurah - 1]['en'] ?? 'Surah $nextSurah';
    final surahNameArabic = surahNames[nextSurah - 1]['ar'] ?? '';

    await loadSurah(
      audioUrl: newUrl,
      surahNumber: nextSurah,
      surahName: surahName,
      surahNameArabic: surahNameArabic,
      reciterName: state.reciterName,
      moshafServer: state.moshafServer,
      reciterId: state.reciterId,
      moshafId: state.moshafId,
      autoPlay: true,
    );
  }

  /// Skip to previous surah (called from system media controls)
  Future<void> skipToPreviousSurah() async {
    if (state.currentSurahNumber <= 1) return;
    if (state.moshafServer == null) return;

    final prevSurah = state.currentSurahNumber - 1;
    final paddedNumber = prevSurah.toString().padLeft(3, '0');
    final newUrl = '${state.moshafServer}$paddedNumber.mp3';

    // Get surah name from a simple lookup
    final surahNames = _getSurahNames();
    final surahName = surahNames[prevSurah - 1]['en'] ?? 'Surah $prevSurah';
    final surahNameArabic = surahNames[prevSurah - 1]['ar'] ?? '';

    await loadSurah(
      audioUrl: newUrl,
      surahNumber: prevSurah,
      surahName: surahName,
      surahNameArabic: surahNameArabic,
      reciterName: state.reciterName,
      moshafServer: state.moshafServer,
      reciterId: state.reciterId,
      moshafId: state.moshafId,
      autoPlay: true,
    );
  }

  /// Get basic surah names for skip functionality
  List<Map<String, String>> _getSurahNames() {
    return [
      {'ar': 'الفاتحة', 'en': 'Al-Fatihah'},
      {'ar': 'البقرة', 'en': 'Al-Baqarah'},
      {'ar': 'آل عمران', 'en': 'Aal-E-Imran'},
      {'ar': 'النساء', 'en': 'An-Nisa'},
      {'ar': 'المائدة', 'en': 'Al-Maidah'},
      {'ar': 'الأنعام', 'en': 'Al-Anam'},
      {'ar': 'الأعراف', 'en': 'Al-Araf'},
      {'ar': 'الأنفال', 'en': 'Al-Anfal'},
      {'ar': 'التوبة', 'en': 'At-Tawbah'},
      {'ar': 'يونس', 'en': 'Yunus'},
      {'ar': 'هود', 'en': 'Hud'},
      {'ar': 'يوسف', 'en': 'Yusuf'},
      {'ar': 'الرعد', 'en': 'Ar-Rad'},
      {'ar': 'إبراهيم', 'en': 'Ibrahim'},
      {'ar': 'الحجر', 'en': 'Al-Hijr'},
      {'ar': 'النحل', 'en': 'An-Nahl'},
      {'ar': 'الإسراء', 'en': 'Al-Isra'},
      {'ar': 'الكهف', 'en': 'Al-Kahf'},
      {'ar': 'مريم', 'en': 'Maryam'},
      {'ar': 'طه', 'en': 'Taha'},
      {'ar': 'الأنبياء', 'en': 'Al-Anbiya'},
      {'ar': 'الحج', 'en': 'Al-Hajj'},
      {'ar': 'المؤمنون', 'en': 'Al-Muminun'},
      {'ar': 'النور', 'en': 'An-Nur'},
      {'ar': 'الفرقان', 'en': 'Al-Furqan'},
      {'ar': 'الشعراء', 'en': 'Ash-Shuara'},
      {'ar': 'النمل', 'en': 'An-Naml'},
      {'ar': 'القصص', 'en': 'Al-Qasas'},
      {'ar': 'العنكبوت', 'en': 'Al-Ankabut'},
      {'ar': 'الروم', 'en': 'Ar-Rum'},
      {'ar': 'لقمان', 'en': 'Luqman'},
      {'ar': 'السجدة', 'en': 'As-Sajdah'},
      {'ar': 'الأحزاب', 'en': 'Al-Ahzab'},
      {'ar': 'سبأ', 'en': 'Saba'},
      {'ar': 'فاطر', 'en': 'Fatir'},
      {'ar': 'يس', 'en': 'Ya-Sin'},
      {'ar': 'الصافات', 'en': 'As-Saffat'},
      {'ar': 'ص', 'en': 'Sad'},
      {'ar': 'الزمر', 'en': 'Az-Zumar'},
      {'ar': 'غافر', 'en': 'Ghafir'},
      {'ar': 'فصلت', 'en': 'Fussilat'},
      {'ar': 'الشورى', 'en': 'Ash-Shura'},
      {'ar': 'الزخرف', 'en': 'Az-Zukhruf'},
      {'ar': 'الدخان', 'en': 'Ad-Dukhan'},
      {'ar': 'الجاثية', 'en': 'Al-Jathiyah'},
      {'ar': 'الأحقاف', 'en': 'Al-Ahqaf'},
      {'ar': 'محمد', 'en': 'Muhammad'},
      {'ar': 'الفتح', 'en': 'Al-Fath'},
      {'ar': 'الحجرات', 'en': 'Al-Hujurat'},
      {'ar': 'ق', 'en': 'Qaf'},
      {'ar': 'الذاريات', 'en': 'Adh-Dhariyat'},
      {'ar': 'الطور', 'en': 'At-Tur'},
      {'ar': 'النجم', 'en': 'An-Najm'},
      {'ar': 'القمر', 'en': 'Al-Qamar'},
      {'ar': 'الرحمن', 'en': 'Ar-Rahman'},
      {'ar': 'الواقعة', 'en': 'Al-Waqiah'},
      {'ar': 'الحديد', 'en': 'Al-Hadid'},
      {'ar': 'المجادلة', 'en': 'Al-Mujadila'},
      {'ar': 'الحشر', 'en': 'Al-Hashr'},
      {'ar': 'الممتحنة', 'en': 'Al-Mumtahanah'},
      {'ar': 'الصف', 'en': 'As-Saf'},
      {'ar': 'الجمعة', 'en': 'Al-Jumuah'},
      {'ar': 'المنافقون', 'en': 'Al-Munafiqun'},
      {'ar': 'التغابن', 'en': 'At-Taghabun'},
      {'ar': 'الطلاق', 'en': 'At-Talaq'},
      {'ar': 'التحريم', 'en': 'At-Tahrim'},
      {'ar': 'الملك', 'en': 'Al-Mulk'},
      {'ar': 'القلم', 'en': 'Al-Qalam'},
      {'ar': 'الحاقة', 'en': 'Al-Haqqah'},
      {'ar': 'المعارج', 'en': 'Al-Maarij'},
      {'ar': 'نوح', 'en': 'Nuh'},
      {'ar': 'الجن', 'en': 'Al-Jinn'},
      {'ar': 'المزمل', 'en': 'Al-Muzzammil'},
      {'ar': 'المدثر', 'en': 'Al-Muddaththir'},
      {'ar': 'القيامة', 'en': 'Al-Qiyamah'},
      {'ar': 'الإنسان', 'en': 'Al-Insan'},
      {'ar': 'المرسلات', 'en': 'Al-Mursalat'},
      {'ar': 'النبأ', 'en': 'An-Naba'},
      {'ar': 'النازعات', 'en': 'An-Naziat'},
      {'ar': 'عبس', 'en': 'Abasa'},
      {'ar': 'التكوير', 'en': 'At-Takwir'},
      {'ar': 'الانفطار', 'en': 'Al-Infitar'},
      {'ar': 'المطففين', 'en': 'Al-Mutaffifin'},
      {'ar': 'الانشقاق', 'en': 'Al-Inshiqaq'},
      {'ar': 'البروج', 'en': 'Al-Buruj'},
      {'ar': 'الطارق', 'en': 'At-Tariq'},
      {'ar': 'الأعلى', 'en': 'Al-Ala'},
      {'ar': 'الغاشية', 'en': 'Al-Ghashiyah'},
      {'ar': 'الفجر', 'en': 'Al-Fajr'},
      {'ar': 'البلد', 'en': 'Al-Balad'},
      {'ar': 'الشمس', 'en': 'Ash-Shams'},
      {'ar': 'الليل', 'en': 'Al-Layl'},
      {'ar': 'الضحى', 'en': 'Ad-Duhaa'},
      {'ar': 'الشرح', 'en': 'Ash-Sharh'},
      {'ar': 'التين', 'en': 'At-Tin'},
      {'ar': 'العلق', 'en': 'Al-Alaq'},
      {'ar': 'القدر', 'en': 'Al-Qadr'},
      {'ar': 'البينة', 'en': 'Al-Bayyinah'},
      {'ar': 'الزلزلة', 'en': 'Az-Zalzalah'},
      {'ar': 'العاديات', 'en': 'Al-Adiyat'},
      {'ar': 'القارعة', 'en': 'Al-Qariah'},
      {'ar': 'التكاثر', 'en': 'At-Takathur'},
      {'ar': 'العصر', 'en': 'Al-Asr'},
      {'ar': 'الهمزة', 'en': 'Al-Humazah'},
      {'ar': 'الفيل', 'en': 'Al-Fil'},
      {'ar': 'قريش', 'en': 'Quraysh'},
      {'ar': 'الماعون', 'en': 'Al-Maun'},
      {'ar': 'الكوثر', 'en': 'Al-Kawthar'},
      {'ar': 'الكافرون', 'en': 'Al-Kafirun'},
      {'ar': 'النصر', 'en': 'An-Nasr'},
      {'ar': 'المسد', 'en': 'Al-Masad'},
      {'ar': 'الإخلاص', 'en': 'Al-Ikhlas'},
      {'ar': 'الفلق', 'en': 'Al-Falaq'},
      {'ar': 'الناس', 'en': 'An-Nas'},
    ];
  }

  // ============================================================================
  // PLAYBACK CONTROL METHODS - Non-blocking via command queue
  // ============================================================================

  /// Play audio - IMMEDIATE (bypasses command queue)
  Future<void> play() async {
    debugPrint('▶️ AudioCubit.play() called');
    final handler = _handler;
    if (handler == null) {
      debugPrint('⚠️ play() called but handler is null');
      return;
    }
    try {
      await handler.play();
      debugPrint('✅ play() completed');
    } catch (e) {
      debugPrint('❌ Error in play(): $e');
    }
  }

  /// Internal play - called from command queue (kept for compatibility)
  Future<void> _doPlay() async {
    if (_handler == null) {
      debugPrint('⚠️ _doPlay() called but handler is null');
      return;
    }
    try {
      await _handler!.play();
    } catch (e) {
      debugPrint('❌ Error in _doPlay(): $e');
    }
  }

  /// Pause audio - IMMEDIATE (bypasses command queue)
  Future<void> pause() async {
    debugPrint('⏸️ AudioCubit.pause() called');
    final handler = _handler;
    if (handler == null) {
      debugPrint('⚠️ pause() called but handler is null');
      return;
    }
    try {
      await handler.pause();
      debugPrint('✅ pause() completed');
    } catch (e) {
      debugPrint('❌ Error in pause(): $e');
    }
  }

  /// Internal pause - called from command queue (kept for compatibility)
  Future<void> _doPause() async {
    if (_handler == null) {
      debugPrint('⚠️ _doPause() called but handler is null');
      return;
    }
    try {
      await _handler!.pause();
    } catch (e) {
      debugPrint('❌ Error in _doPause(): $e');
    }
  }

  /// Toggle play/pause - IMMEDIATE
  Future<void> togglePlayPause() async {
    debugPrint('🔄 togglePlayPause() called, isPlaying=${state.isPlaying}');
    if (state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  /// Stop audio and clear state - IMMEDIATE
  Future<void> stop() async {
    debugPrint('🛑 AudioCubit.stop() called');

    // Stop tracking immediately
    try {
      _stopTracking();
    } catch (e) {
      debugPrint('⚠️ Error stopping tracking: $e');
    }

    // FIRST: Stop audio before updating UI state
    final handler = _handler;
    if (handler != null) {
      debugPrint('🎵 Handler found, calling stop...');
      try {
        await handler.stop();
        debugPrint('✅ Handler.stop() completed');
      } catch (e, stack) {
        debugPrint('❌ Error in handler.stop(): $e');
        debugPrint('Stack: $stack');
        try {
          await handler.player.stop();
          debugPrint('✅ Fallback player.stop() worked');
        } catch (e2) {
          debugPrint('❌ Fallback player.stop() also failed: $e2');
        }
      }
    } else {
      debugPrint('⚠️ Handler is null!');
    }

    // THEN: Emit state to update UI
    try {
      emit(
        state.copyWith(
          isPlaying: false,
          position: Duration.zero,
          hasAudio: false,
          currentSurahNumber: 0,
          currentSurahName: '',
          currentSurahNameArabic: '',
          reciterName: '',
          audioUrl: null,
          audioType: AudioType.quran,
          tafsirTitle: null,
          adhkarTitle: null,
          adhkarCategory: null,
        ),
      );
      debugPrint('✅ State emitted - hasAudio: false');
    } catch (e) {
      debugPrint('⚠️ Error emitting stop state: $e');
    }
  }

  /// Dismiss the miniplayer entirely.
  ///
  /// Unlike [stop] (which pauses and keeps the last-played info so the
  /// miniplayer stays visible for resuming), this method clears ALL
  /// playback state so the miniplayer fully disappears.
  Future<void> dismiss() async {
    debugPrint('❌ AudioCubit.dismiss() called');

    // Reuse stop() to halt the audio + media notification
    await stop();

    // Now wipe the last-played fields so shouldShow → false
    try {
      emit(
        const AudioState(
          isPlaying: false,
          isLoading: false,
          position: Duration.zero,
          hasAudio: false,
          currentSurahNumber: 0,
          currentSurahName: '',
          currentSurahNameArabic: '',
          reciterName: '',
          // All last* fields default to null → miniplayer hides
        ),
      );
      debugPrint('✅ Dismiss: state cleared, miniplayer will hide');
    } catch (e) {
      debugPrint('⚠️ Error emitting dismiss state: $e');
    }
  }

  /// Internal stop - called from command queue
  Future<void> _doStop() async {
    try {
      if (_handler != null) {
        // First stop the player directly
        final player = _handler!.player;
        if (player.playing) {
          await player.stop();
        }
        // Then call handler stop which clears notification
        await _handler!.stop();
      }
    } catch (e) {
      debugPrint('❌ Error in stop(): $e');
    }
  }

  /// Seek to position - DIRECT CALL for immediate response
  /// Returns early if audio is not loaded or duration is not available
  Future<void> seek(Duration position) async {
    if (_handler == null) {
      debugPrint('⚠️ seek() called but handler is null');
      return;
    }

    // Safety check: don't seek if duration is not available
    final duration = state.duration;
    if (duration == null || duration.inMilliseconds == 0) {
      debugPrint('⚠️ seek() called but audio not loaded (duration: $duration)');
      return;
    }

    try {
      // Clamp position to valid range [0, duration]
      final clampedPosition = Duration(
        milliseconds: position.inMilliseconds.clamp(0, duration.inMilliseconds),
      );

      // Update position in state immediately for responsive UI
      emit(state.copyWith(position: clampedPosition));
      // Call handler directly for immediate seek
      await _handler!.seek(clampedPosition);
    } catch (e) {
      debugPrint('❌ Error in seek(): $e');
    }
  }

  /// Internal seek - called from command queue
  Future<void> _doSeek(Duration position) async {
    if (_handler == null) {
      debugPrint('⚠️ seek() called but handler is null');
      return;
    }
    try {
      await _handler!.seek(position);
    } catch (e) {
      debugPrint('❌ Error in seek(): $e');
    }
  }

  /// Reset audio state completely - call this before loading new audio to prevent state leakage
  Future<void> resetState() async {
    // Stop current playback
    await stop();

    // Reset position immediately
    emit(
      const AudioState(
        isPlaying: false,
        isLoading: false,
        position: Duration.zero,
        duration: null,
        currentSurahNumber: 0,
        currentSurahName: '',
        currentSurahNameArabic: '',
        reciterName: '',
        audioUrl: null,
        hasAudio: false,
      ),
    );
  }

  /// Seek forward by seconds
  /// Returns early if audio is not loaded (duration null or zero)
  Future<void> seekForward([int seconds = 10]) async {
    // Safety check: don't seek if duration is not available
    final duration = state.duration;
    if (duration == null || duration.inMilliseconds == 0) {
      debugPrint('⚠️ seekForward() called but audio not loaded');
      return;
    }

    final newPosition = state.position + Duration(seconds: seconds);
    // Clamp to max duration
    await seek(newPosition > duration ? duration : newPosition);
  }

  /// Seek backward by seconds
  /// Returns early if audio is not loaded (duration null or zero)
  Future<void> seekBackward([int seconds = 10]) async {
    // Safety check: don't seek if duration is not available
    final duration = state.duration;
    if (duration == null || duration.inMilliseconds == 0) {
      debugPrint('⚠️ seekBackward() called but audio not loaded');
      return;
    }

    final newPosition = state.position - Duration(seconds: seconds);
    await seek(newPosition < Duration.zero ? Duration.zero : newPosition);
  }

  @override
  Future<void> close() {
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _stopTracking();
    return super.close();
  }

  /// Start background tracking timer
  void _startTracking() {
    if (_listeningTimer?.isActive ?? false) return;

    _listeningTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _accumulatedSeconds++;
      if (_accumulatedSeconds >= _trackingInterval) {
        _reportListeningTime();
      }
    });
  }

  /// Stop background tracking timer and report remaining time
  void _stopTracking() {
    _listeningTimer?.cancel();
    _listeningTimer = null;
    if (_accumulatedSeconds > 0) {
      _reportListeningTime();
    }
  }

  /// Report accumulated listening time to repository
  Future<void> _reportListeningTime() async {
    if (_accumulatedSeconds == 0) return;
    if (!state.hasAudio) {
      _accumulatedSeconds = 0;
      return;
    }

    final minutes = _accumulatedSeconds / 60.0;
    final surahId = state.currentSurahNumber;
    final reciterName = state.reciterName;

    // Reset counter immediately to avoid double counting if async op is slow
    _accumulatedSeconds = 0;

    try {
      final repo = sl<UserProgressRepository>();
      await repo.applyUserActivity(
        activityType: 'listening_time',
        payload: ListeningTimePayload(
          minutes: minutes,
          surahId: surahId,
          reciterName: reciterName,
        ),
      );
    } catch (e) {
      debugPrint('Error reporting listening time: $e');
    }
  }
}
