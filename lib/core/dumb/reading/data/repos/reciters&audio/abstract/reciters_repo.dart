import 'package:furqan/core/dumb/reading/data/models/reciters&audio/reciter_model.dart';

abstract class RecitersRepository {
  Future<List<ReciterModel>> getAllReciters();

  Future<List<ReciterModel>> searchReciters(String query);

  Future<ReciterModel?> getDefaultReciter();

  Future<void> setDefaultReciter(ReciterModel reciter);

  bool isReciterAvailableForSurah({
    required ReciterModel reciter,
    required int surahNumber,
  });
}
