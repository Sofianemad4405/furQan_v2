import 'package:furqan/core/dumb/reading/data/enums/enums.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/verse.dart';

class ReadingState {
  final ReadingStatus status;
  final Surah? surah;
  final int currentVerseIndex;
  final String? errorMessage;

  const ReadingState({
    required this.status,
    this.surah,
    this.currentVerseIndex = 0,
    this.errorMessage,
  });

  Verse? get currentVerse {
    if (surah == null) return null;
    if (currentVerseIndex < 0 || currentVerseIndex >= surah!.verses.length) {
      return null;
    }
    return surah!.verses[currentVerseIndex];
  }

  ReadingState copyWith({
    ReadingStatus? status,
    Surah? surah,
    int? currentVerseIndex,
    String? errorMessage,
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
    );
  }
}
