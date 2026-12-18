import 'dart:convert';
import 'package:furqan/features/azkar_duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar_duaas/domain/zikr_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Standard tasbih presets represented as [ZikrItemEntity] so the Tasbih
/// corner reuses [ZikrProgress] without introducing a second counter type.
class TasbihPresets {
  static const List<ZikrItemEntity> defaults = [
    ZikrItemEntity(
      id: 9001,
      arabicText: 'سُبْحَانَ اللَّهِ',
      translatedText: 'Glory be to Allah',
      languageArabicTranslatedText: 'SubhanAllah',
      repeatCount: 33,
      audioUrl: '',
    ),
    ZikrItemEntity(
      id: 9002,
      arabicText: 'الْحَمْدُ لِلَّهِ',
      translatedText: 'All praise is due to Allah',
      languageArabicTranslatedText: 'Alhamdulillah',
      repeatCount: 33,
      audioUrl: '',
    ),
    ZikrItemEntity(
      id: 9003,
      arabicText: 'اللَّهُ أَكْبَرُ',
      translatedText: 'Allah is the Greatest',
      languageArabicTranslatedText: 'Allahu Akbar',
      repeatCount: 33,
      audioUrl: '',
    ),
    ZikrItemEntity(
      id: 9004,
      arabicText: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ',
      translatedText: 'I seek forgiveness from Allah the Almighty',
      languageArabicTranslatedText: 'Astaghfirullah',
      repeatCount: 100,
      audioUrl: '',
    ),
    ZikrItemEntity(
      id: 9005,
      arabicText: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      translatedText: 'There is no deity worthy of worship except Allah alone',
      languageArabicTranslatedText: 'La ilaha illallah',
      repeatCount: 100,
      audioUrl: '',
    ),
    ZikrItemEntity(
      id: 9006,
      arabicText: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
      translatedText: 'O Allah, send peace and blessings upon Prophet Muhammad',
      languageArabicTranslatedText: 'Salawat',
      repeatCount: 100,
      audioUrl: '',
    ),
  ];

  static ZikrItemEntity withTarget(ZikrItemEntity item, int target) {
    return ZikrItemEntity(
      id: item.id,
      arabicText: item.arabicText,
      translatedText: item.translatedText,
      languageArabicTranslatedText: item.languageArabicTranslatedText,
      repeatCount: target < 1 ? 1 : target,
      audioUrl: item.audioUrl,
    );
  }
}

/// Persists Tasbih counts into [ZikrProgress] and tracks total lifetime taps.
class TasbihStorage {
  static const String _countsKey = 'tasbih_counts_v1';
  static const String _totalKey = 'tasbih_total_v1';
  static const String _selectedIdKey = 'tasbih_selected_id_v1';

  static Future<({int total, int selectedId})> restoreInto(
    ZikrProgress progress,
    List<ZikrItemEntity> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_countsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        for (final item in items) {
          final count = (decoded['${item.id}'] as num?)?.toInt() ?? 0;
          progress.restore(item, count);
        }
      } catch (_) {}
    }
    return (
      total: prefs.getInt(_totalKey) ?? 0,
      selectedId: prefs.getInt(_selectedIdKey) ?? items.first.id,
    );
  }

  static Future<void> save({
    required ZikrProgress progress,
    required List<ZikrItemEntity> items,
    required int total,
    required int selectedId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final map = <String, int>{
      for (final item in items) '${item.id}': progress.countOf(item),
    };
    await prefs.setString(_countsKey, jsonEncode(map));
    await prefs.setInt(_totalKey, total);
    await prefs.setInt(_selectedIdKey, selectedId);
  }
}
