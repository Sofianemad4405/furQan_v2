import 'package:furqan/core/dumb/azkar&duaas/data/models/azkar_category_model.dart';
import 'package:furqan/core/dumb/azkar&duaas/data/models/zikr_item_model.dart';

/// Abstract class for local data source (loading from assets)
abstract class AzkarLocalDataSource {
  /// Get all azkar categories based on locale
  Future<List<AzkarCategoryModel>> getAzkarCategories({required String locale});

  /// Get azkar items for a specific category from local assets
  Future<List<ZikrItemModel>> getAzkarItems({
    required int categoryId,
    required String locale,
  });
}
