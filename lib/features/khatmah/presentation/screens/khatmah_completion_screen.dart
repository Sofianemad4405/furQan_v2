import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart'; // Added
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';

/// Completion screen shown when the user finishes the entire Khatmah.
class KhatmahCompletionScreen extends StatefulWidget {
  const KhatmahCompletionScreen({super.key});

  @override
  State<KhatmahCompletionScreen> createState() =>
      _KhatmahCompletionScreenState();
}

class _KhatmahCompletionScreenState extends State<KhatmahCompletionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : FurqanColors.night;
    final subColor = isDark ? Colors.blueGrey[300]! : Colors.blueGrey[600]!;
    final isArabic = context.locale.languageCode == 'ar';

    return Stack(
      children: [
        const AnimatedBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(FurqanSpace.xxl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated trophy/check icon
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFFFD700,
                              ).withValues(alpha: 0.4),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          FlutterIslamicIcons.quran, // Updated
                          color: Colors.white,
                          size: 64,
                        ),
                      ),
                    ),
                    const SizedBox(height: FurqanSpace.xxl),

                    // Congratulation text
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: Column(
                        children: [
                          Text(
                            'khatmah_congrats_title'.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              fontFamily: isArabic
                                  ? FurqanType.arabicFamily
                                  : null,
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.md),
                          Text(
                            'khatmah_congrats_subtitle'.tr(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: subColor,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.xl),

                          // Quranic verse
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.amber.withValues(alpha: 0.08)
                                  : const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(FurqanRadius.lg),
                              border: Border.all(
                                color: Colors.amber.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  FlutterIslamicIcons.quran, // Updated
                                  color: Colors.amber,
                                  size: 28,
                                ),
                                const SizedBox(height: FurqanSpace.sm),
                                Text(
                                  'وَلَقَدْ يَسَّرْنَا الْقُرْآنَ لِلذِّكْرِ فَهَلْ مِن مُّدَّكِرٍ',
                                  textAlign: TextAlign.center,
                                  textDirection: ui.TextDirection.rtl,
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontFamily: 'Amiri',
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.amber[200]
                                        : Colors.amber[800],
                                    height: 1.8,
                                  ),
                                ),
                                const SizedBox(height: FurqanSpace.sm),
                                Text(
                                  'khatmah_congrats_verse_ref'.tr(),
                                  style: TextStyle(
                                    fontSize: FurqanType.label,
                                    color: subColor,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.xxl),

                          // Star new khatmah button
                          SizedBox(
                            width: double.infinity,
                            height: 56,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                context
                                    .read<KhatmahCubit>()
                                    .dismissCompletion();
                                Navigator.of(context).pop();
                              },
                              icon: const Icon(
                                FlutterIslamicIcons.quran2,
                              ), // Updated
                              label: Text(
                                'khatmah_start_new'.tr(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: FurqanType.arabicFamily,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: EmeraldColors.emerald600,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(FurqanRadius.lg),
                                ),
                                elevation: 0,
                              ),
                            ),
                          ),
                          const SizedBox(height: FurqanSpace.md),

                          // Back to home
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              'khatmah_back_home'.tr(),
                              style: TextStyle(color: subColor, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
