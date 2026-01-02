import 'package:furqan/core/dumb/azkar&duaas/data/models/zikr_item_model.dart';

/// Abstract class for remote data source (fetching from API)
abstract class AzkarRemoteDataSource {
  /// Fetch azkar items for a specific category from the API
  Future<List<ZikrItemModel>> getAzkarItems({
    required int categoryId,
    required String locale,
  });
}
