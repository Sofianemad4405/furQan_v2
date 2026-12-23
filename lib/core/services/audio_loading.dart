part of 'audio_cubit.dart';

extension _AudioLoading on AudioCubit {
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
        _publishLoadState(state.copyWith(isLoading: false));
        return false;
      }

      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadSurah: Handler or player is null');
        _publishLoadState(state.copyWith(isLoading: false));
        return false;
      }

      // Check if target changed (rapid button presses)
      if (_targetSurahNumber != surahNumber) {
        _publishLoadState(state.copyWith(isLoading: false));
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
        _publishLoadState(state.copyWith(isLoading: false));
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

      _publishLoadState(state.copyWith(isLoading: false, duration: player.duration));

      if (autoPlay) {
        // just_audio completes play() on pause or completion. Keep the queue free.
        unawaited(handler.play());
      }

      return true;
    } catch (e, stack) {
      debugPrint('❌ Playback error: $e');
      debugPrint('Stack: $stack');
      _publishLoadState(state.copyWith(isLoading: false));
      return false;
    }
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
        _publishLoadState(state.copyWith(isLoading: false));
        return false;
      }

      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadTafsir: Handler or player is null');
        _publishLoadState(state.copyWith(isLoading: false));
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

      _publishLoadState(state.copyWith(isLoading: false, duration: player.duration));

      if (autoPlay) {
        // just_audio completes play() on pause or completion. Keep the queue free.
        unawaited(handler.play());
      }

      return true;
    } catch (e, stack) {
      debugPrint('❌ Tafsir playback error: $e');
      debugPrint('Stack: $stack');
      _publishLoadState(state.copyWith(isLoading: false));
      return false;
    }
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
        _publishLoadState(state.copyWith(isLoading: false));
        return false;
      }

      final handler = _handler;
      final player = handler?.player;
      if (handler == null || player == null) {
        debugPrint('❌ loadAdhkar: Handler or player is null');
        _publishLoadState(state.copyWith(isLoading: false));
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

      _publishLoadState(state.copyWith(isLoading: false, duration: player.duration));

      if (autoPlay) {
        // just_audio completes play() on pause or completion. Keep the queue free.
        unawaited(handler.play());
      }

      return true;
    } catch (e, stack) {
      debugPrint('❌ Adhkar playback error: $e');
      debugPrint('Stack: $stack');
      _publishLoadState(state.copyWith(isLoading: false));
      return false;
    }
  }
}
