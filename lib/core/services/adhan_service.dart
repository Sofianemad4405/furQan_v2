import 'package:shared_preferences/shared_preferences.dart';

class AdhanReciter {
  final String id;
  final String nameEn;
  final String nameAr;

  const AdhanReciter({
    required this.id,
    required this.nameEn,
    required this.nameAr,
  });

  String getName(bool isArabic) => isArabic ? nameAr : nameEn;
}

class AdhanService {
  static const String _selectedReciterKey = 'selected_adhan_reciter';
  static const String _defaultReciterId = 'adhan_adhan_mecca';
  static const String _androidPackageName = 'com.sofiiiaaan.furqan';

  static const List<AdhanReciter> _reciters = [
    AdhanReciter(
      id: 'adhan_abdul_basit',
      nameEn: 'Abdul Basit',
      nameAr: 'عبد الباسط',
    ),
    AdhanReciter(
      id: 'adhan_abdul_ghaffar',
      nameEn: 'Abdul Ghaffar',
      nameAr: 'عبد الغفار',
    ),
    AdhanReciter(
      id: 'adhan_abdul_hakam',
      nameEn: 'Abdul Hakam',
      nameAr: 'عبد الحكم',
    ),
    AdhanReciter(
      id: 'adhan_adhan_al_aqsa',
      nameEn: 'Adhan Al-Aqsa',
      nameAr: 'أذان الأقصى',
    ),
    AdhanReciter(
      id: 'adhan_adhan_egypt',
      nameEn: 'Adhan Egypt',
      nameAr: 'أذان مصر',
    ),
    AdhanReciter(
      id: 'adhan_adhan_halab',
      nameEn: 'Adhan Halab',
      nameAr: 'أذان حلب',
    ),
    AdhanReciter(
      id: 'adhan_adhan_madinah',
      nameEn: 'Adhan Madinah',
      nameAr: 'أذان المدينة',
    ),
    AdhanReciter(
      id: 'adhan_adhan_mecca',
      nameEn: 'Adhan Mecca',
      nameAr: 'أذان مكة',
    ),
    AdhanReciter(
      id: 'adhan_al_hussaini',
      nameEn: 'Al-Hussaini',
      nameAr: 'الحسيني',
    ),
    AdhanReciter(
      id: 'adhan_bakir_bash',
      nameEn: 'Bakir Bash',
      nameAr: 'بكير باش',
    ),
    AdhanReciter(id: 'adhan_hafez', nameEn: 'Hafez', nameAr: 'حافظ'),
    AdhanReciter(
      id: 'adhan_hafiz_murad',
      nameEn: 'Hafiz Murad',
      nameAr: 'حافظ مراد',
    ),
    AdhanReciter(id: 'adhan_minshawi', nameEn: 'Minshawi', nameAr: 'المنشاوي'),
    AdhanReciter(
      id: 'adhan_naghshbandi',
      nameEn: 'Naghshbandi',
      nameAr: 'نقشبندي',
    ),
    AdhanReciter(id: 'adhan_saber', nameEn: 'Saber', nameAr: 'صابر'),
    AdhanReciter(
      id: 'adhan_sharif_doman',
      nameEn: 'Sharif Doman',
      nameAr: 'شريف دومان',
    ),
    AdhanReciter(
      id: 'adhan_yusuf_islam',
      nameEn: 'Yusuf Islam',
      nameAr: 'يوسف إسلام',
    ),
  ];

  static const Map<String, String> _legacyReciterIdMap = {
    'makkah': _defaultReciterId,
    'athan_makkah': _defaultReciterId,
    'athan_mecca': _defaultReciterId,
    'adhan_makkah': _defaultReciterId,
    'adhan_mecca': _defaultReciterId,
    'minshawi': 'adhan_minshawi',
    'mecca': _defaultReciterId,
    'madinah': 'adhan_adhan_madinah',
    'egypt': 'adhan_adhan_egypt',
    'adhan_adhan_al-aqsa': 'adhan_adhan_al_aqsa',
    'adhan_al-hussaini': 'adhan_al_hussaini',
  };

  Future<List<AdhanReciter>> getReciters() async {
    return _reciters;
  }

  Future<String> getSelectedReciterId() async {
    final prefs = await SharedPreferences.getInstance();
    final storedId = prefs.getString(_selectedReciterKey);
    return _normalizeReciterId(storedId);
  }

  Future<void> setSelectedReciterId(String reciterId) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedId = _normalizeReciterId(reciterId);
    await prefs.setString(_selectedReciterKey, normalizedId);
  }

  Future<AdhanReciter> getSelectedReciter() async {
    final selectedId = await getSelectedReciterId();
    return _reciters.firstWhere((reciter) => reciter.id == selectedId);
  }

  String getRawAdhanUri(String id) {
    final normalizedId = _normalizeReciterId(id);
    return 'android.resource://$_androidPackageName/raw/$normalizedId';
  }

  String getAdhanAssetPath(String id) {
    final normalizedId = _normalizeReciterId(id);
    return 'assets/Sounds/$normalizedId.mp3';
  }

  String normalizeReciterId(String? reciterId) {
    return _normalizeReciterId(reciterId);
  }

  String _normalizeReciterId(String? reciterId) {
    final mappedId = _legacyReciterIdMap[reciterId] ?? reciterId;
    final exists = _reciters.any((reciter) => reciter.id == mappedId);
    return exists ? mappedId! : _defaultReciterId;
  }
}
