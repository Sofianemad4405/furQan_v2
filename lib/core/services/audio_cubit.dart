import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';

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
      _positionSubscription = _player.positionStream.listen(
        (position) {
          try {
            playbackState.add(playbackState.value.copyWith(updatePosition: position));
          } catch (e) {
            debugPrint('⚠️ Error updating position: $e');
          }
        },
        onError: (e) => debugPrint('⚠️ Position stream error: $e'),
      );

      _durationSubscription = _player.durationStream.listen(
        (duration) {
          try {
            final currentItem = mediaItem.value;
            if (currentItem != null && duration != null) {
              mediaItem.add(currentItem.copyWith(duration: duration));
            }
          } catch (e) {
            debugPrint('⚠️ Error updating duration: $e');
          }
        },
        onError: (e) => debugPrint('⚠️ Duration stream error: $e'),
      );

      _playerStateSubscription = _player.playerStateStream.listen(
        (state) {
          try {
            _updatePlaybackState();
          } catch (e) {
            debugPrint('⚠️ Error updating playback state: $e');
          }
        },
        onError: (e) => debugPrint('⚠️ Player state stream error: $e'),
      );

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
      // CRITICAL FIX: Disable artwork generation in release builds
      // picture.toImage() requires UI rendering pipeline which may not be available
      // in background audio service, causing crashes in release mode only.
      // Using null artwork is safer and still provides full functionality.
      final item = MediaItem(
        id: 'surah_$surahNumber',
        album: 'FurQan - Quran',
        title: surahNameArabic,
        artist: reciterName,
        duration: duration ?? _player.duration,
        displayTitle: surahNameArabic,
        displaySubtitle: reciterName,
        displayDescription: 'Surah $surahNumber - $surahNameEnglish',
        artUri: null, // Disabled dynamic artwork to prevent release crashes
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
      final item = MediaItem(
        id: 'adhkar_${title.hashCode}',
        album: 'FurQan - Adhkar',
        title: title,
        artist: category,
        duration: duration ?? _player.duration,
        displayTitle: title,
        displaySubtitle: category,
        displayDescription: category,
        // Use app icon or generic art
        artUri: null,
      );
      mediaItem.add(item);
    } catch (e) {
      debugPrint('❌ updateAdhkarInfo error: $e');
    }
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
      playbackState.add(
        playbackState.value.copyWith(
          processingState: AudioProcessingState.idle,
          playing: false,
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
class AudioCubit extends Cubit<AudioState> {
  QuranAudioHandler? _handler;
  
  /// Flag to track if initialization is in progress
  bool _isInitializing = false;
  
  /// Flag to track if initialization has been completed successfully
  bool _isInitialized = false;

  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;

  // Completer to serialize load operations and prevent concurrent platform player issues
  Completer<void>? _loadCompleter;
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

  /// Initialize the audio service - call this at app startup
  /// This method is idempotent and thread-safe for release builds
  Future<void> init() async {
    // Already initialized - skip
    if (_isInitialized && _handler != null) return;
    
    // Initialization in progress - wait for it
    if (_isInitializing) {
      // Wait a bit and check again (prevents double initialization race)
      await Future.delayed(const Duration(milliseconds: 100));
      if (_isInitialized) return;
    }

    _isInitializing = true;

    try {
      _handler = await AudioService.init<QuranAudioHandler>(
        builder: () => QuranAudioHandler(),
        config: AudioServiceConfig(
          androidNotificationChannelId: 'com.furqan.quran.audio',
          androidNotificationChannelName: 'Quran Audio',
          androidNotificationChannelDescription:
              'Audio playback for Quran recitation',
          androidNotificationOngoing: false,
          androidStopForegroundOnPause: true,
          androidNotificationIcon: 'drawable/ic_notification',
          fastForwardInterval: const Duration(seconds: 10),
          rewindInterval: const Duration(seconds: 10),
        ),
      );

      if (_handler != null) {
        _setupListeners();
        _isInitialized = true;
        
        // Register with GlobalAudioManager for single audio source enforcement
        GlobalAudioManager().registerStopCallback('audio_cubit', () async {
          await stop();
        });
        
        debugPrint('✅ AudioCubit initialized successfully');
      } else {
        debugPrint('❌ AudioService.init returned null handler');
      }
    } catch (e, stack) {
      debugPrint('❌ Audio initialization failed: $e');
      debugPrint('Stack trace: $stack');
      // Reset initialization flag so it can be retried
      _isInitializing = false;
      rethrow;
    } finally {
      _isInitializing = false;
    }
  }
  
  /// Ensure the audio system is initialized before operations
  /// Returns true if ready, false if initialization failed
  Future<bool> _ensureInitialized() async {
    if (_isInitialized && _handler != null) return true;
    
    try {
      await init();
      return _isInitialized && _handler != null;
    } catch (e) {
      debugPrint('❌ Failed to ensure audio initialization: $e');
      return false;
    }
  }

  void _setupListeners() {
    final player = _handler?.player;
    if (player == null) return;

    _playerStateSubscription = player.playerStateStream.listen((playerState) {
      emit(
        state.copyWith(
          isPlaying: playerState.playing,
          isLoading:
              playerState.processingState == ProcessingState.loading ||
              playerState.processingState == ProcessingState.buffering,
        ),
      );

      // Manage tracking timer based on playing state
      if (playerState.playing) {
        _startTracking();
      } else {
        _stopTracking();
      }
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

  /// Load and optionally play a surah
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
  }) async {
    // Ensure audio system is initialized (safe for release builds)
    if (!await _ensureInitialized()) {
      debugPrint('❌ loadSurah failed: Audio system not initialized');
      return false;
    }
    
    // Double-check handler is available after initialization
    if (_handler == null) {
      debugPrint('❌ loadSurah failed: Handler is null after initialization');
      return false;
    }

    // Stop all other audio sources before playing
    await GlobalAudioManager().stopAllExcept('audio_cubit');

    // If a load is in progress, wait for it to complete first
    // This serializes all load operations to prevent "Platform player already exists" error
    if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
      // Store this as the target - when current load finishes, we'll load this one
      _targetSurahNumber = surahNumber;
      try {
        await _loadCompleter!.future;
      } catch (_) {
        // Previous load failed, continue with this one
      }
      // If another surah was requested after us, skip this load
      if (_targetSurahNumber != surahNumber) {
        return false;
      }
    }

    // Create a new completer for this load operation
    _loadCompleter = Completer<void>();
    _targetSurahNumber = surahNumber;

    // Set up skip callbacks
    _handler?.onSkipToNext = () => skipToNextSurah();
    _handler?.onSkipToPrevious = () => skipToPreviousSurah();

    try {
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
        ),
      );

      // Get safe reference to handler and player
      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadSurah: Handler or player became null');
        emit(state.copyWith(isLoading: false));
        _loadCompleter?.complete();
        return false;
      }

      // Stop current playback and wait for player to be ready
      try {
        if (player.playing) {
          await player.stop();
        }
      } catch (e) {
        debugPrint('⚠️ Error stopping player: $e');
      }

      // CRITICAL: Longer delay for release mode - platform needs time to release resources
      await Future.delayed(const Duration(milliseconds: 150));

      // Check if target changed during the delay (rapid button presses)
      if (_targetSurahNumber != surahNumber) {
        _loadCompleter?.complete();
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Set audio URL with explicit error handling for release mode
      try {
        await player.setUrl(audioUrl);
      } catch (e) {
        debugPrint('❌ setUrl failed: $e');
        _loadCompleter?.completeError(e);
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Update notification with surah info
      await handler.updateMediaInfo(
        surahNumber: surahNumber,
        surahNameArabic: surahNameArabic,
        surahNameEnglish: surahName,
        reciterName: reciterName,
        duration: player.duration,
      );

      emit(
        state.copyWith(isLoading: false, duration: player.duration),
      );

      if (autoPlay) {
        await handler.play();
      }

      _loadCompleter?.complete();
      return true;
    } catch (e, stack) {
      _loadCompleter?.completeError(e);
      emit(state.copyWith(isLoading: false));
      debugPrint('❌ Playback error: $e');
      debugPrint('Stack: $stack');
      return false;
    }
  }

  /// Load and optionally play Tafsir audio
  /// This uses the same player but with Tafsir-specific metadata
  Future<bool> loadTafsir({
    required String audioUrl,
    required String title,
    required int surahNumber,
    required String surahName,
    required String surahNameArabic,
    bool autoPlay = true,
  }) async {
    // Ensure audio system is initialized (safe for release builds)
    if (!await _ensureInitialized()) {
      debugPrint('❌ loadTafsir failed: Audio system not initialized');
      return false;
    }
    
    // Double-check handler is available after initialization
    if (_handler == null) {
      debugPrint('❌ loadTafsir failed: Handler is null after initialization');
      return false;
    }

    // Stop all other audio sources before playing
    await GlobalAudioManager().stopAllExcept('audio_cubit');

    // If a load is in progress, wait for it
    if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
      try {
        await _loadCompleter!.future;
      } catch (_) {}
    }

    _loadCompleter = Completer<void>();

    // Disable skip callbacks for tafsir (no next/prev for tafsir)
    _handler?.onSkipToNext = null;
    _handler?.onSkipToPrevious = null;

    try {
      emit(
        state.copyWith(
          isLoading: true,
          audioType: AudioType.tafsir,
          currentSurahNumber: surahNumber,
          currentSurahName: surahName,
          currentSurahNameArabic: surahNameArabic,
          reciterName: title, // Use title as reciter name for display
          tafsirTitle: title,
          audioUrl: audioUrl,
          hasAudio: true,
          // Clear quran-specific fields
          moshafServer: null,
          reciterId: null,
          moshafId: null,
        ),
      );

      // Get safe reference to handler and player
      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadTafsir: Handler or player became null');
        emit(state.copyWith(isLoading: false));
        _loadCompleter?.complete();
        return false;
      }

      // Stop current playback
      try {
        if (player.playing) {
          await player.stop();
        }
      } catch (e) {
        debugPrint('⚠️ Error stopping player: $e');
      }

      // CRITICAL: Longer delay for release mode - platform needs time to release resources
      await Future.delayed(const Duration(milliseconds: 150));

      // Set audio URL with explicit error handling for release mode
      try {
        await player.setUrl(audioUrl);
      } catch (e) {
        debugPrint('❌ setUrl failed in loadTafsir: $e');
        _loadCompleter?.completeError(e);
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Update notification with tafsir info
      await handler.updateMediaInfo(
        surahNumber: surahNumber,
        surahNameArabic: surahNameArabic,
        surahNameEnglish: surahName,
        reciterName: title,
        duration: player.duration,
      );

      emit(
        state.copyWith(isLoading: false, duration: player.duration),
      );

      if (autoPlay) {
        await handler.play();
      }

      _loadCompleter?.complete();
      return true;
    } catch (e, stack) {
      _loadCompleter?.completeError(e);
      emit(state.copyWith(isLoading: false));
      debugPrint('❌ Tafsir playback error: $e');
      debugPrint('Stack: $stack');
      return false;
    }
  }

  /// Load and play Adhkar audio
  Future<bool> loadAdhkar({
    required String audioUrl,
    required String title,
    required String category,
    bool autoPlay = true,
  }) async {
    // Ensure audio system is initialized (safe for release builds)
    if (!await _ensureInitialized()) {
      debugPrint('❌ loadAdhkar failed: Audio system not initialized');
      return false;
    }
    
    // Double-check handler is available after initialization
    if (_handler == null) {
      debugPrint('❌ loadAdhkar failed: Handler is null after initialization');
      return false;
    }

    // Stop all other audio sources before playing
    await GlobalAudioManager().stopAllExcept('audio_cubit');

    // If a load is in progress, wait for it
    if (_loadCompleter != null && !_loadCompleter!.isCompleted) {
      try {
        await _loadCompleter!.future;
      } catch (_) {}
    }

    _loadCompleter = Completer<void>();

    // Disable skip callbacks for adhkar
    _handler?.onSkipToNext = null;
    _handler?.onSkipToPrevious = null;

    try {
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

      // Get safe reference to handler and player
      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadAdhkar: Handler or player became null');
        emit(state.copyWith(isLoading: false));
        _loadCompleter?.complete();
        return false;
      }

      // Stop current playback
      try {
        if (player.playing) {
          await player.stop();
        }
      } catch (e) {
        debugPrint('⚠️ Error stopping player: $e');
      }

      // CRITICAL: Longer delay for release mode - platform needs time to release resources
      await Future.delayed(const Duration(milliseconds: 150));

      // Set audio URL with explicit error handling for release mode
      try {
        await player.setUrl(audioUrl);
      } catch (e) {
        debugPrint('❌ setUrl failed in loadAdhkar: $e');
        _loadCompleter?.completeError(e);
        emit(state.copyWith(isLoading: false));
        return false;
      }

      // Update notification with adhkar info
      await handler.updateAdhkarInfo(
        title: title,
        category: category,
        duration: player.duration,
      );

      emit(
        state.copyWith(isLoading: false, duration: player.duration),
      );

      if (autoPlay) {
        await handler.play();
      }

      _loadCompleter?.complete();
      return true;
    } catch (e, stack) {
      _loadCompleter?.completeError(e);
      emit(state.copyWith(isLoading: false));
      debugPrint('❌ Adhkar playback error: $e');
      debugPrint('Stack: $stack');
      return false;
    }
  }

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

  /// Play audio
  Future<void> play() async {
    if (_handler == null) {
      debugPrint('⚠️ play() called but handler is null');
      return;
    }
    try {
      await _handler!.play();
    } catch (e) {
      debugPrint('❌ Error in play(): $e');
    }
  }

  /// Pause audio
  Future<void> pause() async {
    if (_handler == null) {
      debugPrint('⚠️ pause() called but handler is null');
      return;
    }
    try {
      await _handler!.pause();
    } catch (e) {
      debugPrint('❌ Error in pause(): $e');
    }
  }

  /// Toggle play/pause
  Future<void> togglePlayPause() async {
    if (state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  /// Stop audio and clear state
  Future<void> stop() async {
    try {
      if (_handler != null) {
        await _handler!.stop();
      }
    } catch (e) {
      debugPrint('❌ Error in stop(): $e');
    }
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
      ),
    );
  }

  /// Seek to position
  Future<void> seek(Duration position) async {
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
  Future<void> seekForward([int seconds = 10]) async {
    final newPosition = state.position + Duration(seconds: seconds);
    final maxPosition = state.duration ?? Duration.zero;
    await seek(newPosition > maxPosition ? maxPosition : newPosition);
  }

  /// Seek backward by seconds
  Future<void> seekBackward([int seconds = 10]) async {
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
