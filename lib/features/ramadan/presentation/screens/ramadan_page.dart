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
                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    responsive.sp(16),
                    responsive.sp(16),
                    responsive.sp(16),
                    responsive.sp(100),
                  ),
                  itemCount: state.categories.length,
                  itemBuilder: (context, index) {
                    return _CategoryCard(
                      category: state.categories[index],
                      index: index,
                      isDark: isDark,
                      isArabic: isArabic,
                    );
                  },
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
