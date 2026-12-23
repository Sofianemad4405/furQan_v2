import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'tafsir_content.dart';

class UnifiedTafsirDialog extends StatelessWidget {
  final int surahNumber;
  final int ayahNumber;
  final String ayahText;
  final String? surahNameArabic;
  final String? surahNameEnglish;
  final bool isDark;

  const UnifiedTafsirDialog({
    super.key,
    required this.surahNumber,
    required this.ayahNumber,
    required this.ayahText,
    this.surahNameArabic,
    this.surahNameEnglish,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isArabic = context.locale.languageCode == 'ar';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: 700,
        ),
        decoration: BoxDecoration(
          color: isDark ? FurqanColors.night : Colors.white,
          borderRadius: BorderRadius.circular(responsive.radius(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.15),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with close button
            Container(
              padding: EdgeInsets.all(responsive.sp(20)),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [FurqanColors.emeraldBright, FurqanColors.emerald],
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(responsive.radius(24)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'reading_tafsir'.tr(),
                          style: TextStyle(
                            fontSize: responsive.fontSize(20),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: FurqanType.arabicFamily,
                          ),
                        ),
                        SizedBox(height: responsive.sp(4)),
                        Text(
                          '${surahNameEnglish ?? surahNameArabic ?? ''} - ${isArabic ? 'آية' : 'Verse'} $ayahNumber',
                          style: TextStyle(
                            fontSize: responsive.fontSize(14),
                            color: Colors.white.withValues(alpha: 0.9),
                            fontFamily: FurqanType.arabicFamily,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    iconSize: 28,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(FurqanRadius.md),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(responsive.sp(20)),
                child: TafsirContent(
                  surahNumber: surahNumber,
                  ayahNumber: ayahNumber,
                  ayahText: ayahText,
                  isDark: isDark,
                ),
              ),
            ),

            // Footer with close button
            Padding(
              padding: EdgeInsets.all(responsive.sp(16)),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: responsive.sp(12)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(responsive.radius(12)),
                  ),
                ),
                child: Text(
                  'common_cancel'.tr(),
                  style: TextStyle(
                    fontSize: responsive.fontSize(16),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
