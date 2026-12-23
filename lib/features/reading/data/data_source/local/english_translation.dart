import 'dart:convert';
import 'dart:developer';

import 'package:flutter/services.dart';

Future<Map<String, dynamic>> loadEnglishTranslation(int surahNumber) async {
  try {
    final translationString = await rootBundle.loadString(
      'assets/quran/translation/en/en_translation_$surahNumber.json',
    );
    final Map<String, dynamic> translationData = json.decode(translationString);
    return translationData['verse'] as Map<String, dynamic>? ?? {};
  } catch (e) {
    log('⚠️ Could not load translation for surah $surahNumber: $e');
    return {};
  }
}
