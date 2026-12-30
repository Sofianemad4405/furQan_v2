import 'package:furqan/core/entities/date_entity.dart';
import 'package:furqan/core/entities/timings_entity.dart';

class PrayerResponseEntity {
  final TimingsEntity timings;
  final DateEntity date;
  final String timezone;
  final String? countryCode;

  PrayerResponseEntity({
    required this.timings,
    required this.date,
    required this.timezone,
    this.countryCode,
  });
}
