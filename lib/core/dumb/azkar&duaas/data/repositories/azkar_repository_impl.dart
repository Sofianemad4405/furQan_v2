import 'package:furqan/core/dumb/azkar&duaas/data/data_sources/azkar_cache_data_source.dart';
import 'package:furqan/core/dumb/azkar&duaas/data/data_sources/azkar_local_data_source.dart';
import 'package:furqan/core/dumb/azkar&duaas/data/data_sources/azkar_remote_data_source.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/repositories/azkar_repository.dart';

/// Implementation of AzkarRepository
class AzkarRepositoryImpl implements AzkarRepository {
  final AzkarLocalDataSource localDataSource;
  final AzkarRemoteDataSource remoteDataSource;
  final AzkarCacheDataSource cacheDataSource;

  /// Cache validity duration (24 hours)
  static const Duration cacheValidity = Duration(hours: 24);

  AzkarRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.cacheDataSource,
  });

  @override
  Future<List<AzkarCategoryEntity>> getCategories({
    required String locale,
  }) async {
    final categories = await localDataSource.getAzkarCategories(locale: locale);
    return categories.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<ZikrItemEntity>> getAzkarItems({
    required int categoryId,
    required String locale,
    bool forceRefresh = false,
  }) async {
    try {
      // Always try local first as requested by user
      final localItems = await localDataSource.getAzkarItems(
        categoryId: categoryId,
        locale: locale,
      );
      if (localItems.isNotEmpty) {
        return localItems.map((model) => model.toEntity()).toList();
      }
    } catch (e) {
      // Log error or handle it
      print('Local azkar fetch failed for category $categoryId: $e');
    }

    // Fallback to cache or remote if local fails (optional, but keeps app robust)
    if (!forceRefresh) {
      final isCached = await cacheDataSource.isCategoryCached(
        categoryId: categoryId,
        locale: locale,
      );

      if (isCached) {
        final cachedItems = await cacheDataSource.getCachedAzkarItems(
          categoryId: categoryId,
          locale: locale,
        );
        return cachedItems.map((model) => model.toEntity()).toList();
      }
    }

    // Fetch from remote as a last resort
    final remoteItems = await remoteDataSource.getAzkarItems(
      categoryId: categoryId,
      locale: locale,
    );

    // Cache the fetched items
    await cacheDataSource.cacheAzkarItems(
      categoryId: categoryId,
      locale: locale,
      items: remoteItems,
    );

    return remoteItems.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> clearCache() async {
    await cacheDataSource.clearCache();
  }
}
