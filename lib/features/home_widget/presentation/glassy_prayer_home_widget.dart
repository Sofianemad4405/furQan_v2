import 'package:flutter/material.dart';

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
class GlassyPrayerHomeWidget extends StatefulWidget {
  final String locationName;
  final String nextPrayerName;
  final String nextPrayerTime;
  final String nextPrayerLabel;
  final DateTime targetDate;
  final List<PrayerWidgetData> prayers;
  final bool isArabic;

  const GlassyPrayerHomeWidget({
    super.key,
    required this.locationName,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.nextPrayerLabel,
    required this.targetDate,
    required this.prayers,
    this.isArabic = false,
  });

  /// Factory with hardcoded demo data – useful for preview / first install.
  factory GlassyPrayerHomeWidget.demo({bool isArabic = false}) {
    final now = DateTime.now();
    final demoTargetDate = now.add(const Duration(hours: 1, minutes: 15));

    if (isArabic) {
      return GlassyPrayerHomeWidget(
        locationName: 'مكة المكرمة',
        nextPrayerName: 'العصر',
        nextPrayerTime: '٣:٤٥',
        nextPrayerLabel: 'الصلاة القادمة',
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
  // Note: Timer is not needed for home screen widgets (rendered to static image)
  // Native Android Chronometer handles live countdown overlay

  // 50 % black
  @override
  Widget build(BuildContext context) {
    // Fixed logical size – will be rendered at a specific pixel resolution.
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: SizedBox(
        width: 380,
        height: 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: GlassyPrayerHomeWidget._bgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withAlpha(20), width: 0.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                // ── TOP ROW ──
                _buildTopRow(),
                const SizedBox(height: 8),
                // ── CENTER ──
                _buildCenter(),
                const Spacer(),
                // ── BOTTOM ROW – 5 prayers ──
                _buildPrayerRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────
  Widget _buildTopRow() {
    const font = 'IBM Plex Sans Arabic';
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            image: const DecorationImage(
              image: AssetImage('assets/images/logo.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 6),

        Text(
          widget.isArabic ? 'الفرقان' : 'FurQan',
          style: const TextStyle(
            color: GlassyPrayerHomeWidget._white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.none,
            fontFamily:
                'IBM Plex Sans Arabic', // Keep brand name in English font often
          ),
        ),
        const Spacer(),
        // Location
        const Icon(
          Icons.location_on_outlined,
          color: GlassyPrayerHomeWidget._dimWhite,
          size: 14,
        ),
        const SizedBox(width: 4),
        Flexible(
          // flex: 4,
          child: Text(
            widget.locationName,
            style: const TextStyle(
              color: GlassyPrayerHomeWidget._dimWhite,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              decoration: TextDecoration.none,
              fontFamily: font,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────
  Widget _buildCenter() {
    const font = 'IBM Plex Sans Arabic';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // BIG COUNTDOWN (Start side)
        // NOTE: The actual ticking countdown is rendered by the native Android widget
        // (android/app/src/main/res/layout/prayer_times_widget.xml) using a Chronometer.
        // We provide the label and layout structure here in the background image.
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
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  fontFamily: font,
                ),
              ),
              // Space reserved for native Android Chronometer overlay
              const SizedBox(height: 44),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // INFO COLUMN (End side)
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
              const SizedBox(height: 2),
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
              const SizedBox(height: 2),
              Text(
                widget.nextPrayerTime,
                style: const TextStyle(
                  color: GlassyPrayerHomeWidget._white, // Secondary info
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

  // ─────────────────────────────────────────────────
  Widget _buildPrayerRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: widget.prayers.map((p) => _buildPrayerItem(p)).toList(),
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
          // Icon with optional glow
          Container(
            padding: const EdgeInsets.all(4),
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
          const SizedBox(height: 4),
          // Name
          Text(
            prayer.name,
            style: TextStyle(
              color: dimColor,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.none,
              fontFamily: widget.isArabic ? 'IBM Plex Sans Arabic' : 'Roboto',
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          // Time
          Text(
            prayer.time,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.none,
              fontFamily: widget.isArabic ? 'IBM Plex Sans Arabic' : 'Roboto',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
