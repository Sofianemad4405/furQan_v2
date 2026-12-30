import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;

/// Handles location permission with proper user consent flow for Play Store compliance
class LocationPermissionHandler {
  static const String _keyPermissionAsked = 'location_permission_asked';
  static const String _keyPermissionGranted = 'location_permission_granted';

  /// Check if we've already asked for permission
  static Future<bool> hasAskedPermission() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPermissionAsked) ?? false;
  }

  /// Save that we've asked for permission
  static Future<void> setPermissionAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPermissionAsked, true);
  }

  /// Save permission result
  static Future<void> setPermissionGranted(bool granted) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPermissionGranted, granted);
  }

  /// Get cached permission result
  static Future<bool> isPermissionGranted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPermissionGranted) ?? false;
  }

  /// Check current permission status without requesting
  static Future<LocationPermission> checkPermissionStatus() async {
    return await Geolocator.checkPermission();
  }

  /// Show explanation dialog and request permission if user agrees
  /// Returns position if permission was granted and location fetched successfully, null otherwise
  static Future<Position?> requestPermissionWithExplanation(
    BuildContext context,
  ) async {
    final isArabic = context.locale.languageCode == 'ar';

    // Check current permission status first
    LocationPermission currentPermission = await Geolocator.checkPermission();

    // If already granted, fetch and return location
    if (currentPermission == LocationPermission.always ||
        currentPermission == LocationPermission.whileInUse) {
      await setPermissionGranted(true);
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        ).timeout(const Duration(seconds: 10));
        return position;
      } catch (e) {
        log('Error fetching location after permission check: $e');
        return null;
      }
    }

    if (!context.mounted) return null;
    // If permanently denied, show settings dialog
    if (currentPermission == LocationPermission.deniedForever) {
      final openSettings = await _showSettingsDialog(context, isArabic);
      if (openSettings) {
        await Geolocator.openAppSettings();
      }
      return null;
    }

    // Show explanation dialog before requesting
    final userAgreed = await _showExplanationDialog(context, isArabic);

    if (!userAgreed) {
      await setPermissionAsked();
      await setPermissionGranted(false);
      return null;
    }

    // Request permission after user agrees
    await setPermissionAsked();
    final permission = await Geolocator.requestPermission();

    final granted =
        permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;

    await setPermissionGranted(granted);

    // If granted, fetch location immediately
    if (granted) {
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        ).timeout(const Duration(seconds: 10));
        log(
          '📍 Location fetched after permission grant: ${position.latitude}, ${position.longitude}',
        );
        return position;
      } catch (e) {
        log('❌ Error fetching location after permission grant: $e');
        return null;
      }
    }

    return null;
  }

  /// Show explanation dialog
  static Future<bool> _showExplanationDialog(
    BuildContext context,
    bool isArabic,
  ) async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: Color(0xFF059669),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isArabic ? 'إذن الموقع' : 'Location Permission',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? 'يحتاج التطبيق إلى موقعك لتوفير:'
                      : 'This app needs your location to provide:',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 16),
                _buildFeatureItem(
                  icon: Icons.access_time_rounded,
                  text: isArabic
                      ? 'أوقات صلاة دقيقة لموقعك'
                      : 'Accurate prayer times for your location',
                  isArabic: isArabic,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.privacy_tip_outlined,
                        color: Colors.blue[700],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isArabic
                              ? 'موقعك يُستخدم فقط لحساب أوقات الصلاة ولا يتم مشاركته مع أي طرف ثالث.'
                              : 'Your location is only used to calculate prayer times and is never shared with any third party.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  isArabic ? 'ليس الآن' : 'Not Now',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  isArabic ? 'السماح' : 'Allow',
                  style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// Show settings dialog for permanently denied permission
  static Future<bool> _showSettingsDialog(
    BuildContext context,
    bool isArabic,
  ) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                const Icon(
                  Icons.settings_rounded,
                  color: Colors.orange,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isArabic ? 'الموقع مطلوب' : 'Location Required',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              isArabic
                  ? 'لقد رفضت إذن الموقع سابقاً. لتمكين أوقات الصلاة الدقيقة، يرجى فتح إعدادات التطبيق والسماح بإذن الموقع.'
                  : 'You previously denied location permission. To enable accurate prayer times, please open app settings and allow location permission.',
              style: const TextStyle(fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  isArabic ? 'إلغاء' : 'Cancel',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(isArabic ? 'فتح الإعدادات' : 'Open Settings'),
              ),
            ],
          ),
        ) ??
        false;
  }

  static Widget _buildFeatureItem({
    required IconData icon,
    required String text,
    required bool isArabic,
  }) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF059669).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: const Color(0xFF059669), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
