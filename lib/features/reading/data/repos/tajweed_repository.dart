import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/reading/domain/entities/tajweed_ayah.dart';
import 'package:furqan/features/reading/domain/entities/tajweed_surah.dart';

/// Repository for loading Quran data with Tajweed markers
/// Combines data from the Tajweed SQLite database with surah metadata
class TajweedRepository {
  final TajweedLocalDataSource _dataSource;

  // Cache for surah metadata
  List<Map<String, dynamic>>? _surahMetadata;
  // Cache for loaded surahs
  final Map<int, TajweedSurah> _surahCache = {};

  TajweedRepository(this._dataSource);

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

  /// Load a complete surah with Tajweed markers
  Future<TajweedSurah?> loadSurah(int surahNumber) async {
    // Check cache first
    if (_surahCache.containsKey(surahNumber)) {
      return _surahCache[surahNumber];
    }

    try {
      // Get metadata
      final metadata = await getSurahMetadata(surahNumber);
      if (metadata == null) {
        log('❌ No metadata found for surah $surahNumber');
        return null;
      }

      // Get ayahs with Tajweed from database
      final ayahMap = await _dataSource.getAyahsBySurah(surahNumber);

      if (ayahMap.isEmpty) {
        log('❌ No ayahs found for surah $surahNumber');
        return null;
      }

      // Build ayah entities
      final List<TajweedAyah> ayahs = [];

      for (final entry in ayahMap.entries) {
        final ayahNumber = entry.key;
        final words = entry.value;

        // Join words to create full text
        final text = words.join(' ');

        ayahs.add(
          TajweedAyah(
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            text: text,
            words: words,
          ),
        );
      }

      final surah = TajweedSurah(
        surahNumber: surahNumber,
        nameArabic: metadata['titleAr'] ?? '',
        nameEnglish: metadata['title'] ?? '',
        revelationType: metadata['place'] ?? metadata['type'] ?? 'Mecca',
        totalAyahs: ayahs.length,
        ayahs: ayahs,
      );

      // Cache the surah
      _surahCache[surahNumber] = surah;

      log('✅ Loaded Tajweed surah $surahNumber: ${surah.nameEnglish}');
      return surah;
    } catch (e) {
      log('❌ Error loading Tajweed surah $surahNumber: $e');
      rethrow;
    }
  }

  /// Load all surahs
  Future<List<TajweedSurah>> loadAllSurahs() async {
    final List<TajweedSurah> surahs = [];

    for (int i = 1; i <= 114; i++) {
      final surah = await loadSurah(i);
      if (surah != null) {
        surahs.add(surah);
      }
    }

    return surahs;
  }

  /// Clear cache
  void clearCache() {
    _surahCache.clear();
  }
}
