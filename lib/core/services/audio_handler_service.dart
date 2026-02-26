import 'dart:async';
import 'dart:developer';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

/// Quran Audio Handler for system media controls
///
/// This handler integrates with the system notification bar and lock screen
/// to provide professional media playback controls similar to Spotify/WhatsApp.
class QuranAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  // Stream subscriptions
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<int?>? _currentIndexSubscription;

  // Current media info
  // String _currentSurahName = ''; // Unused
  // String _currentReciterName = ''; // Unused
  int _currentSurahNumber = 1;

  /// Get the underlying audio player for direct control
  AudioPlayer get player => _player;

  QuranAudioHandler() {
    _init();
  }

  Future<void> _init() async {
    // Listen to position changes
    _positionSubscription = _player.positionStream.listen((position) {
      playbackState.add(playbackState.value.copyWith(updatePosition: position));
    });

    // Listen to duration changes
    _durationSubscription = _player.durationStream.listen((duration) {
      final currentItem = mediaItem.value;
      if (currentItem != null && duration != null) {
        mediaItem.add(currentItem.copyWith(duration: duration));
      }
    });

    // Listen to player state changes
    _playerStateSubscription = _player.playerStateStream.listen((state) {
      _updatePlaybackState();
    });

    // Initial playback state
    _updatePlaybackState();
  }

  void _updatePlaybackState() {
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

  /// Set media item and start playback for a Quran surah
  Future<void> playQuranSurah({
    required String audioUrl,
    required int surahNumber,
    required String surahNameArabic,
    required String surahNameEnglish,
    required String reciterName,
    String? artworkUrl,
  }) async {
    _currentSurahNumber = surahNumber;
    // _currentSurahName = surahNameArabic; // Field unused
    // _currentReciterName = reciterName; // Field unused

    // Create media item for notification
    final item = MediaItem(
      id: 'surah_$surahNumber',
      album: reciterName,
      title: '$surahNumber. $surahNameArabic',
      artist: reciterName,
      artUri: artworkUrl != null ? Uri.parse(artworkUrl) : null,
      extras: {
        'surahNumber': surahNumber,
        'surahNameArabic': surahNameArabic,
        'surahNameEnglish': surahNameEnglish,
      },
    );

    // Add to media item stream
    mediaItem.add(item);

    try {
      await _player.setUrl(audioUrl);
      await _player.play();
      log('🎵 Playing: $surahNameArabic by $reciterName');
    } catch (e) {
      log('🔴 Error playing audio: $e');
      rethrow;
    }
  }

  /// Update current surah info (for when switching surahs in playlist)
  void updateMediaInfo({
    required int surahNumber,
    required String surahNameArabic,
    required String surahNameEnglish,
    required String reciterName,
    Duration? duration,
    String? artworkUrl,
  }) {
    _currentSurahNumber = surahNumber;
    // _currentSurahName = surahNameArabic; // Field unused
    // _currentReciterName = reciterName; // Field unused

    final item = MediaItem(
      id: 'surah_$surahNumber',
      album: reciterName,
      title: '$surahNumber. $surahNameArabic',
      artist: reciterName,
      duration: duration,
      artUri: artworkUrl != null ? Uri.parse(artworkUrl) : null,
      extras: {
        'surahNumber': surahNumber,
        'surahNameArabic': surahNameArabic,
        'surahNameEnglish': surahNameEnglish,
      },
    );

    mediaItem.add(item);
  }

  // ========== BaseAudioHandler overrides ==========

  @override
  Future<void> play() async {
    await _player.play();
  }

  @override
  Future<void> pause() async {
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    playbackState.add(
      playbackState.value.copyWith(
        processingState: AudioProcessingState.idle,
        playing: false,
      ),
    );
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  Future<void> skipToNext() async {
    // Emit event for UI to handle surah switching
    customEvent.add({
      'action': 'skipToNext',
      'surahNumber': _currentSurahNumber,
    });
  }

  @override
  Future<void> skipToPrevious() async {
    // Emit event for UI to handle surah switching
    customEvent.add({
      'action': 'skipToPrevious',
      'surahNumber': _currentSurahNumber,
    });
  }

  @override
  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    switch (repeatMode) {
      case AudioServiceRepeatMode.none:
        await _player.setLoopMode(LoopMode.off);
        break;
      case AudioServiceRepeatMode.one:
        await _player.setLoopMode(LoopMode.one);
        break;
      case AudioServiceRepeatMode.all:
      case AudioServiceRepeatMode.group:
        await _player.setLoopMode(LoopMode.all);
        break;
    }
  }

  // ========== Custom actions ==========

  /// Fast forward by 10 seconds
  @override
  Future<void> fastForward() async {
    final newPosition = _player.position + const Duration(seconds: 10);
    final duration = _player.duration;
    if (duration != null && newPosition < duration) {
      await _player.seek(newPosition);
    } else if (duration != null) {
      await _player.seek(duration);
    }
  }

  /// Rewind by 10 seconds
  @override
  Future<void> rewind() async {
    final newPosition = _player.position - const Duration(seconds: 10);
    if (newPosition > Duration.zero) {
      await _player.seek(newPosition);
    } else {
      await _player.seek(Duration.zero);
    }
  }

  /// Get current position
  Duration get position => _player.position;

  /// Get current duration
  Duration? get duration => _player.duration;

  /// Check if playing
  bool get isPlaying => _player.playing;

  /// Get player state stream
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;

  /// Get position stream
  Stream<Duration> get positionStream => _player.positionStream;

  /// Get duration stream
  Stream<Duration?> get durationStream => _player.durationStream;

  /// Get buffered position stream
  Stream<Duration> get bufferedPositionStream => _player.bufferedPositionStream;

  /// Dispose resources
  Future<void> dispose() async {
    await _positionSubscription?.cancel();
    await _durationSubscription?.cancel();
    await _playerStateSubscription?.cancel();
    await _currentIndexSubscription?.cancel();
    await _player.dispose();
  }
}

/// Singleton instance for the audio handler
QuranAudioHandler? _audioHandler;

/// Initialize the audio service
Future<QuranAudioHandler> initAudioService() async {
  if (_audioHandler != null) return _audioHandler!;

  _audioHandler = await AudioService.init(
    builder: () => QuranAudioHandler(),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.furqan.quran.audio',
      androidNotificationChannelName: 'Quran Audio',
      androidNotificationChannelDescription:
          'Audio playback for Quran recitation',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: false,
      androidNotificationIcon: 'drawable/ic_notification',
      fastForwardInterval: const Duration(seconds: 10),
      rewindInterval: const Duration(seconds: 10),
    ),
  );

  return _audioHandler!;
}

/// Get the audio handler (returns null if not initialized)
QuranAudioHandler? get audioHandler => _audioHandler;
