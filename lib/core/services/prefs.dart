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
  static const _keyNextPrayer = 'next_prayer';
  static const _keyThemeMode = 'theme_mode';
  static const _keyLocale = 'locale';
  static const _keyReadingModeDefaultReciter = 'reading_mode_default_reciter';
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

  Future<void> saveNextPrayer(String nextPrayer) async {
    await _prefs.setString(_keyNextPrayer, nextPrayer);
  }

  String? get name => _prefs.getString(_keyName);
  String? get email => _prefs.getString(_keyEmail);
  String? get bio => _prefs.getString(_keyBio);
  String? get photo => _prefs.getString(_keyPhoto);
  String get themeMode => _prefs.getString(_keyThemeMode) ?? "dark";
  String? get locale => _prefs.getString(_keyLocale);
  String get nextPrayer => _prefs.getString(_keyNextPrayer) ?? "";
  bool get isLandingShown => _prefs.getBool(_keyIsLandingShown) ?? false;
  String? get nameAr => _prefs.getString(_keyNameAr);
  String? get nameEn => _prefs.getString(_keyNameEn);

  Future<bool> isLoggedIn() async {
    return _prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  Future<void> clear() async {
    await _prefs.clear();
  }

  Future<void> saveReadingModeDefaultReciter(int reciterId) async {
    await _prefs.setInt(_keyReadingModeDefaultReciter, reciterId);
  }

  int get readingModeDefaultReciter =>
      _prefs.getInt(_keyReadingModeDefaultReciter) ?? 1;

  String? get userId => _prefs.getString(_keyUserId);

  Future<void> saveShowTranslation(bool value) async {
    await _prefs.setBool('show_translation', value);
  }

  bool get showTranslation => _prefs.getBool('show_translation') ?? true;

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

  bool get notificationsChallenges =>
      _prefs.getBool('notifications_challenges') ?? false;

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
  static final ValueNotifier<bool> animationsNotifier = ValueNotifier<bool>(
    true,
  );

  Future<void> saveAnimationsEnabled(bool value) async {
    await _prefs.setBool('animations_enabled', value);
    animationsNotifier.value = value; // Notify listeners immediately
  }

  bool get animationsEnabled => _prefs.getBool('animations_enabled') ?? true;

  /// Initialize the animations notifier with the stored value
  void initAnimationsNotifier() {
    animationsNotifier.value = animationsEnabled;
  }

  // Background decorations settings with live updates
  static final ValueNotifier<bool> decorationsNotifier = ValueNotifier<bool>(
    true,
  );

  Future<void> saveDecorationsEnabled(bool value) async {
    await _prefs.setBool('decorations_enabled', value);
    decorationsNotifier.value = value; // Notify listeners immediately
  }

  bool get decorationsEnabled => _prefs.getBool('decorations_enabled') ?? true;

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
}
