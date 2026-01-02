import 'package:furqan/core/dumb/azkar&duaas/data/models/zikr_item_model.dart';

/// Abstract class for caching azkar data
abstract class AzkarCacheDataSource {
  /// Check if azkar items for a category are cached
  Future<bool> isCategoryCached({
    required int categoryId,
    required String locale,
  });

  /// Get cached azkar items for a category
  Future<List<ZikrItemModel>> getCachedAzkarItems({
    required int categoryId,
    required String locale,
  });

  /// Cache azkar items for a category
  Future<void> cacheAzkarItems({
    required int categoryId,
    required String locale,
    required List<ZikrItemModel> items,
  });

  /// Clear all cached data
  Future<void> clearCache();

  /// Get cache timestamp for a category
  Future<DateTime?> getCacheTimestamp({
    required int categoryId,
    required String locale,
  });
}
