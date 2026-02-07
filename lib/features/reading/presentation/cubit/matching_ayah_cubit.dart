import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:furqan/features/reading/domain/repo/matching_repo.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'package:furqan/features/reading/presentation/cubit/matching_ayah_state.dart';

class MatchingAyahCubit extends Cubit<MatchingAyahState> {
  final MatchingRepository matchingRepo;
  final ReadingRepository readingRepo;

  MatchingAyahCubit({required this.matchingRepo, required this.readingRepo})
    : super(MatchingAyahInitial());

  Future<void> loadSimilarAyahs(int surahNo, int ayahNo) async {
    emit(MatchingAyahLoading());
    try {
      final matches = await matchingRepo.getSimilarAyahs(surahNo, ayahNo);

      if (matches.isEmpty) {
        emit(MatchingAyahEmpty());
        return;
      }

      // Fetch text for each match
      final List<SimilarAyahDisplayModel> displayModels = [];

      for (final match in matches) {
        final parts = match.matchedAyahKey.split(':');
        final matchSurahNo = int.parse(parts[0]);
        final matchAyahNo = int.parse(parts[1]);

        // Fetch surah text
        // Optimization: Use a cache if we query same Surah multiple times?
        // For now, load on demand. ReadingLocalDataSource caches somewhat? No.
        // ReadingRepo loads full Surah.
        final surah = await readingRepo.getSurah(matchSurahNo.toString());

        // Get ayah text
        // Surah verses list is 0-indexed
        if (matchAyahNo <= surah.verses.length) {
          final verse = surah.verses[matchAyahNo - 1];
          displayModels.add(
            SimilarAyahDisplayModel(
              matchModel: match,
              surahName: surah
                  .name, // Usually english name from Repo? Use localized if available
              // Use meta for localized name
              ayahText: verse.text,
              surahNumber: matchSurahNo,
              ayahNumber: matchAyahNo,
            ),
          );
        }
      }

      emit(MatchingAyahLoaded(displayModels));
    } catch (e) {
      emit(MatchingAyahError(e.toString()));
    }
  }
}
