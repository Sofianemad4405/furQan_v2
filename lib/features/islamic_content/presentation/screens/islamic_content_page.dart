import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/islamic_content/presentation/cubit/islamic_content_cubit.dart';
import 'package:furqan/features/islamic_content/presentation/cubit/islamic_content_state.dart';
import 'package:furqan/features/islamic_content/presentation/widgets/spiritual_verse_card.dart';
import 'package:furqan/features/ramadan/domain/ramadan_section.dart';
import 'package:furqan/features/ramadan/presentation/screens/section_reader_screen.dart';

/// A reusable Islamic content page that displays categories with a spiritual
/// verse card at the bottom. Follows the exact same design as RamadanPage.
class IslamicContentPage extends StatelessWidget {
  final String titleAr;
  final String titleEn;
  final List<IconData> categoryIcons;

  /// Optional spiritual card configuration
  final String? verseText;
  final String? verseTranslation;
  final String? verseReferenceAr;
  final String? verseReferenceEn;

  const IslamicContentPage({
    super.key,
    required this.titleAr,
    required this.titleEn,
    this.categoryIcons = const [],
    this.verseText,
    this.verseTranslation,
    this.verseReferenceAr,
    this.verseReferenceEn,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final textColor = isDark ? Colors.white : FurqanColors.night;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Stack(
      children: [
        const AnimatedBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: const AppBackButton(),
            title: Text(
              isArabic ? titleAr : titleEn,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: FurqanType.arabicFamily,
                fontSize: FurqanType.stat,
                color: textColor,
              ),
            ),
            centerTitle: true,
          ),
          body: BlocBuilder<IslamicContentCubit, IslamicContentState>(
            builder: (context, state) {
              if (state is IslamicContentLoading) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: EmeraldColors.emerald500,
                  ),
                );
              }

              if (state is IslamicContentError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: Colors.red.withValues(alpha: 0.6),
                      ),
                      const SizedBox(height: FurqanSpace.md),
                      Text(
                        state.message,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                          fontFamily: FurqanType.arabicFamily,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (state is IslamicContentLoaded) {
                final hasVerse = verseText != null;

                if (isLandscape && hasVerse) {
                  return Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildCategoryList(
                          state.categories,
                          isDark,
                          isArabic,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(FurqanSpace.lg),
                          child: SpiritualVerseCard(
                            isDark: isDark,
                            isArabic: isArabic,
                            verseText: verseText!,
                            verseTranslation: verseTranslation,
                            verseReferenceAr: verseReferenceAr ?? '',
                            verseReferenceEn: verseReferenceEn ?? '',
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return ListView(
                  //physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  children: [
                    ...List.generate(
                      state.categories.length,
                      (index) => _ContentCategoryCard(
                        category: state.categories[index],
                        index: index,
                        isDark: isDark,
                        isArabic: isArabic,
                        icon: categoryIcons.isNotEmpty
                            ? categoryIcons[index % categoryIcons.length]
                            : _defaultIcons[index % _defaultIcons.length],
                      ),
                    ),
                    if (hasVerse) ...[
                      const SizedBox(height: FurqanSpace.xl),
                      SpiritualVerseCard(
                        isDark: isDark,
                        isArabic: isArabic,
                        verseText: verseText!,
                        verseTranslation: verseTranslation,
                        verseReferenceAr: verseReferenceAr ?? '',
                        verseReferenceEn: verseReferenceEn ?? '',
                      ),
                    ],
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryList(
    List<RamadanCategory> categories,
    bool isDark,
    bool isArabic,
  ) {
    return ListView.builder(
      //physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(FurqanSpace.lg),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        return _ContentCategoryCard(
          category: categories[index],
          index: index,
          isDark: isDark,
          isArabic: isArabic,
          icon: categoryIcons.isNotEmpty
              ? categoryIcons[index % categoryIcons.length]
              : _defaultIcons[index % _defaultIcons.length],
        );
      },
    );
  }

  static const List<IconData> _defaultIcons = [
    FlutterIslamicIcons.quran,
    FlutterIslamicIcons.prayer,
    FlutterIslamicIcons.tasbih,
    FlutterIslamicIcons.crescentMoon,
    FlutterIslamicIcons.quran2,
    FlutterIslamicIcons.mosque,
    FlutterIslamicIcons.lantern,
    FlutterIslamicIcons.ramadan,
    FlutterIslamicIcons.crescentMoon,
  ];
}

/// Category card — same glassmorphism design as RamadanPage.
class _ContentCategoryCard extends StatelessWidget {
  final RamadanCategory category;
  final int index;
  final bool isDark;
  final bool isArabic;
  final IconData icon;

  const _ContentCategoryCard({
    required this.category,
    required this.index,
    required this.isDark,
    required this.isArabic,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark
        ? Colors.white.withValues(alpha: 0.06)
        : Colors.white.withValues(alpha: 0.8);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.white.withValues(alpha: 0.3);
    final iconBgColor = isDark
        ? EmeraldColors.emerald500.withValues(alpha: 0.15)
        : EmeraldColors.emerald500.withValues(alpha: 0.1);
    final iconColor = isDark
        ? EmeraldColors.emerald400
        : EmeraldColors.emerald600;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          onTap: () {
            Navigator.of(context, rootNavigator: true).push(
              MaterialPageRoute(
                builder: (_) => SectionReaderScreen(
                  categoryTitle: category.getDisplayName(isArabic),
                  sections: category.sections,
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(FurqanSpace.lg),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(FurqanRadius.lg),
              border: Border.all(color: borderColor, width: 0.5),
              boxShadow: isDark
                  ? []
                  : [
                      BoxShadow(
                        color: EmeraldColors.emerald700.withValues(alpha: 0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(FurqanRadius.md),
                  ),
                  child: Icon(icon, size: 22, color: iconColor),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.getDisplayName(isArabic),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.white
                              : FurqanColors.night,
                          fontFamily: FurqanType.arabicFamily,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isArabic
                            ? '${category.sections.length} موضوع'
                            : '${category.sections.length} topics',
                        style: TextStyle(
                          fontSize: FurqanType.caption,
                          color: isDark ? Colors.white38 : Colors.grey.shade500,
                          fontFamily: FurqanType.arabicFamily,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: isDark ? Colors.white30 : Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
