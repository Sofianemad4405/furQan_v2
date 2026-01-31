class NextPrayerInfo {
  final String name;
  final String time;
  final String remaining;
  final String key; // Translation key like 'prayer_fajr', 'prayer_dhuhr', etc.

  NextPrayerInfo({
    required this.name,
    required this.time,
    required this.remaining,
    required this.key,
  });
}
