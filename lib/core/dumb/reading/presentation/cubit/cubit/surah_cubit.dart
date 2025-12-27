import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/dumb/reading/data/repos/surahs/abstract/liked_verse_repo.dart';
import 'package:furqan/core/dumb/reading/data/repos/surahs/abstract/surah_repo.dart';
import 'package:furqan/core/dumb/reading/domain/factories/surah_view_factory.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/cubit/surah_state.dart';

class SurahCubit extends Cubit<SurahState> {
  final SurahRepository repo;
  final LikedVerseRepository likedRepo;

  SurahCubit(this.repo, this.likedRepo) : super(const SurahState());

  Future<void> loadSurah(String index) async {
    emit(const SurahState(isLoading: true));

    final text = await repo.getSurahText(index);
    final translation = await repo.getSurahTranslation(index);
    final audio = await repo.getSurahAudio(index);

    final surah = SurahViewFactory.build(
      text: text,
      translation: translation,
      audio: audio,
      likedRepo: likedRepo,
    );

    emit(SurahState(surah: surah));
  }

  void toggleLike(String surahIndex, String verseKey) async {
    final verseId = '$surahIndex:$verseKey';

    if (likedRepo.isLiked(verseId)) {
      await likedRepo.unlike(verseId);
    } else {
      await likedRepo.like(verseId);
    }

    // reload same surah to reflect state
    final currentSurah = state.surah;
    if (currentSurah != null) {
      loadSurah(currentSurah.index);
    }
  }
}
