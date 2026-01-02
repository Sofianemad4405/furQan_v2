import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/zikr_item_entity.dart';

/// Repository interface for azkar operations
abstract class AzkarRepository {
  /// Get all azkar categories
  Future<List<AzkarCategoryEntity>> getCategories({required String locale});

  /// Get azkar items for a specific category
  /// Uses cache if available, otherwise fetches from API and caches
  Future<List<ZikrItemEntity>> getAzkarItems({
    required int categoryId,
    required String locale,
    bool forceRefresh = false,
  });

  /// Clear the cache
  Future<void> clearCache();
}
