import 'package:furqan/core/dumb/reading/data/data_source/local/reading_local_data_source.dart';
import '../../domain/models/tafsir_models.dart';
import '../../domain/repositories/tafsir_repository.dart';
import '../datasources/tafsir_local_data_source.dart';

class TafsirRepositoryImpl implements TafsirRepository {
  final TafsirLocalDataSource localDataSource;
  final ReadingLocalDataSource readingLocalDataSource;

  TafsirRepositoryImpl({
    required this.localDataSource,
    required this.readingLocalDataSource,
  });

  @override
  Future<List<TafsirCollection>> getTafsirCollections() {
    return localDataSource.getTafsirCollections();
  }

  @override
  Future<List<GroupedSurahTafsir>> getGroupedSurahs(
    TafsirCollection collection,
  ) async {
    final surahMeta = await readingLocalDataSource.getAllSurahMeta();

    // Group audios by suraId
    final Map<int, List<TafsirAudio>> groupedMap = {};
    for (var audio in collection.audios) {
      if (!groupedMap.containsKey(audio.suraId)) {
        groupedMap[audio.suraId] = [];
      }
      groupedMap[audio.suraId]!.add(audio);
    }

    final List<GroupedSurahTafsir> groupedSurahs = [];

    for (var entry in groupedMap.entries) {
      final suraId = entry.key;
      final audios = entry.value;

      // Find surah metadata
      final meta = surahMeta.firstWhere(
        (m) => int.parse(m.index) == suraId,
        orElse: () =>
            throw Exception('Surah with ID $suraId not found in metadata'),
      );

      groupedSurahs.add(
        GroupedSurahTafsir(
          suraId: suraId,
          suraName: meta.title,
          suraNameArabic: meta.titleAr,
          audios: audios,
          count: audios.length,
        ),
      );
    }

    // Sort by suraId
    groupedSurahs.sort((a, b) => a.suraId.compareTo(b.suraId));

    return groupedSurahs;
  }
}
