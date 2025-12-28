import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/dumb/reading/data/enums/enums.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/repo/use_cases/get_surah_use_case.dart';
import 'package:furqan/core/dumb/reading/domain/repo/use_cases/get_verse_audio_usecase.dart';
import 'package:furqan/core/dumb/reading/domain/repo/use_cases/toggle_verse_like_usecase.dart';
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
    dev.log('🔵 loadSurah called for surah: $surahIndex');
    dev.log(
      '🔵 Current state BEFORE: index=${state.currentVerseIndex}, surah=${state.surah?.index}',
    );

    // 🔴 DON'T clear surah here (avoid UI crash)
    emit(
      state.copyWith(
        status: ReadingStatus.loading,
        currentVerseIndex: 0,
        errorMessage: null,
      ),
    );

    dev.log('🔵 State AFTER reset: index=${state.currentVerseIndex}');

    try {
      final surah = await getSurahUseCase(surahIndex);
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
      dev.log('🔴 Error loading surah: $e');
      emit(
        state.copyWith(status: ReadingStatus.error, errorMessage: e.toString()),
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

  /// Toggle Like (Optimistic)
  Future<void> toggleLike() async {
    final surah = state.surah;
    final verse = state.currentVerse;

    if (surah == null || verse == null) return;

    final verseIndex = state.currentVerseIndex;
    final verseNumber = verseIndex + 1;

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

    // 2️⃣ sync مع Supabase
    await toggleVerseLikeUseCase(
      surahIndex: surah.index,
      verseNumber: verseNumber,
    );
  }

  /// جلب صوت آية
  Future<VerseAudio?> getVerseAudio(String surahIndex, int verseNumber) async {
    if (state.surah == null || state.currentVerse == null) {
      return null;
    }

    return await getVerseAudioUseCase(surahIndex, verseNumber);
  }
}
