import 'package:flutter/material.dart';

/// Data model for the Azkar widget
class AzkarWidgetData {
  final String categoryTitle;
  final String text; // Arabic Text
  final String? translation; // English/Localized translation
  final int count; // Current progress count
  final int target; // Target repeat count
  final bool isArabic;

  const AzkarWidgetData({
    required this.categoryTitle,
    required this.text,
    this.translation,
    required this.count,
    required this.target,
    this.isArabic = false,
  });
}

/// The "Glassy Azkar" home-screen widget rendered as a Flutter widget.
///
/// This widget is drawn in-process by Flutter, captured to an image via
/// [home_widget], and pushed to the native home-screen surface.
class GlassyAzkarHomeWidget extends StatelessWidget {
  final AzkarWidgetData data;

  const GlassyAzkarHomeWidget({super.key, required this.data});

  /// Factory with hardcoded demo data – useful for preview.
  factory GlassyAzkarHomeWidget.demo({bool isArabic = false}) {
    if (isArabic) {
      return const GlassyAzkarHomeWidget(
        data: AzkarWidgetData(
          categoryTitle: 'أذكار الصباح',
          text:
              'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا ، وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
          count: 0,
          target: 1,
          isArabic: true,
        ),
      );
    }
    return const GlassyAzkarHomeWidget(
      data: AzkarWidgetData(
        categoryTitle: 'Morning Azkar',
        text:
            'O Allah, by You we enter the morning and by You we enter the evening, by You we live and by You we die, and to You is the Final Return.',
        count: 0,
        target: 1,
        isArabic: false,
      ),
    );
  }

  // ──────────────────── colours ────────────────────
  static const _gold = Color(0xFFD4A843);
  static const _white = Colors.white;
  static const _dimWhite = Color(0xCCFFFFFF);
  static const _bgColor = Color(0x80000000); // 50% black

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: data.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: SizedBox(
        width: 380,
        height: 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            decoration: BoxDecoration(
              color: _bgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withAlpha(20), width: 0.5),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── TOP ROW: Category & App Icon ──
                _buildTopRow(),
                const Spacer(),

                // ── CENTER: Dhikr Text ──
                Expanded(
                  flex: 5,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          data.text,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (data.translation != null &&
                            data.translation!.isNotEmpty &&
                            !data.isArabic) ...[
                          const SizedBox(height: 6),
                          Text(
                            data.translation!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: _dimWhite,
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // ── BOTTOM ROW: Controls (Counter & Next) ──
                // NOTE: Actual interactivity requires native defined areas.
                // We render the visual state here.
                _buildControls(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopRow() {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            image: const DecorationImage(
              image: AssetImage('assets/images/logo.png'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          data.categoryTitle,
          style: const TextStyle(
            color: _gold,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            fontFamily: 'IBM Plex Sans Arabic',
          ),
        ),
      ],
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Counter Button Visualization
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: _white.withAlpha(25),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _gold.withAlpha(100), width: 1),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_rounded, color: _gold, size: 16),
              const SizedBox(width: 8),
              Text(
                '${data.count} / ${data.target}',
                style: const TextStyle(
                  color: _white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),

        // Next Button Visualization
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _white.withAlpha(15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.skip_next_rounded,
            color: _dimWhite,
            size: 20,
          ),
        ),
      ],
    );
  }
}
