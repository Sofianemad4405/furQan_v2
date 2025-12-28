import 'package:furqan/core/dumb/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/core/dumb/reading/data/data_source/remote/liked_ayahs_remote_data_source.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah_meta.dart';
import 'package:furqan/core/dumb/reading/domain/entities/verse_audio.dart';
import 'package:furqan/core/dumb/reading/domain/repo/reading_repo.dart';

class ReadingRepositoryImpl implements ReadingRepository {
  final ReadingLocalDataSource localDataSource;
  final LikedAyahsRemoteDataSource remoteDataSource;

  ReadingRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Surah> getSurah(String surahIndex) async {
    final model = await localDataSource.getSurah(surahIndex);

    return Surah(
      index: model.index,
      name: model.name,
      verses: model.verses.map((v) => v.toVerse()).toList(),
      count: model.count,
    );
  }

  @override
  Future<VerseAudio> getVerseAudio(String surahIndex, int verseNumber) async {
    final model = await localDataSource.getVerseAudio(surahIndex, verseNumber);

    return VerseAudio(verseNumber: model.verseNumber, path: model.path);
  }

  @override
  Future<List<SurahMeta>> getAllSurahMeta() async {
    final models = await localDataSource.getAllSurahMeta();

    return models
        .map(
          (m) => SurahMeta(
            index: m.index,
            count: m.count,
            place: m.place,
            type: m.type,
            title: m.title,
            titleAr: m.titleAr,
            titleEn: m.titleEn,
          ),
        )
        .toList();
  }
}
