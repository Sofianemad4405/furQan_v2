import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/reading/domain/reading_status.dart';
import 'package:furqan/features/reading/domain/reciter_downloads.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_surah_use_case.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_verse_audio_usecase.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/toggle_verse_like_usecase.dart';
import 'dart:developer' as dev;

import '../../domain/entities/verse_audio.dart';
import 'reading_state.dart';

class ReadingCubit extends Cubit<ReadingState> {
  final GetSurahUseCase getSurahUseCase;
  final GetVerseAudioUseCase getVerseAudioUseCase;
  final ToggleVerseLikeUseCase toggleVerseLikeUseCase;

  ReadingCubit({
    required this.getSurahUseCase,
    required this.getVerseAudioUseCase,
    required this.toggleVerseLikeUseCase,
  }) : super(const ReadingState(status: ReadingStatus.initial));

  /// تحميل السورة
  Future<void> loadSurah(String surahIndex) async {
    if (isClosed) return;
    dev.log('🔵 loadSurah called for surah: $surahIndex');
    dev.log(
      '🔵 Current state BEFORE: index=${state.currentVerseIndex}, surah=${state.surah?.index}',
    );

    // 🔴 Clear old surah when loading new one to prevent showing stale data
    emit(
      state.copyWith(
        status: ReadingStatus.loading,
        currentVerseIndex: 0,
        errorMessage: null,
        clearSurah: true, // Clear old surah!
      ),
    );

    dev.log(
      '🔵 State AFTER reset: index=${state.currentVerseIndex}, surah=${state.surah}',
    );

    try {
      final surah = await getSurahUseCase(surahIndex);
      if (isClosed) return;
      dev.log(
        '🔵 Surah loaded: ${surah.index}, verses: ${surah.verses.length}',
      );

      emit(
        ReadingState(
          status: ReadingStatus.loaded,
          surah: surah,
          currentVerseIndex: 0,
          errorMessage: null,
        ),
      );

      dev.log(
        '🔵 State AFTER emit: index=${state.currentVerseIndex}, surah=${state.surah?.index}',
      );
    } catch (e) {
      if (isClosed) return;
      dev.log('🔴 Error loading surah: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(
        state.copyWith(status: ReadingStatus.error, errorMessage: errorMessage),
      );
    }
  }

  /// الآية اللي بعدها
  void nextVerse() {
    if (state.surah == null) return;

    final nextIndex = state.currentVerseIndex + 1;

    if (nextIndex < state.surah!.verses.length) {
      emit(state.copyWith(currentVerseIndex: nextIndex));
    }
  }

  /// الآية اللي قبلها
  void previousVerse() {
    if (state.surah == null) return;

    final prevIndex = state.currentVerseIndex - 1;

    if (prevIndex >= 0) {
      emit(state.copyWith(currentVerseIndex: prevIndex));
    }
  }

  /// الذهاب لآية معينة
  void goToVerse(int index) {
    if (state.surah == null) return;

    final clampedIndex = index.clamp(0, state.surah!.verses.length - 1);
    emit(state.copyWith(currentVerseIndex: clampedIndex));
  }

  /// Toggle Like (Optimistic)
  Future<void> toggleLike([int? index]) async {
    final surah = state.surah;
    if (surah == null) return;

    final verseIndex = index ?? state.currentVerseIndex;

    if (verseIndex < 0 || verseIndex >= surah.verses.length) return;

    final verse = surah.verses[verseIndex];
    final verseNumber =
        verse.verseNumber; // Use the actual verseNumber from entity

    // 1️⃣ optimistic update
    final updatedVerse = verse.copyWith(isLiked: !verse.isLiked);

    final updatedVerses = [...surah.verses];
    updatedVerses[verseIndex] = updatedVerse;

    final updatedSurah = Surah(
      index: surah.index,
      name: surah.name,
      verses: updatedVerses,
      count: surah.count,
    );

    // Emit updated state immediately for UI
    emit(state.copyWith(surah: updatedSurah));

    // 2️⃣ sync مع Local DB
    await toggleVerseLikeUseCase(
      surahIndex: surah.index,
      verseNumber: verseNumber,
    );
  }

  /// جلب صوت آية
  /// Note: verseNumber should be 1-indexed (matching audio file naming: 001.mp3, 002.mp3, etc.)
  Future<VerseAudio?> getVerseAudio(String surahIndex, int verseNumber) async {
    dev.log(
      '🎵 getVerseAudio called: surah=$surahIndex, verse=$verseNumber, reciter=${state.currentReciterId}',
    );
    dev.log(
      '🎵 Current state: surah=${state.surah?.index}, currentVerse=${state.currentVerse}',
    );

    if (state.surah == null) {
      dev.log('🎵 getVerseAudio: surah is null, returning null');
      return null;
    }

    try {
      final audio = await getVerseAudioUseCase(
        surahIndex,
        verseNumber,
        reciterId: state.currentReciterId,
      );
      dev.log('🎵 getVerseAudio: got audio path=${audio.path}');
      return audio;
    } catch (e) {
      dev.log('🎵 getVerseAudio ERROR: $e');
      return null;
    }
  }

  /// Change the current reciter
  void setReciter(String reciterId) {
    dev.log('🎙️ Changing reciter to: $reciterId');
    emit(state.copyWith(currentReciterId: reciterId));
  }

  /// Get all available reciters
  List<LocalReciterInfo> getAvailableReciters() {
    return ReciterDownloads.availableReciters;
  }
}
