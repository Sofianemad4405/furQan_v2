import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah_meta.dart';
import 'package:furqan/core/dumb/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/core/dumb/reading/presentation/widgets/dialogs/surah_selection_dialog.dart';

class ReadingLandingScreen extends StatefulWidget {
  const ReadingLandingScreen({super.key});

  @override
  State<ReadingLandingScreen> createState() => _ReadingLandingScreenState();
}

class _ReadingLandingScreenState extends State<ReadingLandingScreen> {
  List<SurahMeta> surahs = [];
  @override
  void initState() {
    super.initState();
    _getSurahs();
  }

  void _getSurahs() async {
    final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
    surahs = await getAllSurahMetaUseCase();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  // Large Icon with Glow
                  Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                // ignore: deprecated_member_use
                                const Color(0xFF059669).withValues(alpha: 0.2),
                                Colors.transparent,
                              ]
                            : [
                                // ignore: deprecated_member_use
                                const Color(0xFF10B981).withValues(alpha: 0.2),
                                Colors.transparent,
                              ],
                      ),
                      border: Border.all(
                        color: isDark
                            // ignore: deprecated_member_use
                            ? Colors.white.withValues(alpha: 0.1)
                            // ignore: deprecated_member_use
                            : const Color(0xFF10B981).withValues(alpha: 0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          // ignore: deprecated_member_use
                          color: const Color(0xFF10B981).withValues(alpha: 0.2),
                          blurRadius: 60,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 64,
                      color: isDark
                          ? const Color(0xFF34D399)
                          : const Color(0xFF059669),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Title
                  Text(
                    'reading_journey_title'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Subtitle
                  Text(
                    'reading_journey_desc'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark
                          ? Colors.blueGrey[400]
                          : Colors.blueGrey[600],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // CTA Button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _showSurahDialog(context, surahs),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(
                          0xFF059669,
                        ).withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        'reading_choose_surah_btn'.tr(),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: context.locale.languageCode == 'ar'
                              ? 'IBM Plex Sans Arabic'
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSurahDialog(BuildContext context, List<SurahMeta> surahs) async {
    // If surahs are not loaded yet, load them first
    if (surahs.isEmpty) {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final loadedSurahs = await getAllSurahMetaUseCase();
      if (loadedSurahs.isNotEmpty) {
        setState(() {
          this.surahs = loadedSurahs;
        });
        surahs = loadedSurahs;
      }
    }

    if (!mounted) return;

    showGeneralDialog(
      // ignore: use_build_context_synchronously
      context: context,
      barrierDismissible: true,
      barrierLabel: 'reading_select_surah'.tr(),
      pageBuilder: (_, __, ___) => SurahSelectionDialog(surahs: surahs),
      transitionBuilder: (ctx, a1, a2, child) => Transform.scale(
        scale: Curves.easeOutBack.transform(a1.value),
        child: child,
      ),
    );
  }
}
