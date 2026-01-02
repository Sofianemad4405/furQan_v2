import 'package:furqan/core/dumb/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';
import 'package:furqan/core/dumb/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/core/dumb/reading/data/data_source/remote/reading_remote_data_source_abstract.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah_meta.dart';
import 'package:furqan/core/dumb/reading/domain/entities/verse_audio.dart';
import 'package:furqan/core/dumb/reading/domain/repo/reading_repo.dart';

class ReadingRepositoryImpl implements ReadingRepository {
  final ReadingLocalDataSource localDataSource;
  final ReadingRemoteDataSource remoteDataSource;
  final ReadingCacheDataSource cacheDataSource;

  ReadingRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.cacheDataSource,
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
    final isCached = await cacheDataSource.isVerseCached(
      surahIndex: surahIndex,
      verseNumber: verseNumber,
    );

    if (isCached) {
      final path = await cacheDataSource.getCachedVersePath(
        surahIndex: surahIndex,
        verseNumber: verseNumber,
      );
      return VerseAudio(verseNumber: verseNumber, path: path);
    }

    final bytes = await remoteDataSource.downloadVerseAudio(
      surahIndex: surahIndex,
      verseNumber: verseNumber,
    );

    final cachedPath = await cacheDataSource.cacheVerseAudio(
      surahIndex: surahIndex,
      verseNumber: verseNumber,
      bytes: bytes,
    );

    return VerseAudio(verseNumber: verseNumber, path: cachedPath);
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

  @override
  Future<void> removeVerseAudio(String surahIndex, int verseNumber) async {
    await cacheDataSource.removeCachedVerse(
      surahIndex: surahIndex,
      verseNumber: verseNumber,
    );
  }
}
