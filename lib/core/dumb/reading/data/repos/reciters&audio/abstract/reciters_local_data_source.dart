import 'package:furqan/core/dumb/reading/data/models/reciters&audio/reciter_model.dart';

abstract class RecitersLocalDataSource {
  Future<List<ReciterModel>> getReciters({required String languageCode});
}
