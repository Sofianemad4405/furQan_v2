import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Prefs {
  final SharedPreferences _prefs;

  Prefs(this._prefs);

  static const _keyName = 'user_name';
  static const _keyEmail = 'user_email';
  static const _keyBio = 'user_bio';
  static const _keyPhoto = 'user_photo';
  static const _keyIsLoggedIn = 'is_logged_in';
  static const _keyUserId = 'user_id';
  static const _keyThemeMode = 'theme_mode';
  static const _keyLocale = 'locale';
  static const _keyReadingModeDefaultReciter = 'reading_mode_default_reciter';
  static const _keyListeningModeDefaultReciter =
      'listening_mode_default_reciter';
  static const _keyMushafTextContinuousMode = 'mushaf_text_continuous_mode';
  static const _keyMushafReadingModeEnabled = 'mushaf_reading_mode_enabled';
  static const _keyIsLandingShown = 'is_landing_shown';
  static const _keyNameAr = 'user_name_ar';
  static const _keyNameEn = 'user_name_en';

  Future<void> saveUser({
    required String name,
    required String email,
    required String photo,
    required String userId,
  }) async {
    await _prefs.setString(_keyName, name);
    await _prefs.setString(_keyEmail, email);
    await _prefs.setString(_keyPhoto, photo);
    await _prefs.setBool(_keyIsLoggedIn, true);
    await _prefs.setString(_keyUserId, userId);
  }

  Future<void> saveUserName(String name) async {
    await _prefs.setString(_keyName, name);
  }

  Future<void> saveUserEmail(String email) async {
    await _prefs.setString(_keyEmail, email);
  }

  Future<void> saveUserBio(String bio) async {
    await _prefs.setString(_keyBio, bio);
  }

  Future<void> saveThemeMode(String themeMode) async {
    await _prefs.setString(_keyThemeMode, themeMode);
  }

  Future<void> saveLocale(String locale) async {
    await _prefs.setString(_keyLocale, locale);
  }

  String? get name => _prefs.getString(_keyName);
  String? get email => _prefs.getString(_keyEmail);
  String? get bio => _prefs.getString(_keyBio);
  String? get photo => _prefs.getString(_keyPhoto);
  String get themeMode => _prefs.getString(_keyThemeMode) ?? "dark";
  String? get locale => _prefs.getString(_keyLocale);
  // Repeating a denied request can open Android settings on every launch.
  bool get shouldPromptForNotifications =>
      !isLandingShown &&
      !(_prefs.getBool('notification_prompt_shown') ?? false);

  Future<void> markNotificationPromptShown() async {
    await _prefs.setBool('notification_prompt_shown', true);
  }

  bool get isLandingShown => _prefs.getBool(_keyIsLandingShown) ?? false;
  String? get nameAr => _prefs.getString(_keyNameAr);
  String? get nameEn => _prefs.getString(_keyNameEn);

  Future<bool> isLoggedIn() async {
    return _prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  Future<void> clear() async {
    await _prefs.clear();
    initAnimationsNotifier();
    initDecorationsNotifier();
    _transliteration.value = showTransliteration;
  }

  Future<void> saveReadingModeDefaultReciter(int reciterId) async {
    await _prefs.setInt(_keyReadingModeDefaultReciter, reciterId);
  }

  Future<void> saveListeningModeDefaultReciter(int reciterId) async {
    await _prefs.setInt(_keyListeningModeDefaultReciter, reciterId);
  }

  int get readingModeDefaultReciter =>
      _prefs.getInt(_keyReadingModeDefaultReciter) ?? 1;
  int get listeningModeDefaultReciter =>
      _prefs.getInt(_keyListeningModeDefaultReciter) ?? 1;
  bool get mushafTextContinuousMode =>
      _prefs.getBool(_keyMushafTextContinuousMode) ?? false;

  Future<void> saveMushafTextContinuousMode(bool value) async {
    await _prefs.setBool(_keyMushafTextContinuousMode, value);
  }

  bool get mushafReadingModeEnabled =>
      _prefs.getBool(_keyMushafReadingModeEnabled) ?? true;

  Future<void> saveMushafReadingModeEnabled(bool value) async {
    await _prefs.setBool(_keyMushafReadingModeEnabled, value);
  }

  String? get userId => _prefs.getString(_keyUserId);

  Future<void> saveShowTranslation(bool value) async {
    await _prefs.setBool('show_translation', value);
  }

  bool get showTranslation => _prefs.getBool('show_translation') ?? true;

  late final _transliteration = ValueNotifier(showTransliteration);
  ValueListenable<bool> get transliteration => _transliteration;

  Future<void> saveShowTransliteration(bool value) async {
    await _prefs.setBool('show_transliteration', value);
    _transliteration.value = showTransliteration;
  }

  bool get showTransliteration =>
      _prefs.getBool('show_transliteration') ?? true;

  Future<void> saveAutoPlay(bool value) async {
    await _prefs.setBool('auto_play', value);
  }

  bool get autoPlay => _prefs.getBool('auto_play') ?? true;

  Future<void> saveNotificationsPrayer(bool value) async {
    await _prefs.setBool('notifications_prayer', value);
  }

  bool get notificationsPrayer =>
      _prefs.getBool('notifications_prayer') ?? true;

  Future<void> saveNotificationsReading(bool value) async {
    await _prefs.setBool('notifications_reading', value);
  }

  bool get notificationsReading =>
      _prefs.getBool('notifications_reading') ?? true;

  Future<void> saveNotificationsChallenges(bool value) async {
    await _prefs.setBool('notifications_challenges', value);
  }

  // Earlier versions wrote true on settings load even with the switch
  // hidden. Preserve a legacy opt-out, but never treat that default as consent.
  bool? get challengeReminderChoice {
    final choice = _prefs.getBool('notifications_challenges');
    if (choice != null) return choice;
    if (_prefs.getBool('challenge_reminders_enabled') == false ||
        _prefs.getBool('daily_challenges_notifications') == false) {
      return false;
    }
    return null;
  }

  bool get notificationsChallenges => challengeReminderChoice ?? false;

  Future<void> saveLanguage(String value) async {
    await _prefs.setString('language', value);
  }

  String get language => _prefs.getString('language') ?? 'english';

  Future<void> savePhoto(String photoUrl) async {
    await _prefs.setString(_keyPhoto, photoUrl);
  }

  Future<void> saveFontSize(String value) async {
    await _prefs.setString('font_size', value);
  }

  String get fontSize => _prefs.getString('font_size') ?? 'medium';

  Future<void> saveArabicFont(String value) async {
    await _prefs.setString('arabic_font', value);
  }

  String get arabicFont => _prefs.getString('arabic_font') ?? 'amiri';

  // Animation settings with live updates
  // DEFAULT: false - animations are disabled by default for a calm first experience
  static final ValueNotifier<bool> animationsNotifier = ValueNotifier<bool>(
    false,
  );

  Future<void> saveAnimationsEnabled(bool value) async {
    await _prefs.setBool('animations_enabled', value);
    animationsNotifier.value = value; // Notify listeners immediately
  }

  bool get animationsEnabled => _prefs.getBool('animations_enabled') ?? false;

  /// Initialize the animations notifier with the stored value
  void initAnimationsNotifier() {
    animationsNotifier.value = animationsEnabled;
  }

  // Background decorations settings with live updates
  // DEFAULT: false - decorations are disabled by default for a clean first experience
  static final ValueNotifier<bool> decorationsNotifier = ValueNotifier<bool>(
    false,
  );

  Future<void> saveDecorationsEnabled(bool value) async {
    await _prefs.setBool('decorations_enabled', value);
    decorationsNotifier.value = value; // Notify listeners immediately
  }

  bool get decorationsEnabled => _prefs.getBool('decorations_enabled') ?? false;

  /// Initialize the decorations notifier with the stored value
  void initDecorationsNotifier() {
    decorationsNotifier.value = decorationsEnabled;
  }

  Future<void> saveLandingShown(bool value) async {
    await _prefs.setBool(_keyIsLandingShown, value);
  }

  Future<void> saveUserNameAr(String name) async {
    await _prefs.setString(_keyNameAr, name);
  }

  Future<void> saveUserNameEn(String name) async {
    await _prefs.setString(_keyNameEn, name);
  }

  static const _keyUserAddress = 'user_address';
  static const _keyUserLatitude = 'user_latitude';
  static const _keyUserLongitude = 'user_longitude';

  /// Save user address (street, locality, country)
  Future<void> saveUserAddress(List<String?> address) async {
    await _prefs.setStringList(
      _keyUserAddress,
      address.map((e) => e ?? '').toList(),
    );
  }

  List<String>? get userAddress => _prefs.getStringList(_keyUserAddress);

  /// Save user location coordinates
  Future<void> saveUserLocation(double latitude, double longitude) async {
    await _prefs.setDouble(_keyUserLatitude, latitude);
    await _prefs.setDouble(_keyUserLongitude, longitude);
  }

  double? get userLatitude => _prefs.getDouble(_keyUserLatitude);
  double? get userLongitude => _prefs.getDouble(_keyUserLongitude);
}
