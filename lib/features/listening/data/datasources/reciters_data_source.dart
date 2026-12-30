import 'package:furqan/features/listening/domain/reciter_catalog.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:furqan/features/listening/data/models/reciter_model.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';

/// Data source for loading reciters from JSON assets
class RecitersDataSource implements ReciterCatalog {
  static const String _enPath = 'assets/quran/reciters_en.json';
  static const String _arPath = 'assets/quran/reciters_ar.json';

  List<ReciterModel>? _cachedReciters;

  /// Load all reciters combining English and Arabic data
  @override
  Future<List<Reciter>> loadReciters() async {
    if (_cachedReciters != null) {
      return _cachedReciters!;
    }

    try {
      // Load both JSON files
      final enJsonString = await rootBundle.loadString(_enPath);
      final arJsonString = await rootBundle.loadString(_arPath);

      final enData = json.decode(enJsonString) as Map<String, dynamic>;
      final arData = json.decode(arJsonString) as Map<String, dynamic>;

      final enReciters = (enData['reciters'] as List)
          .cast<Map<String, dynamic>>();
      final arReciters = (arData['reciters'] as List)
          .cast<Map<String, dynamic>>();

      // Create a map of Arabic reciters by ID for quick lookup
      final arRecitersMap = <int, Map<String, dynamic>>{};
      for (final ar in arReciters) {
        arRecitersMap[ar['id']] = ar;
      }

      // Combine English and Arabic data
      final reciters = <ReciterModel>[];
      for (final en in enReciters) {
        final id = en['id'];
        final ar = arRecitersMap[id];

        if (ar != null) {
          reciters.add(ReciterModel.fromCombinedJson(enJson: en, arJson: ar));
        } else {
          reciters.add(ReciterModel.fromEnJsonOnly(en));
        }
      }

      _cachedReciters = reciters;
      return reciters;
    } catch (e) {
      debugPrint('Error loading reciters: $e');
      return [];
    }
  }

  /// Get a specific reciter by ID
  @override
  Future<Reciter?> getReciterById(int id) async {
    final reciters = await loadReciters();
    try {
      return reciters.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Search reciters by name (both English and Arabic)
  Future<List<Reciter>> searchReciters(String query) async {
    final reciters = await loadReciters();
    if (query.isEmpty) return reciters;

    final lowerQuery = query.toLowerCase();
    return reciters.where((r) {
      return r.name.toLowerCase().contains(lowerQuery) ||
          r.nameAr.contains(query);
    }).toList();
  }

  /// Get all reciters that have a specific surah
  Future<List<Reciter>> getRecitersWithSurah(int surahNumber) async {
    final reciters = await loadReciters();
    return reciters.where((r) => r.hasSurah(surahNumber)).toList();
  }

  /// Clear cache (useful for testing or reloading)
  void clearCache() {
    _cachedReciters = null;
  }
}
