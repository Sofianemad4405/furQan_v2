import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/reading/domain/repo/matching_repo.dart';
import 'package:furqan/features/reading/presentation/cubit/matching_ayah_state.dart';

class MatchingAyahCubit extends Cubit<MatchingAyahState> {
  final MatchingRepository matchingRepo;
  final QuranDbDataSource quranDb;

  MatchingAyahCubit({required this.matchingRepo, required this.quranDb})
    : super(MatchingAyahInitial());

  Future<void> loadSimilarAyahs(int surahNo, int ayahNo) async {
    emit(MatchingAyahLoading());
    try {
      final matches = await matchingRepo.getSimilarAyahs(surahNo, ayahNo);

      if (matches.isEmpty) {
        emit(MatchingAyahEmpty());
        return;
      }

      // Fetch text for each match using QuranDbDataSource
      final List<SimilarAyahDisplayModel> displayModels = [];

      for (final match in matches) {
        final parts = match.matchedAyahKey.split(':');
        final matchSurahNo = int.parse(parts[0]);
        final matchAyahNo = int.parse(parts[1]);

        // Fetch ayah directly from Quran database
        final ayahData = await quranDb.getAyah(matchSurahNo, matchAyahNo);

        if (ayahData != null) {
          displayModels.add(
            SimilarAyahDisplayModel(
              matchModel: match,
              surahName: ayahData.surahNameArabic,
              ayahText: ayahData.ayahText,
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
