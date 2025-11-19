import 'dart:developer';

import 'package:furqan/core/entities/prayer_response_entity.dart';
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

      log("✅ Prayer Times API Response received successfully");
      return response.toEntity();
    } catch (e) {
      log("❌ Prayer Times API Error: ${e.toString()} in PrayerTimesRepoImpl");
      throw Exception(e.toString());
    }
  }
}
