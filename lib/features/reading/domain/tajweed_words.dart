abstract interface class TajweedWords {
  Future<Map<int, List<String>>> getAyahsBySurah(
    int surahNumber, {
    int? start,
    int? end,
  });
}
