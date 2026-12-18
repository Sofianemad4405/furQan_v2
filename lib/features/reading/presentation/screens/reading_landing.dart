import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/screens/qcf_lite_mushaf_screen.dart';
import 'package:furqan/features/reading/presentation/widgets/dialogs/surah_selection_dialog.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

class ReadingLandingScreen extends StatefulWidget {
  const ReadingLandingScreen({super.key});

  @override
  State<ReadingLandingScreen> createState() => _ReadingLandingScreenState();
}

class _ReadingLandingScreenState extends State<ReadingLandingScreen> {
  List<SurahMeta> surahs = [];
  late final ResumeJourneyService _resumeService;

  @override
  void initState() {
    super.initState();
    _resumeService = sl<ResumeJourneyService>();
    _resumeService.addListener(_onResumeChanged);
    _getSurahs();
  }

  @override
  void dispose() {
    _resumeService.removeListener(_onResumeChanged);
    super.dispose();
  }

  void _onResumeChanged() {
    if (mounted) setState(() {});
  }

  void _getSurahs() async {
    final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
    surahs = await getAllSurahMetaUseCase();
    if (mounted) setState(() {});
  }

  void _openLastMushafPage(BuildContext context) {
    final savedPage = _resumeService.qcfLastPage;
    final savedSurah = _resumeService.qcfLastSurah ?? 1;
    final savedAyah = savedPage == null ? _resumeService.qcfLastAyah : null;
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => QcfLiteMushafScreen(
          initialSurahNumber: savedSurah,
          initialAyahNumber: savedAyah,
          initialPage: savedPage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;
    final isArabic = context.locale.languageCode == 'ar';

    // Consistent icon sizing (matches Search Landing)
    final iconContainerSize = isLandscape
        ? (MediaQuery.of(context).size.height * 0.35).clamp(80.0, 120.0)
        : responsive.sp(130).clamp(100.0, 150.0);
    final iconSize = iconContainerSize * 0.4;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (isLandscape) {
              return _buildLandscapeLayout(
                context,
                isDark,
                isArabic,
                responsive,
                iconContainerSize,
                iconSize,
              );
            }
            return _buildPortraitLayout(
              context,
              isDark,
              isArabic,
              responsive,
              iconContainerSize,
              iconSize,
            );
          },
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    bool isDark,
    bool isArabic,
    Responsive responsive,
    double iconContainerSize,
    double iconSize,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(24),
        vertical: responsive.sp(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(height: responsive.sp(24)),
          _buildHeroIcon(isDark, iconContainerSize, iconSize),
          SizedBox(height: responsive.sp(32)),
          _buildTitle(isDark, isArabic, responsive, TextAlign.center),
          SizedBox(height: responsive.sp(12)),
          _buildSubtitle(isDark, isArabic, responsive, TextAlign.center),
          SizedBox(height: responsive.sp(32)),
          Center(child: _buildCTAButton(context, isArabic, responsive)),
          SizedBox(height: responsive.sp(32)),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    bool isDark,
    bool isArabic,
    Responsive responsive,
    double iconContainerSize,
    double iconSize,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left side: Icon
            Expanded(
              flex: 4,
              child: Center(
                child: _buildHeroIcon(isDark, iconContainerSize, iconSize),
              ),
            ),
            const SizedBox(width: 32),
            // Right side: Text and button
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitle(isDark, isArabic, responsive, TextAlign.center),
                  const SizedBox(height: 12),
                  _buildSubtitle(
                    isDark,
                    isArabic,
                    responsive,
                    TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Center(child: _buildCTAButton(context, isArabic, responsive)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroIcon(bool isDark, double containerSize, double iconSize) {
    return Container(
      width: containerSize,
      height: containerSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF059669).withValues(alpha: 0.2),
                  Colors.transparent,
                ]
              : [
                  const Color(0xFF10B981).withValues(alpha: 0.2),
                  Colors.transparent,
                ],
        ),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : const Color(0xFF10B981).withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.2),
            blurRadius: containerSize * 0.3,
            spreadRadius: containerSize * 0.05,
          ),
        ],
      ),
      child: Icon(
        FlutterIslamicIcons.quran,
        size: iconSize,
        color: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
      ),
    );
  }

  Widget _buildTitle(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    TextAlign align,
  ) {
    return Text(
      'reading_journey_title'.tr(),
      textAlign: align,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: responsive.fontSize(24),
        height: 1.2,
        fontWeight: FontWeight.bold,
        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
        color: isDark ? Colors.white : const Color(0xFF1E293B),
      ),
    );
  }

  Widget _buildSubtitle(
    bool isDark,
    bool isArabic,
    Responsive responsive,
    TextAlign align,
  ) {
    return Text(
      'reading_journey_desc'.tr(),
      textAlign: align,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: responsive.fontSize(13),
        height: 1.5,
        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
        color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[600],
      ),
    );
  }

  Widget _buildCTAButton(
    BuildContext context,
    bool isArabic,
    Responsive responsive,
  ) {
    final hasResume = _resumeService.hasQcfProgress;
    final savedPage = _resumeService.qcfLastPage;

    if (!hasResume) {
      return SizedBox(
        height: 48,
        child: ElevatedButton(
          onPressed: () => _showSurahDialog(context, surahs),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF059669),
            foregroundColor: Colors.white,
            elevation: 6,
            shadowColor: const Color(0xFF059669).withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            'reading_choose_surah_btn'.tr(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
            ),
          ),
        ),
      );
    }

    final resumeLabel = savedPage != null
        ? '${'home_continue_reading'.tr()} · ${'reading_page_of'.tr(namedArgs: {'page': localizeNumber(savedPage, context)})}'
        : 'home_continue_reading'.tr();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () => _openLastMushafPage(context),
            icon: const Icon(FlutterIslamicIcons.quran, size: 18),
            label: Text(
              resumeLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF059669),
              foregroundColor: Colors.white,
              elevation: 6,
              shadowColor: const Color(0xFF059669).withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 44,
          child: OutlinedButton(
            onPressed: () => _showSurahDialog(context, surahs),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF059669),
              side: const BorderSide(color: Color(0xFF059669)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'reading_choose_surah_btn'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showSurahDialog(BuildContext context, List<SurahMeta> surahs) async {
    log("kiki");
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
      pageBuilder: (context, anim1, anim2) =>
          SurahSelectionDialog(surahs: surahs),
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: CurvedAnimation(
            parent: anim1,
            curve: Curves.easeOutBack,
          ).value,
          child: Opacity(opacity: anim1.value, child: child),
        );
      },
    );
  }
}
