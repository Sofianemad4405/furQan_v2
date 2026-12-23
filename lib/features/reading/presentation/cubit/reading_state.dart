import 'package:furqan/features/reading/domain/reading_status.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';

class ReadingState {
  final ReadingStatus status;
  final Surah? surah;
  final int currentVerseIndex;
  final String? errorMessage;
  final String currentReciterId;

  const ReadingState({
    required this.status,
    this.surah,
    this.currentVerseIndex = 0,
    this.errorMessage,
    this.currentReciterId = RecitationLocalDataSource.defaultReciterId,
  });

  Verse? get currentVerse {
    if (surah == null) return null;
    if (currentVerseIndex < 0 || currentVerseIndex >= surah!.verses.length) {
      return null;
    }
    return surah!.verses[currentVerseIndex];
  }

  /// Get the current reciter info
  LocalReciterInfo? get currentReciter {
    try {
      return RecitationLocalDataSource.availableReciters.firstWhere(
        (r) => r.id == currentReciterId,
      );
    } catch (_) {
      return RecitationLocalDataSource.availableReciters.first;
    }
  }

  ReadingState copyWith({
    ReadingStatus? status,
    Surah? surah,
    int? currentVerseIndex,
    String? errorMessage,
    String? currentReciterId,
    bool clearSurah = false, // New: explicitly clear surah
  }) {
    final newIndex = currentVerseIndex ?? this.currentVerseIndex;
    // Ensure index is never negative
    final safeIndex = newIndex < 0 ? 0 : newIndex;

    return ReadingState(
      status: status ?? this.status,
      surah: clearSurah ? null : (surah ?? this.surah),
      currentVerseIndex: safeIndex,
      errorMessage: errorMessage,
      currentReciterId: currentReciterId ?? this.currentReciterId,
    );
  }
}
