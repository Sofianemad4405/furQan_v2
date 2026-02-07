import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent Prayer Notification Service
///
/// Displays an ongoing notification in the notification tray with:
/// - Next prayer name
/// - Live countdown timer
/// - Current Hijri/Gregorian date
/// - User's city location
///
/// The notification updates automatically every minute and survives
/// app minimization using Android foreground service behavior.
class PrayerNotificationService {
  static final PrayerNotificationService _instance =
      PrayerNotificationService._internal();
  factory PrayerNotificationService() => _instance;
  PrayerNotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Notification channel ID for persistent notification
  static const String _persistentChannelId = 'prayer_times_persistent';
  static const int _persistentNotificationId = 500;

  // SharedPreferences keys
  static const String _enabledKey = 'persistent_prayer_notification_enabled';

  Timer? _updateTimer;
  bool _isInitialized = false;
  bool _isRunning = false;

  // Cached prayer data
  String? _cachedNextPrayerName;
  String? _cachedCity;
  String? _cachedHijriDate;
  String? _cachedGregorianDate;
  int _cachedRemainingMinutes = 0;

  /// Initialize the persistent notification service
  Future<void> initialize() async {
    if (_isInitialized) return;

    // Android initialization settings
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create notification channel for Android
    if (Platform.isAndroid) {
      await _createNotificationChannel();
    }

    _isInitialized = true;
    log('✅ PrayerNotificationService initialized');
  }

  /// Create Android notification channel for persistent notification
  Future<void> _createNotificationChannel() async {
    const channel = AndroidNotificationChannel(
      _persistentChannelId,
      'Prayer Times',
      description: 'Persistent notification showing next prayer time',
      importance: Importance.low, // Low importance so it doesn't make sound
      playSound: false,
      enableVibration: false,
      showBadge: false,
    );

    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(channel);
  }

  /// Handle notification tap
  void _onNotificationTap(NotificationResponse response) {
    log('Persistent prayer notification tapped');
    // Could navigate to prayer times screen
  }

  /// Check if persistent notification is enabled
  Future<bool> isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enabledKey) ?? true; // Default: enabled
  }

  /// Enable/disable persistent notification
  Future<void> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, enabled);

    if (enabled) {
      await start();
    } else {
      await stop();
    }
  }

  /// Toggle persistent notification
  Future<void> toggle() async {
    final enabled = await isEnabled();
    await setEnabled(!enabled);
  }

  /// Start the persistent notification service
  Future<void> start() async {
    if (_isRunning) return;

    final enabled = await isEnabled();
    if (!enabled) {
      log('🔔 Persistent prayer notification is disabled');
      return;
    }

    if (!_isInitialized) {
      await initialize();
    }

    // Load initial data
    await _loadPrayerData();

    // Show initial notification
    await _updateNotification();

    // Start timer to update every minute
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(const Duration(minutes: 1), (_) async {
      await _loadPrayerData();
      await _updateNotification();
    });

    _isRunning = true;
    log('✅ Persistent prayer notification started');
  }

  /// Stop the persistent notification service
  Future<void> stop() async {
    _updateTimer?.cancel();
    _updateTimer = null;

    await _notifications.cancel(_persistentNotificationId);

    _isRunning = false;
    log('🔕 Persistent prayer notification stopped');
  }

  /// Load prayer times data from repository
  Future<void> _loadPrayerData() async {
    try {
      final prefs = sl<Prefs>();
      final sharedPrefs = sl<SharedPreferences>();

      // Get user location
      final latitude = prefs.userLatitude ?? 30.0444; // Default: Cairo
      final longitude = prefs.userLongitude ?? 31.2357;

      // Get user's city from cached address
      final addressParts = prefs.userAddress;
      if (addressParts != null && addressParts.isNotEmpty) {
        // addressParts is typically [street, locality, country]
        // Use locality (city) if available, otherwise first non-empty
        _cachedCity = addressParts.length > 1 && addressParts[1].isNotEmpty
            ? addressParts[1]
            : addressParts.where((s) => s.isNotEmpty).firstOrNull;
      }
      _cachedCity ??= 'Unknown';

      // Get prayer times using repository
      final repository = UnifiedPrayerTimesRepository(sharedPrefs);
      final prayerResponse = await repository.getPrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: DateTime.now(),
      );

      final timings = prayerResponse.timings;
      final dateInfo = prayerResponse.date;
      final now = DateTime.now();
      final currentMinutes = now.hour * 60 + now.minute;

      // Set date info
      _cachedHijriDate =
          '${dateInfo.hijriDay} ${dateInfo.hijriMonthEn} ${dateInfo.hijriYear}';
      _cachedGregorianDate = dateInfo.readable;

      // Find next prayer
      final prayers = [
        {'name': 'Fajr', 'nameAr': 'الفجر', 'time': timings.fajr},
        {'name': 'Dhuhr', 'nameAr': 'الظهر', 'time': timings.dhuhr},
        {'name': 'Asr', 'nameAr': 'العصر', 'time': timings.asr},
        {'name': 'Maghrib', 'nameAr': 'المغرب', 'time': timings.maghrib},
        {'name': 'Isha', 'nameAr': 'العشاء', 'time': timings.isha},
      ];

      for (final prayer in prayers) {
        final timeString = prayer['time'] as String;
        final timeParts = timeString.split(':');
        if (timeParts.length < 2) continue;

        final prayerMinutes =
            int.parse(timeParts[0]) * 60 + int.parse(timeParts[1]);

        if (prayerMinutes > currentMinutes) {
          _cachedNextPrayerName = prayer['name'] as String;
          _cachedRemainingMinutes = prayerMinutes - currentMinutes;
          return;
        }
      }

      // If no prayer left today, show tomorrow's Fajr
      final fajrParts = timings.fajr.split(':');
      final tomorrowMinutes =
          (24 * 60) -
          currentMinutes +
          (int.parse(fajrParts[0]) * 60 + int.parse(fajrParts[1]));

      _cachedNextPrayerName = 'Fajr';
      _cachedRemainingMinutes = tomorrowMinutes;
    } catch (e) {
      log('❌ Error loading prayer data: $e');
    }
  }

  /// Format remaining time as HH:MM:SS or MM:SS
  String _formatRemainingTime() {
    final hours = _cachedRemainingMinutes ~/ 60;
    final minutes = _cachedRemainingMinutes % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:00';
    }
    return '${minutes.toString().padLeft(2, '0')}:00';
  }

  /// Update the persistent notification
  Future<void> _updateNotification() async {
    if (!_isRunning && !(await isEnabled())) return;

    final title = 'Next: ${_cachedNextPrayerName ?? 'Loading...'}';
    final body =
        '''Time Remaining: ${_formatRemainingTime()}
📍 ${_cachedCity ?? 'Unknown'}
📅 ${_cachedGregorianDate ?? ''} | ${_cachedHijriDate ?? ''}''';

    final androidDetails = AndroidNotificationDetails(
      _persistentChannelId,
      'Prayer Times',
      channelDescription: 'Persistent notification showing next prayer time',
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true, // Makes notification persistent
      autoCancel: false, // Cannot be dismissed by tap
      playSound: false,
      enableVibration: false,
      showWhen: false,
      onlyAlertOnce: true, // Don't alert on updates
      icon: '@mipmap/ic_launcher',
      category: AndroidNotificationCategory.service,
      visibility: NotificationVisibility.public,
      usesChronometer: false,
      chronometerCountDown: false,
      styleInformation: BigTextStyleInformation(body),
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: false,
      presentBadge: false,
      presentSound: false,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(_persistentNotificationId, title, body, details);
  }

  /// Force refresh the notification
  Future<void> refresh() async {
    if (!_isRunning) return;
    await _loadPrayerData();
    await _updateNotification();
  }

  /// Get current status
  bool get isRunning => _isRunning;
}
