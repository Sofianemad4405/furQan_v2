import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:furqan/core/dumb/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/mushaf_text_surah.dart';

/// Repository for loading Quran data for Mushaf Text View
/// All data is loaded from local JSON assets - no network requests
class MushafTextRepository {
  List<MushafTextSurah>? _cachedSurahs;
  Map<int, MushafTextAyah>? _ayahByGlobalIndex;

  /// Loads all surahs with their metadata
  Future<List<MushafTextSurah>> loadAllSurahs() async {
    if (_cachedSurahs != null) {
      return _cachedSurahs!;
    }

    final List<MushafTextSurah> surahs = [];
    int globalIndex = 0;

    // Load surah metadata
    final metadataJson = await rootBundle.loadString('assets/quran/surah.json');
    final List<dynamic> metadataList = json.decode(metadataJson);

    for (int i = 0; i < metadataList.length; i++) {
      final meta = metadataList[i];
      final surahNumber = i + 1;
      final startIndex = globalIndex;

      // Load Arabic text
      final arabicJson = await rootBundle.loadString(
        'assets/quran/surah/surah_$surahNumber.json',
      );
      final Map<String, dynamic> arabicData = json.decode(arabicJson);

      // Load translation
      final translationJson = await rootBundle.loadString(
        'assets/quran/translation/en/en_translation_$surahNumber.json',
      );
      final Map<String, dynamic> translationData = json.decode(translationJson);

      final ayahs = <MushafTextAyah>[];
      final verses = arabicData['verse'] as Map<String, dynamic>;
      final translations = translationData['verse'] as Map<String, dynamic>;

      for (int j = 1; j <= (meta['count'] as int); j++) {
        final verseKey = 'verse_$j';
        final arabicText = verses[verseKey] ?? '';
        final translationText = translations[verseKey] ?? '';

        ayahs.add(MushafTextAyah(
          surahNumber: surahNumber,
          surahNameArabic: meta['titleAr'] ?? '',
          surahNameEnglish: meta['title'] ?? meta['titleEn'] ?? '',
          ayahNumber: j,
          arabicText: arabicText,
          translationText: translationText,
          globalIndex: globalIndex++,
        ));
      }

      surahs.add(MushafTextSurah(
        surahNumber: surahNumber,
        index: meta['index'] ?? '${surahNumber.toString().padLeft(3, '0')}',
        nameArabic: meta['titleAr'] ?? '',
        nameEnglish: meta['title'] ?? meta['titleEn'] ?? '',
        revelationType: meta['place'] ?? meta['type'] ?? 'Mecca',
        totalAyahs: meta['count'] as int,
        ayahs: ayahs,
        startGlobalIndex: startIndex,
      ));
    }

    _cachedSurahs = surahs;
    _buildGlobalIndex();
    return surahs;
  }

  /// Gets a specific surah by number (1-114)
  Future<MushafTextSurah?> getSurah(int surahNumber) async {
    final surahs = await loadAllSurahs();
    if (surahNumber < 1 || surahNumber > surahs.length) return null;
    return surahs[surahNumber - 1];
  }

  /// Gets an ayah by its global index
  MushafTextAyah? getAyahByGlobalIndex(int globalIndex) {
    return _ayahByGlobalIndex?[globalIndex];
  }

  /// Builds a lookup map for quick ayah retrieval
  void _buildGlobalIndex() {
    if (_cachedSurahs == null) return;
    
    _ayahByGlobalIndex = {};
    for (final surah in _cachedSurahs!) {
      for (final ayah in surah.ayahs) {
        _ayahByGlobalIndex![ayah.globalIndex] = ayah;
      }
    }
  }

  /// Finds the ayah that contains the given character offset in the continuous text
  MushafTextAyah? findAyahAtTextOffset(MushafTextSurah surah, int offset) {
    int currentOffset = 0;
    
    for (final ayah in surah.ayahs) {
      final ayahLength = ayah.arabicText.length + ayah.ayahSeparator.length;
      if (offset >= currentOffset && offset < currentOffset + ayahLength) {
        return ayah;
      }
      currentOffset += ayahLength;
    }
    
    return surah.ayahs.isNotEmpty ? surah.ayahs.last : null;
  }

  /// Gets the text range for a specific ayah within the continuous surah text
  (int start, int end) getAyahTextRange(MushafTextSurah surah, int ayahNumber) {
    int startOffset = 0;
    
    for (final ayah in surah.ayahs) {
      final ayahLength = ayah.arabicText.length + ayah.ayahSeparator.length;
      if (ayah.ayahNumber == ayahNumber) {
        return (startOffset, startOffset + ayahLength);
      }
      startOffset += ayahLength;
    }
    
    return (0, 0);
  }

  /// Clears the cache (for memory management if needed)
  void clearCache() {
    _cachedSurahs = null;
    _ayahByGlobalIndex = null;
  }
}
