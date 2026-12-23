import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_local_data_source.dart';
import 'package:furqan/features/azkar_duaas/data/models/azkar_category_model.dart';
import 'package:furqan/features/azkar_duaas/data/models/zikr_item_model.dart';
import 'package:furqan/features/azkar_duaas/domain/azkar_morning_evening_splitter.dart';

/// Implementation of local data source for azkar
class AzkarLocalDataSourceImpl implements AzkarLocalDataSource {
  final _categories = <String, Future<List<AzkarCategoryModel>>>{};

  @override
  Future<List<AzkarCategoryModel>> getAzkarCategories({
    required String locale,
  }) {
    final language = locale == 'ar' ? 'ar' : 'en';
    return _categories.putIfAbsent(language, () => _load(language));
  }

  Future<List<AzkarCategoryModel>> _load(String language) async {
    try {
      final bytes = await rootBundle.load(
        'assets/quran/${language}_azkar.json',
      );
      return await compute(_parse, (language, bytes));
    } catch (_) {
      _categories.remove(language);
      rethrow;
    }
  }

  static List<AzkarCategoryModel> _parse((String, ByteData) input) {
    final (locale, bytes) = input;
    final jsonMap =
        jsonDecode(utf8.decode(Uint8List.sublistView(bytes)))
            as Map<String, dynamic>;

    // The JSON has a single key that contains the array of categories
    // Arabic: "العربية", English: "English"
    final String key = locale == 'ar' ? 'العربية' : 'English';
    final List<dynamic> categoriesList = jsonMap[key] as List<dynamic>;

    final List<AzkarCategoryModel> loadedCategories = categoriesList
        .map(
          (json) => AzkarCategoryModel.fromJson(json as Map<String, dynamic>),
        )
        .toList();

    // Split combined Morning & Evening Azkar (ID 27) into Morning (271) and Evening (272)
    final splitIndex = loadedCategories.indexWhere(
      (c) => c.id == MorningEveningAzkarSplitter.combinedCategoryId,
    );
    if (splitIndex != -1) {
      final original = loadedCategories[splitIndex];
      final originalAzkar = (original.azkar ?? const [])
          .whereType<ZikrItemModel>()
          .toList();

      final split = MorningEveningAzkarSplitter.split(originalAzkar);

      final morningCategory = AzkarCategoryModel(
        id: MorningEveningAzkarSplitter.morningCategoryId,
        title: locale == 'ar' ? 'أذكار الصباح' : 'Morning Azkar',
        audioUrl: original.audioUrl,
        textUrl: original.textUrl,
        azkar: List.unmodifiable(split.morning.map(ZikrItemModel.fromEntity)),
        itemCount: split.morning.length,
      );

      final eveningCategory = AzkarCategoryModel(
        id: MorningEveningAzkarSplitter.eveningCategoryId,
        title: locale == 'ar' ? 'أذكار المساء' : 'Evening Azkar',
        audioUrl: original.audioUrl,
        textUrl: original.textUrl,
        azkar: List.unmodifiable(split.evening.map(ZikrItemModel.fromEntity)),
        itemCount: split.evening.length,
      );

      loadedCategories.removeAt(splitIndex);
      loadedCategories.insert(splitIndex, eveningCategory);
      loadedCategories.insert(splitIndex, morningCategory);
    }

    return List.unmodifiable(loadedCategories);
  }

  @override
  Future<List<ZikrItemModel>> getAzkarItems({
    required int categoryId,
    required String locale,
  }) async {
    // Enrichment is optional. A missing English asset must not hide Arabic items.
    final english = locale == 'ar'
        ? getAzkarCategories(
            locale: 'en',
          ).catchError((_) => <AzkarCategoryModel>[])
        : null;
    final categories = await getAzkarCategories(locale: locale);
    final category = categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => throw Exception('Category $categoryId not found locally'),
    );

    if (category.azkar == null) {
      throw Exception('Azkar items for category $categoryId not found locally');
    }

    final List<ZikrItemModel> items = category.azkar!
        .whereType<ZikrItemModel>()
        .toList();

    if (english != null) {
      final enCategory = (await english)
          .where((c) => c.id == categoryId)
          .firstOrNull;
      if (enCategory?.azkar != null) {
        final enMap = {
          for (var z in enCategory!.azkar!) z.id: z as ZikrItemModel,
        };
        return items.map((arZikr) {
          final enZikr = enMap[arZikr.id];
          // If English translation exists and Arabic translation is empty, use English
          if (enZikr != null && arZikr.translatedText.isEmpty) {
            return ZikrItemModel(
              id: arZikr.id,
              arabicText: arZikr.arabicText,
              translatedText: enZikr.translatedText,
              languageArabicTranslatedText: enZikr.languageArabicTranslatedText,
              repeatCount: arZikr.repeatCount,
              audioUrl: arZikr.audioUrl,
            );
          }
          return arZikr;
        }).toList();
      }
    }

    return items;
  }
}
