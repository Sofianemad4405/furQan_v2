import 'dart:convert';
import 'dart:developer';

import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/data/models/prayer_response.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/data/prayer_times_abstract.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/domain/prayer_times_repo_abstract.dart';

class PrayerTimesRepoImpl implements PrayerTimesRepoAbstract {
  final PrayerTimesDataAbstract datasource;
  PrayerTimesRepoImpl(this.datasource);

  @override
  Future<PrayerResponseEntity> getPrayerTimings(
    String date,
    double latitude,
    double longitude,
    int method,
  ) async {
    final prefs = sl<Prefs>();

    try {
      log("🕌 Prayer Times API Request:");
      log("📅 Date: $date");
      log("📍 Latitude: $latitude, Longitude: $longitude");
      log("🔢 Method: $method");
      log(
        "🌐 URL: https://api.aladhan.com/v1/timings/$date?latitude=$latitude&longitude=$longitude&method=$method",
      );

      final response = await datasource.getPrayerTimings(
        date,
        latitude,
        longitude,
        method,
      );

      // Cache the response
      try {
        final jsonString = jsonEncode(response.toJson());
        await prefs.savePrayerTimesCache(jsonString);
        await prefs.saveUserLocation(latitude, longitude);
        log("💾 Prayer times cached successfully");
      } catch (cacheError) {
        log("⚠️ Failed to cache prayer times: $cacheError");
      }

      log("✅ Prayer Times API Response received successfully");
      return response.toEntity();
    } catch (e) {
      log("❌ Prayer Times API Error: ${e.toString()} in PrayerTimesRepoImpl");

      // Try to return cached data if available
      if (prefs.isPrayerTimesCacheValid) {
        final cachedJson = prefs.prayerTimesCache;
        if (cachedJson != null) {
          try {
            log("📦 Using cached prayer times");
            final cached = PrayerResponse.fromJson(jsonDecode(cachedJson));
            return cached.toEntity();
          } catch (cacheError) {
            log("⚠️ Failed to parse cached prayer times: $cacheError");
          }
        }
      }

      throw Exception(e.toString());
    }
  }
}
