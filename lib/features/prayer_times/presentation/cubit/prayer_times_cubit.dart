import 'dart:developer';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'prayer_times_state.dart';

class PrayerTimesCubit extends Cubit<PrayerTimesState> {
  PrayerTimesCubit() : super(PrayerTimesInitial());

  int _request = 0;

  Future<PrayerResponseEntity?> getPrayerTimings(
    String date,
    double latitude,
    double longitude,
    int method,
  ) {
    final parts = date.split('-');
    final target = parts.length == 3
        ? DateTime.tryParse(
            '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}',
          )
        : null;
    return _load(latitude, longitude, target, saveCountry: true);
  }

  Future<PrayerResponseEntity?> getPrayerResponseEntity(
    Position? position, {
    String? countryCode,
  }) => _load(
    position?.latitude ?? 30.5727787,
    position?.longitude ?? 31.582086,
    null,
    saveCountry: false,
    countryCode: countryCode,
  );

  Future<PrayerResponseEntity?> _load(
    double latitude,
    double longitude,
    DateTime? date, {
    required bool saveCountry,
    String? countryCode,
  }) async {
    if (isClosed) return null;
    final request = ++_request;
    bool current() => !isClosed && request == _request;
    emit(PrayerTimesLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!current()) return null;
      final repository = UnifiedPrayerTimesRepository(prefs);
      final response = await repository.getPrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: date,
        countryCode: countryCode,
      );
      if (!current()) return null;
      if (saveCountry) {
        await repository.saveScheduleCountry(response);
        if (!current()) return null;
      }
      emit(PrayerTimesLoaded(prayerResponseEntity: response));
      return response;
    } catch (error) {
      if (!current()) return null;
      log('Could not load prayer times', error: error);
      emit(const PrayerTimesError(error: 'errors_general'));
      return null;
    }
  }
}
