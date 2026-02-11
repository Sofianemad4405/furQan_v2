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
class GlassyPrayerHomeWidget extends StatelessWidget {
  final String locationName;
  final String nextPrayerName;
  final String countdown; // e.g. "02:45:30"
  final List<PrayerWidgetData> prayers;

  const GlassyPrayerHomeWidget({
    super.key,
    required this.locationName,
    required this.nextPrayerName,
    required this.countdown,
    required this.prayers,
  });

  /// Factory with hardcoded demo data – useful for preview / first install.
  factory GlassyPrayerHomeWidget.demo() {
    return const GlassyPrayerHomeWidget(
      locationName: 'Cairo, Egypt',
      nextPrayerName: 'Asr',
      countdown: '02:45:30',
      prayers: [
        PrayerWidgetData(
          name: 'Fajr',
          time: '04:15',
          icon: Icons.nights_stay_rounded,
        ),
        PrayerWidgetData(
          name: 'Dhuhr',
          time: '12:20',
          icon: Icons.wb_sunny_rounded,
        ),
        PrayerWidgetData(
          name: 'Asr',
          time: '15:45',
          icon: Icons.wb_twilight_rounded,
          isHighlighted: true,
        ),
        PrayerWidgetData(
          name: 'Maghrib',
          time: '18:30',
          icon: Icons.wb_twilight_rounded,
        ),
        PrayerWidgetData(
          name: 'Isha',
          time: '20:00',
          icon: Icons.dark_mode_rounded,
        ),
      ],
    );
  }

  // ──────────────────── colours ────────────────────
  static const _gold = Color(0xFFD4A843);
  static const _goldDim = Color(0x55D4A843);
  static const _white = Colors.white;
  static const _dimWhite = Color(0x99FFFFFF);
  static const _bgColor = Color(0x80000000); // 50 % black

  @override
  Widget build(BuildContext context) {
    // Fixed logical size – will be rendered at a specific pixel resolution.
    return SizedBox(
      width: 380,
      height: 200,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: _bgColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withAlpha(20),
              width: 0.5,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              // ── TOP ROW ──
              _buildTopRow(),
              const SizedBox(height: 12),
              // ── CENTER ──
              _buildCenter(),
              const Spacer(),
              // ── BOTTOM ROW – 5 prayers ──
              _buildPrayerRow(),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────────────────────────────────
  // TOP: Location (left) – App name & icon (right)
  // ─────────────────────────────────────────────────
  Widget _buildTopRow() {
    return Row(
      children: [
        // Location
        Icon(Icons.location_on_outlined, color: _dimWhite, size: 14),
        const SizedBox(width: 4),
        Text(
          locationName,
          style: const TextStyle(
            color: _dimWhite,
            fontSize: 12,
            fontWeight: FontWeight.w400,
            decoration: TextDecoration.none,
            fontFamily: 'Roboto',
          ),
        ),
        const Spacer(),
        // App identity
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            image: const DecorationImage(
              image: AssetImage('assets/images/logo.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'FurQan',
          style: TextStyle(
            color: _white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.none,
            fontFamily: 'Roboto',
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────
  // CENTER: Countdown + Next prayer
  // ─────────────────────────────────────────────────
  Widget _buildCenter() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Countdown timer
        Text(
          countdown,
          style: const TextStyle(
            color: _white,
            fontSize: 40,
            fontWeight: FontWeight.w300,
            letterSpacing: 2,
            height: 1,
            decoration: TextDecoration.none,
            fontFamily: 'Roboto',
          ),
        ),
        const SizedBox(width: 12),
        // Next prayer label
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Next Prayer',
                style: TextStyle(
                  color: _dimWhite,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                  decoration: TextDecoration.none,
                  fontFamily: 'Roboto',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                nextPrayerName,
                style: const TextStyle(
                  color: _gold,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.none,
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─────────────────────────────────────────────────
  // BOTTOM: 5 prayer times in a row
  // ─────────────────────────────────────────────────
  Widget _buildPrayerRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: prayers.map((p) => _buildPrayerItem(p)).toList(),
      ),
    );
  }

  Widget _buildPrayerItem(PrayerWidgetData prayer) {
    final color = prayer.isHighlighted ? _gold : _white;
    final dimColor = prayer.isHighlighted ? _goldDim : _dimWhite;

    return SizedBox(
      width: 60,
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
                        color: _gold.withAlpha(60),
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
              fontFamily: 'Roboto',
            ),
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
              fontFamily: 'Roboto',
            ),
          ),
        ],
      ),
    );
  }
}
