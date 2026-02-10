import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/ramadan/data/datasources/ramadan_local_data_source.dart';
import 'package:furqan/features/ramadan/data/models/ramadan_section.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_cubit.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_state.dart';
import 'package:furqan/features/ramadan/presentation/screens/section_reader_screen.dart';

/// RamadanPage — content hub listing Ramadan categories.
/// Uses the app's AnimatedBackground, AppBackButton, and theme system.
class RamadanPage extends StatelessWidget {
  const RamadanPage({super.key});

  static const List<IconData> _categoryIcons = [
    FlutterIslamicIcons.prayer,              // Duas
    FlutterIslamicIcons.solidQuran,           // Rulings
    FlutterIslamicIcons.tasbih,              // Health
    FlutterIslamicIcons.solidQuran2,          // Quran completion
    FlutterIslamicIcons.solidCrescentMoon,   // Tips
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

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
                fontFamily: 'IBM Plex Sans Arabic',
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
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black54,
                          fontFamily: 'IBM Plex Sans Arabic',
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
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.all(16),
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
                          padding: const EdgeInsets.all(16),
                          child: _SpiritualCard(
                            isDark: isDark,
                            isArabic: isArabic,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // In portrait mode: single column with card at bottom
                return ListView(
                  physics: const BouncingScrollPhysics(),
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
                    const SizedBox(height: 24),
                    _SpiritualCard(
                      isDark: isDark,
                      isArabic: isArabic,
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
    final displayName = RamadanLocalDataSource.getDisplayName(index, isArabic);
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
    final iconColor = isDark ? EmeraldColors.emerald400 : EmeraldColors.emerald600;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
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
                    borderRadius: BorderRadius.circular(12),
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
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                          fontFamily: 'IBM Plex Sans Arabic',
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        isArabic
                            ? '${category.sections.length} موضوع'
                            : '${category.sections.length} topics',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white38 : Colors.grey.shade500,
                          fontFamily: 'IBM Plex Sans Arabic',
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow
                Icon(
                  isArabic
                      ? Icons.arrow_back_ios_new_rounded
                      : Icons.arrow_forward_ios_rounded,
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

/// Spiritual card with Quranic verse about Ramadan.
class _SpiritualCard extends StatelessWidget {
  final bool isDark;
  final bool isArabic;

  const _SpiritualCard({
    required this.isDark,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    const goldColor = Color(0xFFD4AF37);
    
    final cardColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.85);
    final borderColor = isDark
        ? goldColor.withValues(alpha: 0.2)
        : goldColor.withValues(alpha: 0.3);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: goldColor.withValues(alpha: isDark ? 0.1 : 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          if (!isDark)
            BoxShadow(
              color: EmeraldColors.emerald700.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Decorative top ornament
            Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      FlutterIslamicIcons.solidCrescentMoon,
                      size: 18,
                      color: goldColor.withValues(alpha: 0.5),
                    ),
                    const SizedBox(width: 40),
                    Icon(
                      FlutterIslamicIcons.solidCrescentMoon,
                      size: 18,
                      color: goldColor.withValues(alpha: 0.5),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: goldColor.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                    gradient: RadialGradient(
                      colors: [
                        goldColor.withValues(alpha: 0.15),
                        goldColor.withValues(alpha: 0.05),
                      ],
                    ),
                  ),
                  child: Icon(
                    FlutterIslamicIcons.ramadan,
                    size: 22,
                    color: goldColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Complete Quranic verse as one continuous text
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  height: 1.9,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                  letterSpacing: 0.3,
                ),
                children: const [
                  TextSpan(
                    text: 'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ ',
                  ),
                  TextSpan(
                    text: 'هُدًى لِّلنَّاسِ وَبَيِّنَاتٍ مِّنَ الْهُدَىٰ وَالْفُرْقَانِ',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Translation
            if (!isArabic)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'The month of Ramadan in which the Quran was revealed as guidance for the people',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans Arabic',
                    fontSize: 13,
                    height: 1.5,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.65)
                        : Colors.black54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            if (!isArabic) const SizedBox(height: 16),
            
            // Decorative divider with ornaments
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  FlutterIslamicIcons.lantern,
                  size: 12,
                  color: goldColor.withValues(alpha: 0.4),
                ),
                const SizedBox(width: 8),
                Container(
                  height: 1.5,
                  width: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        goldColor.withValues(alpha: 0.0),
                        goldColor,
                        goldColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  FlutterIslamicIcons.lantern,
                  size: 12,
                  color: goldColor.withValues(alpha: 0.4),
                ),
              ],
            ),
            const SizedBox(height: 14),
            
            // Surah reference badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isDark
                    ? goldColor.withValues(alpha: 0.12)
                    : goldColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: goldColor.withValues(alpha: 0.2),
                  width: 0.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    FlutterIslamicIcons.solidQuran,
                    size: 11,
                    color: goldColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isArabic ? 'سورة البقرة: ١٨٥' : 'Surah Al-Baqarah: 185',
                    style: TextStyle(
                      fontFamily: 'IBM Plex Sans Arabic',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: goldColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
