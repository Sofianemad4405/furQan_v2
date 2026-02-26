import 'dart:developer';
import 'package:adhan/adhan.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Calculation method mapping based on country/region
enum PrayerCalculationMethod {
  /// Egyptian General Authority of Survey
  egyptian,

  /// Umm Al-Qura University, Makkah
  ummAlQura,

  /// Muslim World League
  muslimWorldLeague,

  /// Islamic Society of North America
  isna,

  /// University of Islamic Sciences, Karachi
  karachi,

  /// Gulf Region (Dubai)
  dubai,

  /// Kuwait
  kuwait,

  /// Qatar
  qatar,

  /// Singapore
  singapore,

  /// Tehran (Institute of Geophysics)
  tehran,

  /// Turkey (Diyanet)
  turkey,

  /// Morocco
  morocco,

  /// Algeria
  algeria,

  /// Tunisia
  tunisia,

  /// Other (uses MWL as fallback)
  other,
}

/// Prayer times result
class OfflinePrayerTimes {
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final DateTime date;
  final String timezone;
  final PrayerCalculationMethod method;

  OfflinePrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.timezone,
    required this.method,
  });

  Map<String, dynamic> toJson() => {
    'fajr': fajr,
    'sunrise': sunrise,
    'dhuhr': dhuhr,
    'asr': asr,
    'maghrib': maghrib,
    'isha': isha,
    'date': date.toIso8601String(),
    'timezone': timezone,
    'method': method.name,
  };
}

/// Offline Prayer Times Service
///
/// Calculates prayer times completely offline using the Adhan library.
/// Handles:
/// - Automatic calculation method selection based on country
/// - User preference override for calculation method
/// - Madhab selection (Shafi/Hanafi)
/// - Daylight saving time handling
class OfflinePrayerTimesService {
  final SharedPreferences _prefs;

  // Preference keys
  static const String _keyCalculationMethod = 'prayer_calculation_method';
  static const String _keyMadhab = 'prayer_madhab'; // 'shafi' or 'hanafi'
  static const String _keyManualMethodOverride = 'prayer_method_override';
  static const String _keyUserCountry = 'user_country';

  OfflinePrayerTimesService(this._prefs);

  /// Get prayer times for a specific date and location
  OfflinePrayerTimes getPrayerTimes({
    required double latitude,
    required double longitude,
    required DateTime date,
    String? countryCode,
  }) {
    final method = _getCalculationMethod(countryCode);
    final madhab = _getMadhab();

    final coordinates = Coordinates(latitude, longitude);
    final params = _getCalculationParameters(method);

    // Set madhab for Asr calculation
    params.madhab = madhab == 'hanafi' ? Madhab.hanafi : Madhab.shafi;

    // Calculate prayer times
    final prayerTimes = PrayerTimes(
      coordinates,
      DateComponents.from(date),
      params,
    );

    // Format times
    final timeFormat = (DateTime? dt) {
      if (dt == null) return '--:--';
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    };

    // Get timezone
    final timezone = DateTime.now().timeZoneName;

    log('🕌 Offline prayer times calculated:');
    log('📍 Location: $latitude, $longitude');
    log('📅 Date: ${date.toString()}');
    log('🔢 Method: ${method.name}');
    log('⏰ Timezone: $timezone');

    return OfflinePrayerTimes(
      fajr: timeFormat(prayerTimes.fajr),
      sunrise: timeFormat(prayerTimes.sunrise),
      dhuhr: timeFormat(prayerTimes.dhuhr),
      asr: timeFormat(prayerTimes.asr),
      maghrib: timeFormat(prayerTimes.maghrib),
      isha: timeFormat(prayerTimes.isha),
      date: date,
      timezone: timezone,
      method: method,
    );
  }

  /// Get calculation parameters based on method
  CalculationParameters _getCalculationParameters(
    PrayerCalculationMethod method,
  ) {
    switch (method) {
      case PrayerCalculationMethod.egyptian:
        return CalculationMethod.egyptian.getParameters();
      case PrayerCalculationMethod.ummAlQura:
        return CalculationMethod.umm_al_qura.getParameters();
      case PrayerCalculationMethod.muslimWorldLeague:
        return CalculationMethod.muslim_world_league.getParameters();
      case PrayerCalculationMethod.isna:
        return CalculationMethod.north_america.getParameters();
      case PrayerCalculationMethod.karachi:
        return CalculationMethod.karachi.getParameters();
      case PrayerCalculationMethod.dubai:
        return CalculationMethod.dubai.getParameters();
      case PrayerCalculationMethod.kuwait:
        return CalculationMethod.kuwait.getParameters();
      case PrayerCalculationMethod.qatar:
        return CalculationMethod.qatar.getParameters();
      case PrayerCalculationMethod.singapore:
        return CalculationMethod.singapore.getParameters();
      case PrayerCalculationMethod.tehran:
        return CalculationMethod.tehran.getParameters();
      case PrayerCalculationMethod.turkey:
        return CalculationMethod.turkey.getParameters();
      case PrayerCalculationMethod.morocco:
        // Morocco uses MWL with adjustments
        final params = CalculationMethod.muslim_world_league.getParameters();
        params.methodAdjustments = PrayerAdjustments(
          fajr: 0,
          sunrise: 0,
          dhuhr: 5,
          asr: 0,
          maghrib: 5,
          isha: 0,
        );
        return params;
      case PrayerCalculationMethod.algeria:
      case PrayerCalculationMethod.tunisia:
        // North Africa uses similar to Egyptian
        return CalculationMethod.egyptian.getParameters();
      case PrayerCalculationMethod.other:
        return CalculationMethod.muslim_world_league.getParameters();
    }
  }

  /// Get the calculation method, respecting user override
  PrayerCalculationMethod _getCalculationMethod(String? countryCode) {
    // Check for user override first
    final hasOverride = _prefs.getBool(_keyManualMethodOverride) ?? false;
    if (hasOverride) {
      final savedMethod = _prefs.getString(_keyCalculationMethod);
      if (savedMethod != null) {
        try {
          return PrayerCalculationMethod.values.firstWhere(
            (m) => m.name == savedMethod,
          );
        } catch (_) {}
      }
    }

    // Auto-detect based on country
    return _getMethodForCountry(
      countryCode ?? _prefs.getString(_keyUserCountry),
    );
  }

  /// Map country code to calculation method
  PrayerCalculationMethod _getMethodForCountry(String? countryCode) {
    if (countryCode == null) return PrayerCalculationMethod.muslimWorldLeague;

    final code = countryCode.toUpperCase();

    // Egypt
    if (code == 'EG') return PrayerCalculationMethod.egyptian;

    // Saudi Arabia
    if (code == 'SA') return PrayerCalculationMethod.ummAlQura;

    // Gulf countries
    if (['AE', 'BH', 'OM', 'YE'].contains(code)) {
      return PrayerCalculationMethod.dubai;
    }

    // Kuwait
    if (code == 'KW') return PrayerCalculationMethod.kuwait;

    // Qatar
    if (code == 'QA') return PrayerCalculationMethod.qatar;

    // Turkey
    if (code == 'TR') return PrayerCalculationMethod.turkey;

    // Iran
    if (code == 'IR') return PrayerCalculationMethod.tehran;

    // Pakistan, India, Bangladesh, Afghanistan
    if (['PK', 'IN', 'BD', 'AF'].contains(code)) {
      return PrayerCalculationMethod.karachi;
    }

    // Singapore, Malaysia, Indonesia, Brunei
    if (['SG', 'MY', 'ID', 'BN'].contains(code)) {
      return PrayerCalculationMethod.singapore;
    }

    // North America
    if (['US', 'CA', 'MX'].contains(code)) {
      return PrayerCalculationMethod.isna;
    }

    // Morocco
    if (code == 'MA') return PrayerCalculationMethod.morocco;

    // Algeria
    if (code == 'DZ') return PrayerCalculationMethod.algeria;

    // Tunisia
    if (code == 'TN') return PrayerCalculationMethod.tunisia;

    // Libya, Sudan (use Egyptian)
    if (['LY', 'SD'].contains(code)) {
      return PrayerCalculationMethod.egyptian;
    }

    // Jordan, Palestine, Syria, Lebanon, Iraq (use Umm Al-Qura or MWL)
    if (['JO', 'PS', 'SY', 'LB', 'IQ'].contains(code)) {
      return PrayerCalculationMethod.ummAlQura;
    }

    // Europe, UK, other countries - use Muslim World League
    return PrayerCalculationMethod.muslimWorldLeague;
  }

  /// Get current madhab setting
  String _getMadhab() {
    return _prefs.getString(_keyMadhab) ?? 'shafi';
  }

  /// Save user's preferred calculation method
  Future<void> setCalculationMethod(PrayerCalculationMethod method) async {
    await _prefs.setString(_keyCalculationMethod, method.name);
    await _prefs.setBool(_keyManualMethodOverride, true);
  }

  /// Clear manual method override (use auto-detect)
  Future<void> clearMethodOverride() async {
    await _prefs.setBool(_keyManualMethodOverride, false);
  }

  /// Set madhab for Asr calculation
  Future<void> setMadhab(String madhab) async {
    await _prefs.setString(_keyMadhab, madhab);
  }

  /// Save user's country for method auto-detection
  Future<void> setUserCountry(String countryCode) async {
    await _prefs.setString(_keyUserCountry, countryCode);
  }

  /// Get current calculation method name
  PrayerCalculationMethod getCurrentMethod(String? countryCode) {
    return _getCalculationMethod(countryCode);
  }

  /// Get all available calculation methods
  List<PrayerCalculationMethod> getAvailableMethods() {
    return PrayerCalculationMethod.values
        .where((m) => m != PrayerCalculationMethod.other)
        .toList();
  }

  /// Get display name for calculation method
  String getMethodDisplayName(PrayerCalculationMethod method, bool isArabic) {
    final names = {
      PrayerCalculationMethod.egyptian: isArabic
          ? 'الهيئة المصرية العامة للمساحة'
          : 'Egyptian General Authority',
      PrayerCalculationMethod.ummAlQura: isArabic
          ? 'أم القرى (مكة المكرمة)'
          : 'Umm Al-Qura, Makkah',
      PrayerCalculationMethod.muslimWorldLeague: isArabic
          ? 'رابطة العالم الإسلامي'
          : 'Muslim World League',
      PrayerCalculationMethod.isna: isArabic
          ? 'الجمعية الإسلامية لأمريكا الشمالية'
          : 'ISNA (North America)',
      PrayerCalculationMethod.karachi: isArabic
          ? 'جامعة العلوم الإسلامية كراتشي'
          : 'University of Karachi',
      PrayerCalculationMethod.dubai: isArabic ? 'الإمارات' : 'Dubai / UAE',
      PrayerCalculationMethod.kuwait: isArabic ? 'الكويت' : 'Kuwait',
      PrayerCalculationMethod.qatar: isArabic ? 'قطر' : 'Qatar',
      PrayerCalculationMethod.singapore: isArabic ? 'سنغافورة' : 'Singapore',
      PrayerCalculationMethod.tehran: isArabic
          ? 'معهد الجيوفيزياء - طهران'
          : 'Tehran (Geophysics)',
      PrayerCalculationMethod.turkey: isArabic
          ? 'رئاسة الشؤون الدينية التركية'
          : 'Diyanet (Turkey)',
      PrayerCalculationMethod.morocco: isArabic ? 'المغرب' : 'Morocco',
      PrayerCalculationMethod.algeria: isArabic ? 'الجزائر' : 'Algeria',
      PrayerCalculationMethod.tunisia: isArabic ? 'تونس' : 'Tunisia',
      PrayerCalculationMethod.other: isArabic ? 'أخرى' : 'Other',
    };
    return names[method] ?? method.name;
  }

  /// Check if user has set a manual method override
  bool hasManualMethodOverride() {
    return _prefs.getBool(_keyManualMethodOverride) ?? false;
  }
}
