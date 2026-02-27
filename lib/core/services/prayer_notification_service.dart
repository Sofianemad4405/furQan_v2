import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/entities/prayer_status_entity.dart';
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
  PrayerStatusEntity? _cachedStatus;
  String? _cachedCity;
  String? _cachedHijriDate;
  String? _cachedGregorianDate;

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
    // On hot restart, _isRunning may be stale - always allow re-start
    if (_isRunning) {
      // Already running, just refresh
      await refresh();
      return;
    }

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

      final dateInfo = prayerResponse.date;

      // Set date info
      _cachedHijriDate =
          '${dateInfo.hijriDay} ${dateInfo.hijriMonthEn} ${dateInfo.hijriYear}';
      _cachedGregorianDate = dateInfo.readable;

      // Determine status
      _cachedStatus = repository.determinePrayerStatus(
        prayerResponse.timings,
        DateTime.now(),
      );
    } catch (e) {
      log('❌ Error loading prayer data: $e');
    }
  }

  /// Update the persistent notification
  Future<void> _updateNotification() async {
    if (!_isRunning && !(await isEnabled())) return;
    if (_cachedStatus == null) return;

    final status = _cachedStatus!;
    final isIqama = status.type == PrayerStatusType.iqama;

    // Get user locale from prefs (cannot use .tr() in service context
    // because EasyLocalization may not be initialized yet)
    final prefs = sl<Prefs>();
    final isArabic = prefs.locale == 'ar';

    // Resolve prayer name using hardcoded map (safe for service context)
    final prayerName = _getLocalizedPrayerName(
      status.nextPrayerNameKey,
      isArabic,
    );
    // Title: "Next: Fajr" or "Iqama: Fajr"
    final prefix = isIqama
        ? (isArabic
              ? '\u0625\u0642\u0627\u0645\u0629 \u0627\u0644\u0635\u0644\u0627\u0629'
              : 'Iqama')
        : (isArabic
              ? '\u0627\u0644\u0635\u0644\u0627\u0629 \u0627\u0644\u0642\u0627\u062f\u0645\u0629'
              : 'Next Prayer');
    final title = '$prefix: $prayerName';

    final body = '''📍 ${_cachedCity ?? 'Unknown'}
${_cachedGregorianDate ?? ''} | ${_cachedHijriDate ?? ''}''';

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
      showWhen: true, // Show the timestamp (chronometer)
      when: status.targetTime.millisecondsSinceEpoch,
      usesChronometer: true,
      chronometerCountDown: true,
      onlyAlertOnce: true, // Don't alert on updates
      icon: '@mipmap/ic_launcher',
      category: AndroidNotificationCategory.service,
      visibility: NotificationVisibility.public,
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

  /// Resolve prayer name key to localized string without EasyLocalization context
  /// This avoids the issue where .tr() returns raw keys when called from services
  String _getLocalizedPrayerName(String key, bool isArabic) {
    const enMap = {
      'prayer_fajr': 'Fajr',
      'prayer_sunrise': 'Sunrise',
      'prayer_dhuhr': 'Dhuhr',
      'prayer_asr': 'Asr',
      'prayer_maghrib': 'Maghrib',
      'prayer_isha': 'Isha',
    };
    const arMap = {
      'prayer_fajr': '\u0627\u0644\u0641\u062c\u0631',
      'prayer_sunrise': '\u0627\u0644\u0634\u0631\u0648\u0642',
      'prayer_dhuhr': '\u0627\u0644\u0638\u0647\u0631',
      'prayer_asr': '\u0627\u0644\u0639\u0635\u0631',
      'prayer_maghrib': '\u0627\u0644\u0645\u063a\u0631\u0628',
      'prayer_isha': '\u0627\u0644\u0639\u0634\u0627\u0621',
    };
    final map = isArabic ? arMap : enMap;
    return map[key] ?? key;
  }

  /// Get current status
  bool get isRunning => _isRunning;
}
