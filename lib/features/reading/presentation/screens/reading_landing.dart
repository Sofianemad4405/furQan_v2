import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/widgets/dialogs/surah_selection_dialog.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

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
          _buildCTAButton(context, isArabic, responsive),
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
                crossAxisAlignment:
                    isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: _buildTitle(
                      isDark,
                      isArabic,
                      responsive,
                      isArabic ? TextAlign.right : TextAlign.left,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: _buildSubtitle(
                      isDark,
                      isArabic,
                      responsive,
                      isArabic ? TextAlign.right : TextAlign.left,
                    ),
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

  Widget _buildHeroIcon(
    bool isDark,
    double containerSize,
    double iconSize,
  ) {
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
        Icons.menu_book_rounded,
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
