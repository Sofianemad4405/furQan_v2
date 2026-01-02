import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:furqan/core/dumb/azkar&duaas/data/data_sources/azkar_local_data_source.dart';
import 'package:furqan/core/dumb/azkar&duaas/data/models/azkar_category_model.dart';

/// Implementation of local data source for azkar
class AzkarLocalDataSourceImpl implements AzkarLocalDataSource {
  @override
  Future<List<AzkarCategoryModel>> getAzkarCategories({
    required String locale,
  }) async {
    // Determine which JSON file to load based on locale
    final String fileName = locale == 'ar' ? 'ar_azkar.json' : 'en_azkar.json';
    final String jsonString = await rootBundle.loadString(
      'assets/quran/$fileName',
    );

    final Map<String, dynamic> jsonMap = json.decode(jsonString);

    // The JSON has a single key that contains the array of categories
    // Arabic: "العربية", English: "English"
    final String key = locale == 'ar' ? 'العربية' : 'English';
    final List<dynamic> categoriesList = jsonMap[key] as List<dynamic>;

    return categoriesList
        .map(
          (json) => AzkarCategoryModel.fromJson(json as Map<String, dynamic>),
        )
        .toList();
  }
}
