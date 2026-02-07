import 'dart:developer' as dev;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/reading/data/repos/uthmani_repository.dart';
import 'package:furqan/features/reading/domain/entities/uthmani_ayah.dart';
import 'package:furqan/features/reading/presentation/cubit/uthmani_state.dart';

/// Cubit for managing Uthmani reading mode state
class UthmaniCubit extends Cubit<UthmaniState> {
  final UthmaniRepository repository;

  UthmaniCubit({required this.repository}) : super(const UthmaniState());

  /// Loads a surah for reading in Uthmani script
  /// surahNumber is 1-indexed (1-114)
  Future<void> loadSurah({
    required int surahNumber,
    int? initialAyahNumber,
  }) async {
    dev.log('📖 UthmaniCubit: Loading surah $surahNumber...');

    emit(
      state.copyWith(
        status: UthmaniStatus.loading,
        initialSurahNumber: surahNumber,
        initialAyahNumber: initialAyahNumber,
        highlightedAyahNumber: initialAyahNumber,
      ),
    );

    try {
      final surah = await repository.loadSurah(surahNumber);

      if (surah == null) {
        throw Exception('Surah $surahNumber not found');
      }

      dev.log(
        '📖 UthmaniCubit: Loaded ${surah.nameEnglish} with ${surah.ayahs.length} ayahs',
      );

      emit(
        state.copyWith(
          status: UthmaniStatus.loaded,
          currentSurah: surah,
          currentAyahIndex: initialAyahNumber != null
              ? (initialAyahNumber - 1).clamp(0, surah.ayahs.length - 1)
              : 0,
        ),
      );
    } catch (e, stack) {
      dev.log('🔴 UthmaniCubit Error: $e\n$stack');
      emit(
        state.copyWith(
          status: UthmaniStatus.error,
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

  /// Go to a specific ayah by index
  void goToAyah(int index) {
    if (state.currentSurah == null) return;
    final clampedIndex = index.clamp(0, state.currentSurah!.ayahs.length - 1);
    emit(state.copyWith(currentAyahIndex: clampedIndex));
  }

  /// Selects a single ayah for actions (copy, share)
  void selectAyah(UthmaniAyah ayah) {
    dev.log(
      '📖 UthmaniCubit: Selected ayah ${ayah.surahNumber}:${ayah.ayahNumber}',
    );
    emit(state.copyWith(selectedAyah: ayah));
  }

  /// Clears the current selection
  void clearSelection() {
    dev.log('📖 UthmaniCubit: Cleared selection');
    emit(state.copyWith(clearSelectedAyah: true));
  }

  /// Updates font size
  void setFontSize(double size) {
    final clampedSize = size.clamp(18.0, 42.0);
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
