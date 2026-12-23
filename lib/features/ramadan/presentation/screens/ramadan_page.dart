import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/core/widgets/spiritual_verse_card.dart';
import 'package:furqan/features/ramadan/domain/ramadan_section.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_cubit.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_state.dart';
import 'package:furqan/features/ramadan/presentation/screens/section_reader_screen.dart';

/// RamadanPage — content hub listing Ramadan categories.
/// Uses the app's AnimatedBackground, AppBackButton, and theme system.
class RamadanPage extends StatelessWidget {
  const RamadanPage({super.key});

  static void open(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider(
          create: (context) =>
              context.read<RamadanCubit Function()>()()..loadCategories(),
          child: const RamadanPage(),
        ),
      ),
    );
  }

  static const _categoryIcons = [
    FlutterIslamicIcons.quran,
    FlutterIslamicIcons.prayer,
    Icons.task_alt_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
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
              isArabic ? 'رمضان المبارك' : 'Blessed Ramadan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: FurqanType.arabicFamily,
                fontSize: responsive.fontSize(20),
                color: textColor,
              ),
            ),
            centerTitle: true,
          ),
          body: BlocBuilder<RamadanCubit, RamadanState>(
            builder: (context, state) {
              if (state is RamadanLoading) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: EmeraldColors.emerald500,
                  ),
                );
              }

              if (state is RamadanError) {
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

              if (state is RamadanLoaded) {
                // In landscape mode: two-column layout
                if (isLandscape) {
                  return Row(
                    children: [
                      // Left: Categories list
                      Expanded(
                        flex: 3,
                        child: ListView.builder(
                          // physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.all(FurqanSpace.lg),
                          itemCount: state.categories.length,
                          itemBuilder: (context, index) {
                            return _CategoryCard(
                              category: state.categories[index],
                              index: index,
                              isDark: isDark,
                              isArabic: isArabic,
                            );
                          },
                        ),
                      ),
                      // Right: Spiritual card
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(FurqanSpace.lg),
                          child: SpiritualVerseCard(
                            isDark: isDark,
                            isArabic: isArabic,
                            verseText:
                                'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ هُدًى لِّلنَّاسِ وَبَيِّنَاتٍ مِّنَ الْهُدَىٰ وَالْفُرْقَانِ',
                            verseTranslation:
                                'The month of Ramadan in which the Quran was revealed as guidance for the people',
                            verseReferenceAr: 'سورة البقرة: ١٨٥',
                            verseReferenceEn: 'Surah Al-Baqarah: 185',
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // In portrait mode: single column with card at bottom
                return ListView(
                  // physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                  children: [
                    ...List.generate(
                      state.categories.length,
                      (index) => _CategoryCard(
                        category: state.categories[index],
                        index: index,
                        isDark: isDark,
                        isArabic: isArabic,
                      ),
                    ),
                    const SizedBox(height: FurqanSpace.xl),
                    SpiritualVerseCard(
                      isDark: isDark,
                      isArabic: isArabic,
                      verseText:
                          'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ هُدًى لِّلنَّاسِ وَبَيِّنَاتٍ مِّنَ الْهُدَىٰ وَالْفُرْقَانِ',
                      verseTranslation:
                          'The month of Ramadan in which the Quran was revealed as guidance for the people',
                      verseReferenceAr: 'سورة البقرة: ١٨٥',
                      verseReferenceEn: 'Surah Al-Baqarah: 185',
                    ),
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
}

/// Individual category card — glassmorphism style matching app theme.
class _CategoryCard extends StatelessWidget {
  final RamadanCategory category;
  final int index;
  final bool isDark;
  final bool isArabic;

  const _CategoryCard({
    required this.category,
    required this.index,
    required this.isDark,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = category.getDisplayName(isArabic);
    final icon =
        RamadanPage._categoryIcons[index % RamadanPage._categoryIcons.length];

    // Use app's glassmorphism card style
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
                  categoryTitle: displayName,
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
                // Icon container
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
                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : FurqanColors.night,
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
                // Arrow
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
