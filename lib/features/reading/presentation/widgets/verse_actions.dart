import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'verse_share.dart';
import 'dart:developer' as dev;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/quran/quran_data_service.dart'
    as local_quran;
import 'package:furqan/features/reading/domain/mushaf_text.dart';
import '../../domain/repo/verse_resources.dart';
import '../../domain/entities/mushaf_text_ayah.dart';
import '../../domain/entities/surah.dart';
import '../../domain/entities/verse.dart';
import 'similarity_match_sheet.dart';
import 'shareable_verse_card.dart';
import 'unified_tafsir_dialog.dart';

part 'verse_translation_sheets.dart';

/// Shared verse actions for the printed pages, text reader and Khatmah.
class VerseActions {
  const VerseActions(this.context, {this.ayah});

  final BuildContext context;
  final MushafTextAyah? ayah;

  Future<MushafTextAyah?> _getMushafTextAyah(
    int surahNumber,
    int verseNumber,
  ) async {
    if (ayah != null) return ayah;
    try {
      final surah = await context.read<MushafText>().getSurah(surahNumber);
      return surah?.ayahs.where((a) => a.ayahNumber == verseNumber).firstOrNull;
    } catch (error) {
      dev.log('Could not read ayah', error: error);
      return null;
    }
  }

  Future<void> show(
    int surahNumber,
    int verseNumber, {
    bool bookmarked = false,
    VoidCallback? onBookmark,
    required VoidCallback onListen,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    String arabicText;
    try {
      arabicText =
          ayah?.arabicText ?? local_quran.getVerse(surahNumber, verseNumber);
    } catch (_) {
      arabicText = '';
    }

    String surahName;
    try {
      surahName = isArabic
          ? ayah?.surahNameArabic ?? local_quran.getSurahNameArabic(surahNumber)
          : ayah?.surahNameEnglish ??
                local_quran.getSurahNameEnglish(surahNumber);
    } catch (_) {
      surahName = '';
    }

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Text(
                      '$surahName - ${'reading_ayah'.tr()} ${localizeNumber(verseNumber, context)}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                        fontFamily: isArabic ? FurqanType.arabicFamily : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    if (onBookmark != null) ...[
                      _buildActionButton(
                        icon: bookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        label: bookmarked
                            ? 'mushaf_bookmarked'.tr()
                            : 'mushaf_bookmark'.tr(),
                        isDark: isDark,
                        onTap: () {
                          Navigator.pop(sheetContext);
                          onBookmark();
                        },
                      ),
                      const SizedBox(height: FurqanSpace.md),
                    ],
                    // Listen
                    _buildActionButton(
                      icon: Icons.headphones_outlined,
                      label: 'mushaf_listen'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        onListen();
                      },
                    ),
                    const SizedBox(height: FurqanSpace.md),

                    // Translation
                    _buildActionButton(
                      icon: Icons.translate_rounded,
                      label: 'mushaf_translation'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showTranslationSheet(
                          surahNumber,
                          verseNumber,
                          arabicText,
                          surahName,
                        );
                      },
                    ),
                    const SizedBox(height: FurqanSpace.md),

                    // Tafsir
                    _buildActionButton(
                      icon: Icons.auto_stories_rounded,
                      label: 'reading_tafsir'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showTafsirSheet(surahNumber, verseNumber, surahName);
                      },
                    ),
                    const SizedBox(height: FurqanSpace.md),

                    // Share Ayah
                    _buildActionButton(
                      icon: Icons.share_rounded,
                      label: 'mushaf_share'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showShareSheet(
                          surahNumber,
                          verseNumber,
                          arabicText,
                          surahName,
                        );
                      },
                    ),
                    const SizedBox(height: FurqanSpace.md),

                    // Copy
                    _buildActionButton(
                      icon: Icons.copy_rounded,
                      label: 'mushaf_copy'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: arabicText));
                        Navigator.pop(sheetContext);
                        SnackBarHelper.showSnackBarOnce(
                          context,
                          'mushaf_copied_clipboard'.tr(),
                          content: Text(
                            'mushaf_copied_clipboard'.tr(),
                            style: const TextStyle(color: Colors.white),
                          ),
                          behavior: SnackBarBehavior.floating,
                        );
                      },
                    ),
                    const SizedBox(height: FurqanSpace.md),

                    // Find Similarities
                    _buildActionButton(
                      icon: Icons.manage_search_rounded,
                      label: 'mushaf_find_similarities'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showSimilaritiesSheet(surahNumber, verseNumber);
                      },
                    ),
                    const SizedBox(height: FurqanSpace.md),

                    // Transliteration
                    _buildActionButton(
                      icon: Icons.abc_rounded,
                      label: 'reading_transliteration'.tr(),
                      isDark: isDark,
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showTransliterationSheet(
                          surahNumber,
                          verseNumber,
                          arabicText,
                          surahName,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(FurqanRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(FurqanRadius.md),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: FurqanColors.emerald, size: 22),
            const SizedBox(width: FurqanSpace.md),
            Text(
              label,
              style: TextStyle(
                fontSize: FurqanType.body,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black,
                fontFamily: FurqanType.arabicFamily,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─────────────────────── Tafsir ────────────────────────────────────────

  void showTafsirSheet(int surahNumber, int verseNumber, String surahName) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    String arabicText;
    try {
      arabicText =
          ayah?.arabicText ?? local_quran.getVerse(surahNumber, verseNumber);
    } catch (_) {
      arabicText = '';
    }

    String surahNameArabic;
    String surahNameEnglish;
    try {
      surahNameArabic = local_quran.getSurahNameArabic(surahNumber);
      surahNameEnglish = local_quran.getSurahNameEnglish(surahNumber);
    } catch (_) {
      surahNameArabic = surahName;
      surahNameEnglish = surahName;
    }

    showDialog(
      context: context,
      builder: (context) => UnifiedTafsirDialog(
        surahNumber: surahNumber,
        ayahNumber: verseNumber,
        ayahText: arabicText,
        surahNameArabic: surahNameArabic,
        surahNameEnglish: surahNameEnglish,
        isDark: isDark,
      ),
    );
  }

  // ─────────────────────── Share Ayah ────────────────────────────────────

  void showShareSheet(
    int surahNumber,
    int verseNumber,
    String arabicText,
    String surahName,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);
    final repaintBoundaryKey = GlobalKey();

    final ayah = await _getMushafTextAyah(surahNumber, verseNumber);
    final translationText = ayah?.translationText ?? '';
    String surahNameArabic;
    try {
      surahNameArabic =
          ayah?.surahNameArabic ?? local_quran.getSurahNameArabic(surahNumber);
    } catch (_) {
      surahNameArabic = surahName;
    }

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        bool includeTafsir = true;

        return StatefulBuilder(
          builder: (context, setState) {
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(sheetContext).size.height * 0.9,
                ),
                child: Container(
                  padding: EdgeInsets.all(responsive.sp(24)),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(responsive.radius(24)),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: responsive.sp(40),
                          height: responsive.sp(4),
                          margin: EdgeInsets.only(bottom: responsive.sp(16)),
                          decoration: BoxDecoration(
                            color: Colors.grey[400],
                            borderRadius: BorderRadius.circular(
                              responsive.radius(2),
                            ),
                          ),
                        ),
                        Text(
                          'reading_share_verse'.tr(),
                          style: TextStyle(
                            fontSize: responsive.fontSize(18),
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        SizedBox(height: responsive.sp(16)),
                        SwitchListTile(
                          value: includeTafsir,
                          onChanged: (val) =>
                              setState(() => includeTafsir = val),
                          title: Text(
                            'mushaf_translation'.tr(),
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 14,
                            ),
                          ),
                          activeThumbColor: FurqanColors.emerald,
                          contentPadding: EdgeInsets.zero,
                        ),
                        SizedBox(height: responsive.sp(8)),
                        Center(
                          child: Transform.scale(
                            scale: 0.9,
                            child: ShareableVerseCard(
                              verse: Verse(
                                verseNumber: verseNumber,
                                text: arabicText,
                                translation: includeTafsir
                                    ? translationText
                                    : '',
                                isLiked: false,
                              ),
                              surah: Surah(
                                index: surahNumber.toString().padLeft(3, '0'),
                                name: surahName,
                                verses: [],
                                count: 0,
                              ),
                              displayVerseNumber: verseNumber,
                              repaintBoundaryKey: repaintBoundaryKey,
                              isBasmala: verseNumber == 0,
                              isArabic: isArabic,
                              isDarkMode: isDark,
                              surahNameArabic: surahNameArabic,
                            ),
                          ),
                        ),
                        const SizedBox(height: FurqanSpace.lg),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              try {
                                await VerseShareUtils.shareVerse(
                                  repaintBoundaryKey: repaintBoundaryKey,
                                  surah: Surah(
                                    index: surahNumber.toString(),
                                    name: surahName,
                                    verses: [],
                                    count: 0,
                                  ),
                                  verseNumber: verseNumber,
                                  isBasmala: verseNumber == 0,
                                );
                              } catch (error) {
                                if (sheetContext.mounted) {
                                  SnackBarHelper.showSnackBarOnce(
                                    sheetContext,
                                    'reading_share_failed'.tr(),
                                  );
                                }
                                return;
                              }
                              if (sheetContext.mounted) {
                                Navigator.pop(sheetContext);
                              }
                            },
                            icon: const Icon(Icons.share, size: 20),
                            label: Text(
                              'mushaf_share_as_card'.tr(),
                              style: const TextStyle(
                                fontFamily: FurqanType.arabicFamily,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: FurqanColors.emerald,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void showSimilaritiesSheet(int surahNumber, int verseNumber) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ayah = await _getMushafTextAyah(surahNumber, verseNumber);
    if (ayah == null || !context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: SimilarityMatchSheet(ayah: ayah, isDark: isDark),
      ),
    );
  }
}
