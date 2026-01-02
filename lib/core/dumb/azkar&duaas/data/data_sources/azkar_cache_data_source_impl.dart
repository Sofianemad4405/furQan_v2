import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/dumb/azkar&duaas/data/data_sources/azkar_cache_data_source.dart';
import 'package:furqan/core/dumb/azkar&duaas/data/models/zikr_item_model.dart';

/// Implementation of cache data source using SharedPreferences
class AzkarCacheDataSourceImpl implements AzkarCacheDataSource {
  final SharedPreferences sharedPreferences;

  static const String _cachePrefix = 'azkar_cache_';
  static const String _timestampPrefix = 'azkar_timestamp_';

  AzkarCacheDataSourceImpl({required this.sharedPreferences});

  String _getCacheKey(int categoryId, String locale) {
    return '$_cachePrefix${locale}_$categoryId';
  }

  String _getTimestampKey(int categoryId, String locale) {
    return '$_timestampPrefix${locale}_$categoryId';
  }

  @override
  Future<bool> isCategoryCached({
    required int categoryId,
    required String locale,
  }) async {
    final key = _getCacheKey(categoryId, locale);
    return sharedPreferences.containsKey(key);
  }

  @override
  Future<List<ZikrItemModel>> getCachedAzkarItems({
    required int categoryId,
    required String locale,
  }) async {
    final key = _getCacheKey(categoryId, locale);
    final jsonString = sharedPreferences.getString(key);

    if (jsonString == null) {
      return [];
    }

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList
        .map((json) => ZikrItemModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> cacheAzkarItems({
    required int categoryId,
    required String locale,
    required List<ZikrItemModel> items,
  }) async {
    final key = _getCacheKey(categoryId, locale);
    final timestampKey = _getTimestampKey(categoryId, locale);

    final jsonList = items.map((item) => item.toJson()).toList();
    final jsonString = json.encode(jsonList);

    await sharedPreferences.setString(key, jsonString);
    await sharedPreferences.setInt(
      timestampKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  @override
  Future<void> clearCache() async {
    final keys = sharedPreferences.getKeys();
    for (final key in keys) {
      if (key.startsWith(_cachePrefix) || key.startsWith(_timestampPrefix)) {
        await sharedPreferences.remove(key);
      }
    }
  }

  @override
  Future<DateTime?> getCacheTimestamp({
    required int categoryId,
    required String locale,
  }) async {
    final key = _getTimestampKey(categoryId, locale);
    final timestamp = sharedPreferences.getInt(key);

    if (timestamp == null) {
      return null;
    }

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }
}
