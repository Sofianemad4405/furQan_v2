import 'surah_data.dart';

const int totalSurahs = 114;

/// Arabic name of a surah (1-indexed).
String getSurahNameArabic(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return '';
  return (surah[surahNumber - 1] as Map)['arabic'] as String? ?? '';
}

/// Transliterated English name of a surah (1-indexed).
String getSurahNameEnglish(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return '';
  return (surah[surahNumber - 1] as Map)['name'] as String? ?? '';
}

/// English meaning/translation of a surah name (1-indexed).
String getSurahMeaning(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return '';
  return (surah[surahNumber - 1] as Map)['english'] as String? ?? '';
}

/// Number of ayahs in a surah (1-indexed).
int getVerseCount(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return 0;
  return (surah[surahNumber - 1] as Map)['aya'] as int? ?? 0;
}

/// Revelation place - `"Makkah"` or `"Madinah"`.
String getPlace(int surahNumber) {
  if (surahNumber < 1 || surahNumber > totalSurahs) return '';
  return (surah[surahNumber - 1] as Map)['place'] as String? ?? '';
}
