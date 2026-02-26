import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:furqan/features/azkar&duaas/data/data_sources/azkar_local_data_source.dart';
import 'package:furqan/features/azkar&duaas/data/models/azkar_category_model.dart';
import 'package:furqan/features/azkar&duaas/data/models/zikr_item_model.dart';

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

    final List<AzkarCategoryModel> loadedCategories = categoriesList
        .map(
          (json) => AzkarCategoryModel.fromJson(json as Map<String, dynamic>),
        )
        .toList();

    // Refactoring Morning & Evening Azkar (ID 27) into Morning (271) and Evening (272)
    final splitIndex = loadedCategories.indexWhere((c) => c.id == 27);
    if (splitIndex != -1) {
      final original = loadedCategories[splitIndex];
      final originalAzkar = original.azkar ?? [];

      final morningAzkar = <ZikrItemModel>[];
      final eveningAzkar = <ZikrItemModel>[];

      for (final zekr in originalAzkar) {
        // Safe to cast since we know AzkarCategoryModel uses ZikrItemModel
        final z = zekr as ZikrItemModel;
        final text = z.arabicText;

        final hasMorning = text.contains("أصبح") || text.contains("هذا اليوم");
        final hasEvening = text.contains("أمسى") || text.contains("هذه الليلة");

        if (hasMorning && !hasEvening) {
          morningAzkar.add(z);
        } else if (hasEvening && !hasMorning) {
          eveningAzkar.add(z);
        } else {
          // Contains both or neither
          morningAzkar.add(z);
          eveningAzkar.add(z);
        }
      }

      final morningCategory = AzkarCategoryModel(
        id: 271,
        title: locale == 'ar' ? "أذكار الصباح" : "Morning Azkar",
        audioUrl: original.audioUrl,
        textUrl: original.textUrl,
        azkar: morningAzkar,
        itemCount: morningAzkar.length,
      );

      final eveningCategory = AzkarCategoryModel(
        id: 272,
        title: locale == 'ar' ? "أذكار المساء" : "Evening Azkar",
        audioUrl: original.audioUrl,
        textUrl: original.textUrl,
        azkar: eveningAzkar,
        itemCount: eveningAzkar.length,
      );

      loadedCategories.removeAt(splitIndex);
      loadedCategories.insert(splitIndex, eveningCategory);
      loadedCategories.insert(splitIndex, morningCategory);
    }

    return loadedCategories;
  }

  @override
  Future<List<ZikrItemModel>> getAzkarItems({
    required int categoryId,
    required String locale,
  }) async {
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

    // If we are in Arabic locale, the translations are often empty in ar_azkar.json.
    // We enrich them from the English version so translations are available in the UI.
    if (locale == 'ar') {
      try {
        final enCategories = await getAzkarCategories(locale: 'en');
        final enCategory = enCategories.firstWhere((c) => c.id == categoryId);
        if (enCategory.azkar != null) {
          final enMap = {
            for (var z in enCategory.azkar!) z.id: z as ZikrItemModel,
          };
          return items.map((arZikr) {
            final enZikr = enMap[arZikr.id];
            // If English translation exists and Arabic translation is empty, use English
            if (enZikr != null && arZikr.translatedText.isEmpty) {
              return ZikrItemModel(
                id: arZikr.id,
                arabicText: arZikr.arabicText,
                translatedText: enZikr.translatedText,
                languageArabicTranslatedText:
                    enZikr.languageArabicTranslatedText,
                repeatCount: arZikr.repeatCount,
                audioUrl: arZikr.audioUrl,
              );
            }
            return arZikr;
          }).toList();
        }
      } catch (e) {
        // Fallback to original items if enrichment fails
      }
    }

    return items;
  }
}
