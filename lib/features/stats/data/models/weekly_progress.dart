import 'package:furqan/core/dumb/stats/data/enums/stats_enums.dart';

class WeeklyProgress {
  final String day;
  final int ayahsRead;
  final int surahsCompleted;
  final int listeningMinutes;
  final int readingMinutes;

  WeeklyProgress({
    required this.day,
    required this.ayahsRead,
    required this.surahsCompleted,
    required this.listeningMinutes,
    required this.readingMinutes,
  });

  /// Get value based on selected metric
  int getValueForMetric(ChartMetric metric) {
    switch (metric) {
      case ChartMetric.ayahsRead:
        return ayahsRead;
      case ChartMetric.surahsCompleted:
        return surahsCompleted;
      case ChartMetric.listeningMinutes:
        return listeningMinutes;
    }
  }
}
