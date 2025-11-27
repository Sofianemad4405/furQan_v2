import 'dart:developer';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationService {
  final SharedPreferences _prefs;
  final String _keyLocationPermission = 'location_permission';

  LocationService(this._prefs);

  Future<void> saveLocationPermission(bool permission) async {
    await _prefs.setBool(_keyLocationPermission, permission);
  }

  bool get locationPermission =>
      _prefs.getBool(_keyLocationPermission) ?? false;

  Future<Position?> getCurrentLocation() async {
    try {
      log('=== getCurrentLocation START ===');

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      log('Location service enabled: $serviceEnabled');

      if (!serviceEnabled) {
        log('Location service disabled, opening settings...');
        await Geolocator.openLocationSettings();

        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        log('Location service enabled after opening settings: $serviceEnabled');

        if (!serviceEnabled) {
          log('Location service still disabled, returning null');
          return null;
        }
      }

      LocationPermission permission = await Geolocator.checkPermission();
      log('Current permission: $permission');

      if (permission == LocationPermission.denied) {
        log('Permission denied, requesting permission...');
        permission = await Geolocator.requestPermission();
        log('Permission after request: $permission');
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        log('Permission denied or denied forever, returning null');
        await saveLocationPermission(false);
        return null;
      }

      log('Permission granted, fetching position...');
      await saveLocationPermission(true);

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 10));

      log(
        'Position obtained: lat=${position.latitude}, lon=${position.longitude}',
      );
      log('=== getCurrentLocation SUCCESS ===');

      return position;
    } catch (e) {
      log('=== getCurrentLocation ERROR ===');
      log('Error type: ${e.runtimeType}');
      log('Error: $e');
      await saveLocationPermission(false);
      return null;
    }
  }

  Future<List<String?>?> getUserAddress() async {
    Position? position = await getCurrentLocation();
    if (position == null) return null;

    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    ).timeout(const Duration(seconds: 10));

    Placemark place = placemarks.first;

    return ["${place.street}", "${place.locality}", "${place.country}"];
  }
}
