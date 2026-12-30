import 'dart:developer' as dev;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/reading/domain/entities/tajweed_surah.dart';
import 'package:furqan/features/reading/domain/entities/tajweed_ayah.dart';
import 'package:furqan/features/reading/presentation/cubit/tajweed_state.dart';

/// Cubit for managing Tajweed reading mode state
class TajweedCubit extends Cubit<TajweedState> {
  int _loadRevision = 0;
  final Future<TajweedSurah?> Function(int) load;

  TajweedCubit({required this.load}) : super(const TajweedState());

  /// Loads a surah for reading with Tajweed markers
  /// surahNumber is 1-indexed (1-114)
  Future<void> loadSurah({
    required int surahNumber,
    int? initialAyahNumber,
  }) async {
    if (isClosed) return;
    final revision = ++_loadRevision;
    dev.log('📖 TajweedCubit: Loading surah $surahNumber...');

    emit(
      state.copyWith(
        status: TajweedStatus.loading,
        initialSurahNumber: surahNumber,
        initialAyahNumber: initialAyahNumber,
        highlightedAyahNumber: initialAyahNumber,
      ),
    );

    try {
      final surah = await load(surahNumber);
      if (isClosed || revision != _loadRevision) return;

      if (surah == null) {
        throw Exception('Surah $surahNumber not found');
      }

      dev.log(
        '📖 TajweedCubit: Loaded ${surah.nameEnglish} with ${surah.ayahs.length} ayahs',
      );

      emit(
        state.copyWith(
          status: TajweedStatus.loaded,
          currentSurah: surah,
          currentAyahIndex: initialAyahNumber != null
              ? (initialAyahNumber - 1).clamp(0, surah.ayahs.length - 1)
              : 0,
        ),
      );
    } catch (e, stack) {
      if (isClosed || revision != _loadRevision) return;
      dev.log('🔴 TajweedCubit Error: $e\n$stack');
      emit(
        state.copyWith(
          status: TajweedStatus.error,
          errorMessage: 'errors_general',
        ),
      );
    }
  }

  /// Select an ayah
  void selectAyah(TajweedAyah ayah) {
    emit(state.copyWith(selectedAyah: ayah));
  }

  /// Clear selection
  void clearSelection() {
    emit(state.copyWith(clearSelectedAyah: true));
  }

  /// Update font size
  void setFontSize(double size) {
    final clampedSize = size.clamp(18.0, 40.0);
    emit(state.copyWith(fontSize: clampedSize));
  }

  /// Increase font size
  void increaseFontSize() {
    setFontSize(state.fontSize + 2.0);
  }

  /// Decrease font size
  void decreaseFontSize() {
    setFontSize(state.fontSize - 2.0);
  }

  /// Clear highlight (e.g., after search)
  void clearHighlight() {
    emit(state.copyWith(clearHighlight: true));
  }

  /// Set highlighted ayah (e.g., from search)
  void setHighlightedAyah(int? ayahNumber) {
    emit(
      state.copyWith(
        highlightedAyahNumber: ayahNumber,
        clearHighlight: ayahNumber == null,
      ),
    );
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
    final currentSurahNumber = state.currentSurah?.surahNumber ?? 2;
    if (currentSurahNumber > 1) {
      await loadSurah(surahNumber: currentSurahNumber - 1);
    }
  }
}
