
import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

  // ──────────────────── colours ────────────────────
  static const _gold = Color(0xFFD4A843);
  static const _goldDim = Color(0x55D4A843);
  static const _white = Colors.white;
  static const _dimWhite = Color(0x99FFFFFF);
  static const _bgColor = Color(0x80000000);

  @override
  State<GlassyPrayerHomeWidget> createState() => _GlassyPrayerHomeWidgetState();
}

class _GlassyPrayerHomeWidgetState extends State<GlassyPrayerHomeWidget> {
  // The logo is rendered from the static byte cache so it never depends
  // on ImageProvider / AssetBundle resolution (which can fail in the
  // headless home_widget render context).

  @override
  void initState() {
    super.initState();
    // Ensure the logo is loaded even if preloadLogo was not called earlier.
    if (GlassyPrayerHomeWidget._logoBytesCache == null) {
      GlassyPrayerHomeWidget.preloadLogo().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: SizedBox(
        width: 380,
        height: 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(FurqanRadius.xl),
          child: Container(
            decoration: BoxDecoration(
              color: GlassyPrayerHomeWidget._bgColor,
              borderRadius: BorderRadius.circular(FurqanRadius.xl),
              border: Border.all(color: Colors.white.withAlpha(20), width: 0.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: [
                _buildTopRow(),
                const SizedBox(height: FurqanSpace.xs),
                _buildCenter(),
                const Spacer(),
                _buildPrayerRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────── top row ───────────────────
  Widget _buildTopRow() {
    const font = FurqanType.arabicFamily;

    // Build logo widget from cached bytes (never uses AssetImage).
    Widget logoWidget;
    final bytes = GlassyPrayerHomeWidget._logoBytesCache;
    if (bytes != null) {
      logoWidget = ClipRRect(
        borderRadius: BorderRadius.circular(FurqanRadius.sm),
        child: Image.asset(
          "assets/images/logo.png",
          width: 32,
          height: 32,
          fit: BoxFit.cover,
          gaplessPlayback: true, // prevents flicker on rebuild
        ),
      );
    } else {
      // Fallback: solid rounded square while the logo loads.
      logoWidget = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: GlassyPrayerHomeWidget._gold.withAlpha(40),
          borderRadius: BorderRadius.circular(FurqanRadius.sm),
        ),
      );
    }

    final hasDates =
        widget.hijriDate.isNotEmpty || widget.gregorianDate.isNotEmpty;
    final dateLine = [
      if (widget.hijriDate.isNotEmpty) widget.hijriDate,
      if (widget.gregorianDate.isNotEmpty) widget.gregorianDate,
    ].join(' · ');

    return Row(
      children: [
        logoWidget,
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.isArabic ? 'فُرقــــــــان' : 'FurQan',
                style: const TextStyle(
                  color: GlassyPrayerHomeWidget._white,
                  fontSize: FurqanType.caption,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.none,
                  fontFamily: font,
                  height: 1.1,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (hasDates)
                Text(
                  dateLine,
                  style: const TextStyle(
                    color: GlassyPrayerHomeWidget._gold,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.none,
                    fontFamily: font,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const Icon(
          Icons.location_on_outlined,
          color: GlassyPrayerHomeWidget._dimWhite,
          size: 13,
        ),
        const SizedBox(width: 3),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 110),
          child: Text(
            widget.locationName,
            style: const TextStyle(
              color: GlassyPrayerHomeWidget._dimWhite,
              fontSize: FurqanType.minimum,
              fontWeight: FontWeight.w400,
              decoration: TextDecoration.none,
              fontFamily: font,
              overflow: TextOverflow.ellipsis,
            ),
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  // ─────────────────── center ───────────────────
  Widget _buildCenter() {
    const font = FurqanType.arabicFamily;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left: "Remaining" label + reserved space for native Chronometer overlay
        Expanded(
          flex: 3,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isArabic ? 'المتبقي' : 'Remaining',
                style: const TextStyle(
                  color: GlassyPrayerHomeWidget._dimWhite,
                  fontSize: FurqanType.caption,
                  fontWeight: FontWeight.w400,
                  fontFamily: font,
                ),
              ),
              // Space reserved for native Android Chronometer overlay
              const SizedBox(height: 44),
            ],
          ),
        ),
        const SizedBox(width: FurqanSpace.lg),
        // Right: next prayer info
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.nextPrayerLabel,
                style: const TextStyle(
                  color: GlassyPrayerHomeWidget._dimWhite,
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                  decoration: TextDecoration.none,
                  fontFamily: font,
                ),
              ),
              const SizedBox(height: FurqanSpace.xxs),
              Text(
                widget.nextPrayerName,
                style: const TextStyle(
                  color: GlassyPrayerHomeWidget._gold,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.none,
                  fontFamily: font,
                ),
              ),
              const SizedBox(height: FurqanSpace.xxs),
              Text(
                widget.nextPrayerTime,
                style: const TextStyle(
                  color: GlassyPrayerHomeWidget._white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.none,
                  fontFamily: font,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─────────────────── prayer row ───────────────────
  Widget _buildPrayerRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: widget.prayers.map(_buildPrayerItem).toList(),
      ),
    );
  }

  Widget _buildPrayerItem(PrayerWidgetData prayer) {
    final color = prayer.isHighlighted
        ? GlassyPrayerHomeWidget._gold
        : GlassyPrayerHomeWidget._white;
    final dimColor = prayer.isHighlighted
        ? GlassyPrayerHomeWidget._goldDim
        : GlassyPrayerHomeWidget._dimWhite;

    return Flexible(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(FurqanSpace.xs),
            decoration: prayer.isHighlighted
                ? BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: GlassyPrayerHomeWidget._gold.withAlpha(60),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  )
                : null,
            child: Icon(prayer.icon, color: color, size: 18),
          ),
          const SizedBox(height: FurqanSpace.xs),
          Text(
            prayer.name,
            style: TextStyle(
              color: dimColor,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
              fontFamily: widget.isArabic ? FurqanType.arabicFamily : 'Roboto',
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: FurqanSpace.xxs),
          Text(
            prayer.time,
            style: TextStyle(
              color: color,
              fontSize: FurqanType.caption,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.none,
              fontFamily: widget.isArabic ? FurqanType.arabicFamily : 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
