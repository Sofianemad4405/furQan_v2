import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Default coordinates (Makkah) when location is not available
const double kDefaultLatitude = 21.4225;
const double kDefaultLongitude = 39.8262;

class LocationService {
  final SharedPreferences _prefs;
  final String _keyLocationPermission = 'location_permission';
  static const _keyUserAddress = 'user_address';
  static const _keyCachedLatitude = 'cached_latitude';
  static const _keyCachedLongitude = 'cached_longitude';

  LocationService(this._prefs);

  /// Check if location permission is already granted (without requesting)
  Future<bool> isLocationPermissionGranted() async {
    try {
      final permission = await Geolocator.checkPermission();
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (e) {
      log('Error checking location permission: $e');
      return false;
    }
  }

  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      log('Error checking location service: $e');
      return false;
    }
  }

  Future<void> saveLocationPermission(bool permission) async {
    await _prefs.setBool(_keyLocationPermission, permission);
  }

  bool get locationPermission =>
      _prefs.getBool(_keyLocationPermission) ?? false;

  /// Save user address (street, locality, country)
  Future<void> _saveUserAddress(List<String?> address) async {
    await _prefs.setStringList(
      _keyUserAddress,
      address.map((e) => e ?? '').toList(),
    );
  }

  /// Save cached position
  /// Save position to cache
  Future<void> saveCachedPosition(Position position) async {
    await _prefs.setDouble(_keyCachedLatitude, position.latitude);
    await _prefs.setDouble(_keyCachedLongitude, position.longitude);
  }

  /// Get cached position
  Position? get cachedPosition {
    final lat = _prefs.getDouble(_keyCachedLatitude);
    final lon = _prefs.getDouble(_keyCachedLongitude);
    if (lat != null && lon != null) {
      return Position(
        latitude: lat,
        longitude: lon,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }
    return null;
  }

  /// Get cached user address
  List<String>? get cachedUserAddress => _prefs.getStringList(_keyUserAddress);

  /// Get default position (Makkah) as fallback
  Position get defaultPosition => Position(
    latitude: kDefaultLatitude,
    longitude: kDefaultLongitude,
    timestamp: DateTime.now(),
    accuracy: 0,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  /// Get current location with cache-first strategy.
  /// Never blocks the app - returns cached/default immediately if location unavailable.
  /// 
  /// If [forceRefresh] is true, skips cache and tries to get fresh location.
  /// If location is unavailable, returns cached position or default (Makkah).
  /// 
  /// NOTE: This method does NOT request permission. Permission must be requested
  /// via LocationPermissionHandler.requestPermissionWithExplanation() first.
  Future<Position?> getCurrentLocation({bool forceRefresh = false}) async {
    try {
      log('=== getCurrentLocation START ===');

      // CACHE-FIRST: Return cached position immediately if not forcing refresh
      if (!forceRefresh) {
        final cached = cachedPosition;
        if (cached != null) {
          log('📦 Using cached position: lat=${cached.latitude}, lon=${cached.longitude}');
          // Try to refresh in background (non-blocking)
          _refreshLocationInBackground();
          return cached;
        }
      }

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      log('Location service enabled: $serviceEnabled');

      if (!serviceEnabled) {
        log('Location service disabled, NOT opening settings (non-blocking)');
        // Don't open settings - just return cached or default
        final cached = cachedPosition;
        if (cached != null) {
          log('📦 Using cached position (service disabled)');
          return cached;
        }
        log('📍 Using default position (Makkah)');
        return defaultPosition;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      log('Current permission: $permission');

      // Don't request permission here - it must be requested via LocationPermissionHandler
      // with proper UI explanation first
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        log('Permission not granted, returning cached/default');
        await saveLocationPermission(false);
        // Return cached or default instead of null
        final cached = cachedPosition;
        if (cached != null) {
          log('📦 Using cached position (permission denied)');
          return cached;
        }
        log('📍 Using default position (Makkah)');
        return defaultPosition;
      }

      log('Permission granted, fetching position...');
      await saveLocationPermission(true);

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 10));

      log(
        'Position obtained: lat=${position.latitude}, lon=${position.longitude}',
      );
      
      // Cache the position for next time
      await saveCachedPosition(position);
      log('💾 Position cached successfully');
      
      log('=== getCurrentLocation SUCCESS ===');

      return position;
    } catch (e) {
      log('=== getCurrentLocation ERROR ===');
      log('Error type: ${e.runtimeType}');
      log('Error: $e');
      await saveLocationPermission(false);
      
      // Return cached or default instead of null
      final cached = cachedPosition;
      if (cached != null) {
        log('📦 Using cached position (on error)');
        return cached;
      }
      log('📍 Using default position (Makkah) on error');
      return defaultPosition;
    }
  }

  /// Refresh location in background without blocking
  void _refreshLocationInBackground() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) return;

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      ).timeout(const Duration(seconds: 15));

      await saveCachedPosition(position);
      log('🔄 Background location refresh successful');
    } catch (e) {
      log('⚠️ Background location refresh failed: $e');
    }
  }

Future<List<String?>?> getUserAddress(BuildContext context) async {
  try {
    Position? position = await getCurrentLocation();
    if (position == null) {
      final cached = cachedUserAddress;
      if (cached != null && cached.isNotEmpty) {
        return cached;
      }
      return null;
    }
    // ignore: use_build_context_synchronously
    await setLocaleIdentifier(context.locale.toString());
    List<Placemark> placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude, 
    ).timeout(const Duration(seconds: 10));

    Placemark place = placemarks.first;

// Localized comma separator
final isArabic = context.locale.languageCode == 'ar';
final separator = isArabic ? ' ، ' : ', ';

final line1 = [
  place.locality,
  place.subAdministrativeArea,
].where((e) => e != null && e.trim().isNotEmpty).join(separator);

log("line 1 $line1");

final line2 = [
  place.administrativeArea,
  place.country,
].where((e) => e != null && e.trim().isNotEmpty).join(separator);

log("line 2 $line2");

final address = [line1, line2];

    await _saveUserAddress(address);
    return address;
  } catch (_) {
    final cached = cachedUserAddress;
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }
    return null;
  }
}

}
