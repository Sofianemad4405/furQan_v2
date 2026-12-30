import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/features/home_widget/services/prayer_widget_schedule.dart';

/// Data model for a single prayer time entry displayed in the widget.
class PrayerWidgetData {
  final String name;
  final String time;
  final IconData icon;
  final bool isHighlighted;

  const PrayerWidgetData({
    required this.name,
    required this.time,
    required this.icon,
    this.isHighlighted = false,
  });
}

/// The "Glassy Prayer Times" home-screen widget rendered as a Flutter widget.
///
/// This widget is drawn in-process by Flutter, captured to an image via
/// [home_widget], and pushed to the native home-screen surface.
///
/// **Pure renderer** – it must NOT compute countdown, translations,
/// or prayer selection. All data must be pre-computed and passed in.
///
/// The logo asset is eagerly loaded and cached so it is always available
/// on the first build regardless of locale changes.
class GlassyPrayerHomeWidget extends StatefulWidget {
  final String locationName;
  final String nextPrayerName;
  final String nextPrayerTime;
  final String nextPrayerLabel;
  final String hijriDate;
  final String gregorianDate;
  final DateTime targetDate;
  final List<PrayerWidgetData> prayers;
  final bool isArabic;

  const GlassyPrayerHomeWidget({
    super.key,
    required this.locationName,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.nextPrayerLabel,
    this.hijriDate = '',
    this.gregorianDate = '',
    required this.targetDate,
    required this.prayers,
    this.isArabic = false,
  });

  // ── Static logo cache (shared across all instances) ──
  static Uint8List? _logoBytesCache;

  /// Pre-load the logo asset into memory. Call once at app startup
  /// (e.g. from HomeWidgetService.initialize) so the image is always
  /// ready before the first render.
  static Future<void> preloadLogo() async {
    if (_logoBytesCache != null) return;
    try {
      final data = await rootBundle.load('assets/images/logo.png');
      _logoBytesCache = data.buffer.asUint8List();
    } catch (_) {
      // Silently fail – widget will render without logo.
    }
  }

  /// Factory with hardcoded demo data – useful for preview / first install.
  factory GlassyPrayerHomeWidget.demo({bool isArabic = false}) {
    final now = DateTime.now();
    final demoTargetDate = now.add(const Duration(hours: 1, minutes: 15));
    final dualDate = PrayerWidgetSchedule.formatDualDate(
      now,
      isArabic: isArabic,
    );

    if (isArabic) {
      return GlassyPrayerHomeWidget(
        locationName: 'مكة المكرمة',
        nextPrayerName: 'العصر',
        nextPrayerTime: '٣:٤٥',
        nextPrayerLabel: 'الصلاة القادمة',
        hijriDate: dualDate.hijri,
        gregorianDate: dualDate.gregorian,
        targetDate: demoTargetDate,
        isArabic: true,
        prayers: const [
          PrayerWidgetData(
            name: 'الفجر',
            time: '٤:١٥',
            icon: Icons.nights_stay_rounded,
          ),
          PrayerWidgetData(
            name: 'الظهر',
            time: '١٢:٢٠',
            icon: Icons.wb_sunny_rounded,
          ),
          PrayerWidgetData(
            name: 'العصر',
            time: '٣:٤٥',
            icon: Icons.wb_twilight_rounded,
            isHighlighted: true,
          ),
          PrayerWidgetData(
            name: 'المغرب',
            time: '٦:٣٠',
            icon: Icons.wb_twilight_rounded,
          ),
          PrayerWidgetData(
            name: 'العشاء',
            time: '٨:٠٠',
            icon: Icons.dark_mode_rounded,
          ),
        ],
      );
    }
    return GlassyPrayerHomeWidget(
      locationName: 'Cairo, Egypt',
      nextPrayerName: 'Asr',
      nextPrayerTime: '3:45',
      nextPrayerLabel: 'Next Prayer',
      hijriDate: dualDate.hijri,
      gregorianDate: dualDate.gregorian,
      targetDate: demoTargetDate,
      prayers: const [
        PrayerWidgetData(
          name: 'Fajr',
          time: '4:15',
          icon: Icons.nights_stay_rounded,
        ),
        PrayerWidgetData(
          name: 'Dhuhr',
          time: '12:20',
          icon: Icons.wb_sunny_rounded,
        ),
        PrayerWidgetData(
          name: 'Asr',
          time: '3:45',
          icon: Icons.wb_twilight_rounded,
          isHighlighted: true,
        ),
        PrayerWidgetData(
          name: 'Maghrib',
          time: '6:30',
          icon: Icons.wb_twilight_rounded,
        ),
        PrayerWidgetData(
          name: 'Isha',
          time: '8:00',
          icon: Icons.dark_mode_rounded,
        ),
      ],
      isArabic: false,
    );
  }

  @override
  State<GlassyPrayerHomeWidget> createState() => _GlassyPrayerHomeWidgetState();
}

class _GlassyPrayerHomeWidgetState extends State<GlassyPrayerHomeWidget> {
  static const _gold = Color(0xFFF1CF89);
  static const _muted = Color(0xFFC1CECB);
  static const _white = Color(0xFFF8F9F6);

  @override
  void initState() {
    super.initState();
    if (GlassyPrayerHomeWidget._logoBytesCache == null) {
      GlassyPrayerHomeWidget.preloadLogo().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  Text _text(
    String value,
    double size, {
    Color color = _white,
    FontWeight weight = FontWeight.w500,
  }) => Text(
    value,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      inherit: false,
      fontFamily: FurqanType.arabicFamily,
      fontSize: size,
      height: 1.3,
      fontWeight: weight,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final logo = GlassyPrayerHomeWidget._logoBytesCache;
    final dates = [
      widget.hijriDate,
      widget.gregorianDate,
    ].where((date) => date.isNotEmpty).join('  ·  ');
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        width: 380,
        height: 200,
        padding: const EdgeInsets.symmetric(
          horizontal: FurqanSpace.lg,
          vertical: FurqanSpace.md,
        ),
        decoration: BoxDecoration(
          color: const Color(0x80000000),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0x26FFFFFF)),
        ),
        child: Column(
          children: [
            Row(
              children: [
                if (logo != null) ...[
                  ClipOval(
                    child: Image.memory(
                      logo,
                      width: 24,
                      height: 24,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: FurqanSpace.sm),
                ],
                Expanded(child: _text(dates, 11.5, color: _muted)),
                const SizedBox(width: 6),
                const Icon(Icons.location_on_outlined, color: _muted, size: 14),
                const SizedBox(width: 3),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 92),
                  child: _text(widget.locationName, 11.5),
                ),
              ],
            ),
            Expanded(
              child: Row(
                children: [
                  // Leave room for the host's live countdown.
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _text(
                          widget.isArabic ? 'المتبقي' : 'Remaining',
                          12,
                          color: _muted,
                        ),
                        const SizedBox(height: 39),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _text(widget.nextPrayerLabel, 12, color: _muted),
                        const SizedBox(height: FurqanSpace.xs),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            children: [
                              _text(
                                widget.nextPrayerName,
                                24,
                                color: _gold,
                                weight: FontWeight.w600,
                              ),
                              const SizedBox(width: 9),
                              _text(
                                widget.nextPrayerTime,
                                24,
                                weight: FontWeight.w600,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(children: widget.prayers.map(_prayer).toList()),
          ],
        ),
      ),
    );
  }

  Widget _prayer(PrayerWidgetData prayer) {
    final active = prayer.isHighlighted;
    final color = active ? _gold : _muted;
    return Expanded(
      child: Column(
        children: [
          Container(
            height: 1.5,
            color: active ? _gold : const Color(0x30FFFFFF),
          ),
          const SizedBox(height: 9),
          Icon(prayer.icon, color: color, size: 18),
          const SizedBox(height: 3),
          _text(prayer.name, 12, color: color),
          _text(
            prayer.time,
            15,
            color: active ? _gold : _white,
            weight: FontWeight.w600,
          ),
        ],
      ),
    );
  }
}
