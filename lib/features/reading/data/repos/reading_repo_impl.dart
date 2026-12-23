import 'package:furqan/features/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/features/reading/data/data_source/remote/reading_remote_data_source_abstract.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/entities/verse_audio.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';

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
  Future<VerseText?> getAyah(int surahNumber, int ayahNumber) =>
      localDataSource.getAyah(surahNumber, ayahNumber);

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
  Future<VerseAudio> getVerseAudio(
    String surahIndex,
    int verseNumber, {
    String? reciterId,
  }) async {
    // Include reciterId in cache key to support multiple reciters
    final cacheReciterId = reciterId ?? 'default';
    final cacheKey = '${cacheReciterId}_$surahIndex';

    final isCached = await cacheDataSource.isVerseCached(
      surahIndex: cacheKey,
      verseNumber: verseNumber,
    );

    if (isCached) {
      final path = await cacheDataSource.getCachedVersePath(
        surahIndex: cacheKey,
        verseNumber: verseNumber,
      );
      return VerseAudio(verseNumber: verseNumber, path: path);
    }

    final bytes = await remoteDataSource.downloadVerseAudio(
      surahIndex: surahIndex,
      verseNumber: verseNumber,
      reciterId: reciterId,
    );

    final cachedPath = await cacheDataSource.cacheVerseAudio(
      surahIndex: cacheKey,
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
  Future<void> removeVerseAudio(
    String surahIndex,
    int verseNumber, {
    String? reciterId,
  }) async {
    final cacheReciterId = reciterId ?? 'default';
    final cacheKey = '${cacheReciterId}_$surahIndex';

    await cacheDataSource.removeCachedVerse(
      surahIndex: cacheKey,
      verseNumber: verseNumber,
    );
  }
}
