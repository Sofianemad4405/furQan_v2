import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'notification_artwork_generator.dart';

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
