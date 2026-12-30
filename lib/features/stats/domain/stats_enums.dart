enum StatsPeriod { last7Days, weekly, monthly, specificDate }

/// Metrics available for chart display (replacing Hasanat)
enum ChartMetric {
  ayahsRead,
  surahsCompleted,
  listeningMinutes,
  readingMinutes;

  String get labelKey {
    switch (this) {
      case ChartMetric.ayahsRead:
        return 'stats_metric_ayahs_read';
      case ChartMetric.surahsCompleted:
        return 'stats_metric_surahs_completed';
      case ChartMetric.listeningMinutes:
        return 'stats_metric_listening_minutes';
      case ChartMetric.readingMinutes:
        return 'stats_metric_reading_minutes';
    }
  }

  String get iconName {
    switch (this) {
      case ChartMetric.ayahsRead:
        return 'auto_stories';
      case ChartMetric.surahsCompleted:
        return 'menu_book';
      case ChartMetric.listeningMinutes:
        return 'headphones';
      case ChartMetric.readingMinutes:
        return 'access_time';
    }
  }
}
