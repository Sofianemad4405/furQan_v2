import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrayerTimesCubit extends Cubit<PrayerTimesState> {
  PrayerTimesCubit() : super(PrayerTimesInitial());

  /// Get prayer times using offline calculation (primary method)
  Future<void> getPrayerTimings(
    String date,
    double latitude,
    double longitude,
    int method,
  ) async {
    emit(PrayerTimesLoading());
    try {
      // Parse date if needed
      DateTime targetDate;
      try {
        final parts = date.split('-');
        if (parts.length == 3) {
          targetDate = DateTime(
            int.parse(parts[2]), // year
            int.parse(parts[1]), // month
            int.parse(parts[0]), // day
          );
        } else {
          targetDate = DateTime.now();
        }
      } catch (_) {
        targetDate = DateTime.now();
      }

      // Use offline calculation
      final prefs = await SharedPreferences.getInstance();
      final repository = UnifiedPrayerTimesRepository(prefs);

      final response = await repository.getPrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: targetDate,
      );

      log('✅ Prayer times loaded successfully (offline)');
      emit(PrayerTimesLoaded(prayerResponseEntity: response));
    } catch (e) {
      log('🔴 Error getting prayer timings: $e');
      emit(const PrayerTimesError(error: 'errors_general'));
    }
  }

  Future<PrayerResponseEntity> getPrayerResponseEntity(
    Position? userPosition,
  ) async {
    emit(PrayerTimesLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      final repository = UnifiedPrayerTimesRepository(prefs);

      final response = await repository.getPrayerTimes(
        latitude: userPosition?.latitude ?? 30.5727787,
        longitude: userPosition?.longitude ?? 31.582086,
        date: DateTime.now(),
      );

      log('✅ Prayer response entity loaded (offline)');
      emit(PrayerTimesLoaded(prayerResponseEntity: response));
      return response;
    } catch (e) {
      log('🔴 Error getting prayer response entity: $e');
      emit(const PrayerTimesError(error: 'errors_general'));
      throw Exception('errors_general');
    }
  }
}
