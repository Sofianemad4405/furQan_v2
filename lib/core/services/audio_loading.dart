part of 'audio_cubit.dart';

extension _AudioLoading on AudioCubit {
  Future<bool> _doLoad(_AudioCommand command) async {
    final track = command.track!;
    try {
      if (!await _ensureInitialized() || command != _target) return false;
      final handler = _handler!;
      final player = handler.player;
      final quran = track.audioType == AudioType.quran;
      handler.onSkipToNext = quran ? skipToNextSurah : null;
      handler.onSkipToPrevious = quran ? skipToPreviousSurah : null;
      if (player.playing) await player.stop();
      if (command != _target) return false;
      handler.mediaItem.add(null);
      GlobalAudioManager().stopAllExcept('audio_cubit');

      if (command.isLocalFile) {
        await player.setFilePath(track.audioUrl!);
      } else {
        await player.setUrl(track.audioUrl!);
      }
      if (command != _target) return false;
      if (track.audioType == AudioType.adhkar) {
        await handler.updateAdhkarInfo(
          title: track.adhkarTitle!,
          category: track.adhkarCategory!,
          duration: player.duration,
        );
      } else {
        await handler.updateMediaInfo(
          surahNumber: track.currentSurahNumber,
          surahNameArabic: track.currentSurahNameArabic,
          surahNameEnglish: track.currentSurahName,
          reciterName: track.reciterName,
          duration: player.duration,
        );
      }
      // Artwork generation can finish after the user dismissed playback.
      if (command != _target) {
        handler.mediaItem.add(null);
        return false;
      }
      // just_audio completes play() on pause or completion. Keep the queue free.
      if (command.autoPlay) unawaited(handler.play());
      return true;
    } catch (error, stack) {
      debugPrint('Audio load failed: $error\n$stack');
      return false;
    } finally {
      if (command == _target) {
        _publishLoadState(
          state.copyWith(isLoading: false, duration: player?.duration),
        );
      }
    }
  }
}
