import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:furqan/features/ramadan/data/models/ramadan_section.dart';

/// Data source for loading Ramadan JSON content from local assets.
class RamadanLocalDataSource {
  /// All known Ramadan JSON file names in assets/islamics/ramadan/
  static const List<String> _fileNames = [
    'أدعية لشهر رمضان المبارك.json',
    'أحكام وفتاوى رمضان المبارك.json',
    'صحتك في شهر رمضان المبارك.json',
    'طرق ختم القران الكريم في رمضان.json',
    'نصائح لشهر رمضان المبارك.json',
  ];

  /// Metadata for each category: icon, display name (AR), display name (EN)
  static const List<Map<String, String>> _categoryMeta = [
    {
      'nameAr': 'أدعية رمضان',
      'nameEn': 'Ramadan Duas',
      'icon': 'prayers',
    },
    {
      'nameAr': 'أحكام وفتاوى',
      'nameEn': 'Rulings & Fatwas',
      'icon': 'rulings',
    },
    {
      'nameAr': 'صحتك في رمضان',
      'nameEn': 'Health in Ramadan',
      'icon': 'health',
    },
    {
      'nameAr': 'ختم القرآن',
      'nameEn': 'Quran Completion',
      'icon': 'quran',
    },
    {
      'nameAr': 'نصائح رمضان',
      'nameEn': 'Ramadan Tips',
      'icon': 'tips',
    },
  ];

  /// Load all Ramadan categories.
  Future<List<RamadanCategory>> loadAllCategories() async {
    final List<RamadanCategory> categories = [];

    for (int i = 0; i < _fileNames.length; i++) {
      final fileName = _fileNames[i];
      final meta = _categoryMeta[i];

      try {
        final jsonString = await rootBundle.loadString(
          'assets/islamics/ramadan/$fileName',
        );
        final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
        final sections = jsonList
            .map((e) => RamadanSection.fromJson(e as Map<String, dynamic>))
            .toList();

        categories.add(RamadanCategory(
          fileName: fileName,
          displayName: meta['nameAr']!,
          sections: sections,
        ));
      } catch (e) {
        // Skip files that fail to load
        continue;
      }
    }

    return categories;
  }

  /// Get display name for a category index based on locale.
  static String getDisplayName(int index, bool isArabic) {
    if (index >= 0 && index < _categoryMeta.length) {
      return isArabic
          ? _categoryMeta[index]['nameAr']!
          : _categoryMeta[index]['nameEn']!;
    }
    return '';
  }

  /// Get metadata for all categories.
  static List<Map<String, String>> get categoryMeta => _categoryMeta;
}
