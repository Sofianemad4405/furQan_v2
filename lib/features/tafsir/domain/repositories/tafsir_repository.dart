import '../models/tafsir_models.dart';

abstract class TafsirRepository {
  Future<List<TafsirCollection>> getTafsirCollections();
  Future<List<GroupedSurahTafsir>> getGroupedSurahs(
    TafsirCollection collection,
  );
}
