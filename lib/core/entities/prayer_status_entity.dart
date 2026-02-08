enum PrayerStatusType { nextPrayer, iqama }

class PrayerStatusEntity {
  final PrayerStatusType type;
  final String prayerNameKey; // e.g., 'prayer_fajr'
  final DateTime
  targetTime; // When this status ends (e.g., prayer time or iqama time)
  final Duration remaining;
  final String
  nextPrayerNameKey; // Always the prayer name (e.g. Fajr) even during Iqama countdown

  const PrayerStatusEntity({
    required this.type,
    required this.prayerNameKey,
    required this.targetTime,
    required this.remaining,
    required this.nextPrayerNameKey,
  });
}
