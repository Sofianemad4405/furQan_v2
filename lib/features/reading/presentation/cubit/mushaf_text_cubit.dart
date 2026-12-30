import 'dart:developer' as dev;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/reading/domain/mushaf_text.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_state.dart';

class MushafTextCubit extends Cubit<MushafTextState> {
  int _loadRevision = 0;
  final MushafText repository;

  MushafTextCubit({required this.repository}) : super(const MushafTextState());

  /// Loads a single surah for reading
  /// surahNumber is 1-indexed (1-114), will be converted to 0-indexed internally
  Future<void> loadSurah({
    required int surahNumber,
    int? initialAyahNumber,
  }) async {
    if (isClosed) return;
    final revision = ++_loadRevision;
    dev.log('🕌 MushafTextCubit: Loading surah $surahNumber...');

    emit(
      state.copyWith(
        status: MushafTextStatus.loading,
        initialSurahNumber: surahNumber,
        initialAyahNumber: initialAyahNumber,
        highlightedAyahNumber:
            initialAyahNumber, // Set highlight if starting from specific ayah
      ),
    );

    try {
      // Load all surahs to cache, then get the specific one
      final allSurahs = await repository.loadAllSurahs();
      if (isClosed || revision != _loadRevision) return;

      // Convert 1-indexed surah number to 0-indexed
      final surahIndex = surahNumber - 1;

      if (surahIndex < 0 || surahIndex >= allSurahs.length) {
        throw Exception('Invalid surah number: $surahNumber');
      }

      final surah = allSurahs[surahIndex];
      dev.log(
        '🕌 MushafTextCubit: Loaded surah ${surah.nameEnglish} with ${surah.totalAyahs} ayahs',
      );

      emit(
        state.copyWith(
          status: MushafTextStatus.loaded,
          surahs: [surah], // Only the selected surah
          currentSurah: surah,
          currentPage: 0, // Reset to first page when loading new surah
        ),
      );
    } catch (e, stack) {
      if (isClosed || revision != _loadRevision) return;
      dev.log('🔴 MushafTextCubit Error: $e\n$stack');
      emit(
        state.copyWith(
          status: MushafTextStatus.error,
          errorMessage: 'errors_general',
        ),
      );
    }
  }

  /// Clears the highlighted ayah
  void clearHighlight() {
    emit(state.copyWith(clearHighlight: true));
  }

  /// Sets the highlighted ayah (for audio playback sync)
  void setHighlight(int ayahNumber) {
    emit(state.copyWith(highlightedAyahNumber: ayahNumber));
  }

  /// Selects a single ayah for actions (copy, share, translation)
  void selectAyah(MushafTextAyah ayah) {
    dev.log(
      '🕌 MushafTextCubit: Selected ayah ${ayah.surahNumber}:${ayah.ayahNumber}',
    );
    emit(state.copyWith(selectedAyah: ayah));
  }

  /// Clears the current selection
  void clearSelection() {
    dev.log('🕌 MushafTextCubit: Cleared selection');
    emit(state.copyWith(clearSelectedAyah: true));
  }

  /// Updates font size
  void setFontSize(double size) {
    final clampedSize = size.clamp(18.0, 36.0);
    emit(state.copyWith(fontSize: clampedSize));
  }

  /// Increases font size
  void increaseFontSize() {
    setFontSize(state.fontSize + 2.0);
  }

  /// Decreases font size
  void decreaseFontSize() {
    setFontSize(state.fontSize - 2.0);
  }

  /// Toggle reading mode between scroll and pages
  void toggleReadingMode() {
    final newMode = state.readingMode == MushafReadingMode.scroll
        ? MushafReadingMode.pages
        : MushafReadingMode.scroll;
    emit(state.copyWith(readingMode: newMode, currentPage: 0));
  }

  /// Set reading mode
  void setReadingMode(MushafReadingMode mode) {
    emit(state.copyWith(readingMode: mode, currentPage: 0));
  }

  /// Set current page (for pages mode)
  void setCurrentPage(int page) {
    emit(state.copyWith(currentPage: page));
  }

  /// Go to next page
  void nextPage(int totalPages) {
    if (state.currentPage < totalPages - 1) {
      emit(state.copyWith(currentPage: state.currentPage + 1));
    }
  }

  /// Go to previous page
  void previousPage() {
    if (state.currentPage > 0) {
      emit(state.copyWith(currentPage: state.currentPage - 1));
    }
  }

  /// Load next surah
  Future<void> loadNextSurah() async {
    final currentSurahNumber = state.currentSurah?.surahNumber ?? 1;
    if (currentSurahNumber < 114) {
      await loadSurah(surahNumber: currentSurahNumber + 1);
    }
  }

  /// Load previous surah
  Future<void> loadPreviousSurah() async {
    final currentSurahNumber = state.currentSurah?.surahNumber ?? 1;
    if (currentSurahNumber > 1) {
      await loadSurah(surahNumber: currentSurahNumber - 1);
    }
  }
}
