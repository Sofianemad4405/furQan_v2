import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:furqan/features/reading/data/data_source/local/uthmani_local_data_source.dart';
import 'package:furqan/features/reading/domain/entities/uthmani_ayah.dart';
import 'package:furqan/features/reading/domain/entities/uthmani_surah.dart';

/// Repository for loading Quran data in Uthmani script
/// Combines data from the Uthmani SQLite database with surah metadata
class UthmaniRepository {
  final UthmaniLocalDataSource _dataSource;

  // Cache for surah metadata
  List<Map<String, dynamic>>? _surahMetadata;
  // Cache for loaded surahs
  final Map<int, UthmaniSurah> _surahCache = {};

  UthmaniRepository(this._dataSource);

  /// Load surah metadata from JSON assets
  Future<List<Map<String, dynamic>>> _loadSurahMetadata() async {
    if (_surahMetadata != null) return _surahMetadata!;

    try {
      final jsonString = await rootBundle.loadString('assets/quran/surah.json');
      final List<dynamic> data = json.decode(jsonString);
      _surahMetadata = data.cast<Map<String, dynamic>>();
      return _surahMetadata!;
    } catch (e) {
      log('❌ Error loading surah metadata: $e');
      rethrow;
    }
  }

  /// Get metadata for a specific surah (1-indexed)
  Future<Map<String, dynamic>?> getSurahMetadata(int surahNumber) async {
    final metadata = await _loadSurahMetadata();
    if (surahNumber < 1 || surahNumber > metadata.length) return null;
    return metadata[surahNumber - 1];
  }

  /// Load a complete surah with Uthmani text
  Future<UthmaniSurah?> loadSurah(int surahNumber) async {
    // Check cache first
    if (_surahCache.containsKey(surahNumber)) {
      return _surahCache[surahNumber];
    }

    try {
      log('📖 Loading Uthmani surah $surahNumber...');

      // Get surah metadata
      final metadata = await getSurahMetadata(surahNumber);
      if (metadata == null) {
        log('⚠️ No metadata found for surah $surahNumber');
        return null;
      }

      // Get ayahs from database
      final ayahMap = await _dataSource.getAyahsForSurah(surahNumber);

      if (ayahMap.isEmpty) {
        log('⚠️ No ayahs found for surah $surahNumber');
        return null;
      }

      // Build ayah list
      final ayahs = <UthmaniAyah>[];
      final sortedAyahNumbers = ayahMap.keys.toList()..sort();

      for (final ayahNum in sortedAyahNumbers) {
        final words = ayahMap[ayahNum] ?? [];
        ayahs.add(
          UthmaniAyah(
            surahNumber: surahNumber,
            ayahNumber: ayahNum,
            text: words.join(' '),
            words: words,
          ),
        );
      }

      // Create surah entity
      final surah = UthmaniSurah(
        surahNumber: surahNumber,
        nameArabic: metadata['titleAr'] ?? '',
        nameEnglish: metadata['title'] ?? metadata['titleEn'] ?? '',
        revelationType: metadata['place'] ?? 'Mecca',
        totalAyahs: metadata['count'] ?? ayahs.length,
        ayahs: ayahs,
      );

      // Cache the loaded surah
      _surahCache[surahNumber] = surah;

      log(
        '✅ Loaded Uthmani surah ${surah.nameEnglish} with ${ayahs.length} ayahs',
      );

      return surah;
    } catch (e) {
      log('❌ Error loading Uthmani surah $surahNumber: $e');
      rethrow;
    }
  }

  /// Get all surah metadata (for surah list)
  Future<List<Map<String, dynamic>>> getAllSurahMetadata() async {
    return _loadSurahMetadata();
  }

  /// Clear the cache
  void clearCache() {
    _surahCache.clear();
  }

  /// Dispose resources
  Future<void> dispose() async {
    clearCache();
    await _dataSource.close();
  }
}
