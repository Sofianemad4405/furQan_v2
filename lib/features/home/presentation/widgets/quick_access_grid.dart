import 'package:furqan/features/home/presentation/home_prayer_clock.dart';
import 'package:furqan/features/prayer_times/presentation/prayer_countdown.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar_duaas/presentation/screens/azkar_navigator.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/screens/ahadith_navigator.dart';
import 'package:furqan/features/home/presentation/screens/daily_worship_screen.dart';
import 'package:furqan/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:furqan/features/tafsir_books/presentation/screens/tafsir_books_screen.dart';
import 'package:furqan/features/tafsir/presentation/cubit/tafsir_cubit.dart';
import 'package:furqan/features/tafsir/presentation/screens/tafsir_main_page.dart';

class QuickAccessGrid extends StatelessWidget {
  final bool isDark;
  final HomePrayerClock clock;

  const QuickAccessGrid({super.key, required this.isDark, required this.clock});

  @override
  Widget build(BuildContext context) {
    final items = [
      _GridItem(
        label: 'home_quick_tafsir'.tr(),
        subtitle: Text('home_quick_tafsir_subtitle'.tr()),
        icon: FlutterIslamicIcons.quran,
        color: Colors.teal,
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (_) => sl<TafsirCubit>(),
                child: const Scaffold(
                  backgroundColor: Colors.transparent,
                  extendBody: true,
                  body: Stack(
                    children: [
                      Positioned.fill(child: AnimatedBackground()),
                      TafsirMainPage(),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      _GridItem(
        label: 'tafsir_lib_title'.tr(),
        subtitle: Text('tafsir_lib_subtitle'.tr()),
        icon: FlutterIslamicIcons.quran2,
        color: Colors.brown,
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => const Scaffold(
                backgroundColor: Colors.transparent,
                extendBody: true,
                body: Stack(
                  children: [
                    Positioned.fill(child: AnimatedBackground()),
                    TafsirBooksScreen(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      _GridItem(
        label: 'home_quick_adhkar_and_duaas'.tr(),
        subtitle: Text('home_quick_adhkar_and_duaas_subtitle'.tr()),
        icon: FlutterIslamicIcons.tasbih,
        color: Colors.amber,
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (_) => sl<AzkarCubit>(),
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  extendBody: true,
                  body: Stack(
                    children: [
                      const Positioned.fill(child: AnimatedBackground()),
                      AzkarNavigator(onBack: () => Navigator.of(context).pop()),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      _GridItem(
        label: 'home_quick_prayer_times'.tr(),
        subtitle: ListenableBuilder(
          listenable: Listenable.merge([clock, clock.remaining]),
          builder: (context, _) {
            final status = clock.value;
            if (status == null) {
              return Text('home_quick_prayer_times_subtitle'.tr());
            }
            final remaining = formatPrayerCountdown(
              clock.remaining.value,
              isArabic: context.locale.languageCode == 'ar',
            );
            return Text(
              "${status.prayerNameKey.tr()} ${'prayer_in'.tr()} $remaining",
            );
          },
        ),
        icon: FlutterIslamicIcons.prayer,
        color: Colors.indigo,
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => const Scaffold(
                backgroundColor: Colors.transparent,
                extendBody: true,
                body: Stack(
                  children: [
                    Positioned.fill(child: AnimatedBackground()),
                    PrayerTimesScreen(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      _GridItem(
        label: 'home_quick_ahadith'.tr(),
        subtitle: Text('home_quick_ahadith_subtitle'.tr()),
        icon: FlutterIslamicIcons.quran,
        color: const Color(0xFF6366F1),
        onTap: () {
          Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute(
              builder: (context) => BlocProvider(
                create: (_) => AhadithCubit()..init(),
                child: Scaffold(
                  backgroundColor: Colors.transparent,
                  extendBody: true,
                  body: Stack(
                    children: [
                      const Positioned.fill(child: AnimatedBackground()),
                      AhadithNavigator(
                        onBack: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      _GridItem(
        label: context.locale.languageCode == 'ar'
            ? 'عباداتي اليومية'
            : 'Daily Worship',
        subtitle: Text(
          context.locale.languageCode == 'ar'
              ? 'مهام لكل صلاة وعبادات مثبّتة'
              : 'Per-prayer & pinned worship',
        ),
        icon: Icons.task_alt_rounded,
        color: const Color(0xFF10B981),
        onTap: () {
          Navigator.of(
            context,
            rootNavigator: true,
          ).push(MaterialPageRoute(builder: (_) => const DailyWorshipScreen()));
        },
      ),

      // ── Seerah ──
      // _GridItem(
      //   label: 'home_quick_seerah'.tr(),
      //   subtitle: 'home_quick_seerah_subtitle'.tr(),
      //   icon: FlutterIslamicIcons.mosque,
      //   color: const Color(0xFF8B5CF6),
      //   onTap: () {
      //     Navigator.of(context, rootNavigator: true).push(
      //       MaterialPageRoute(
      //         builder: (context) => BlocProvider(
      //           create: (_) =>
      //               IslamicContentCubit(const SeerahDataSource())
      //                 ..loadCategories(),
      //           child: const IslamicContentPage(
      //             titleAr: 'السيرة النبوية',
      //             titleEn: 'Prophetic Biography',
      //             categoryIcons: [
      //               FlutterIslamicIcons.mosque,
      //               FlutterIslamicIcons.quran,
      //               FlutterIslamicIcons.prayer,
      //               FlutterIslamicIcons.crescentMoon,
      //             ],
      //             verseText: 'وَإِنَّكَ لَعَلَىٰ خُلُقٍ عَظِيمٍ',
      //             verseTranslation:
      //                 'And indeed, you are of a great moral character',
      //             verseReferenceAr: 'سورة القلم: ٤',
      //             verseReferenceEn: 'Surah Al-Qalam: 4',
      //           ),
      //         ),
      //       ),
      //     );
      //   },
      // ),
      // // ── Islamic Stories ──
      // _GridItem(
      //   label: 'home_quick_stories'.tr(),
      //   subtitle: 'home_quick_stories_subtitle'.tr(),
      //   icon: FlutterIslamicIcons.quran2,
      //   color: const Color(0xFFE67E22),
      //   onTap: () {
      //     Navigator.of(context, rootNavigator: true).push(
      //       MaterialPageRoute(
      //         builder: (context) => BlocProvider(
      //           create: (_) =>
      //               IslamicContentCubit(const IslamicStoriesDataSource())
      //                 ..loadCategories(),
      //           child: const IslamicContentPage(
      //             titleAr: 'قصص إسلامية',
      //             titleEn: 'Islamic Stories',
      //             categoryIcons: [
      //               FlutterIslamicIcons.quran,
      //               FlutterIslamicIcons.quran2,
      //               FlutterIslamicIcons.mosque,
      //               FlutterIslamicIcons.prayer,
      //               FlutterIslamicIcons.tasbih,
      //               FlutterIslamicIcons.crescentMoon,
      //             ],
      //             verseText: 'نَحْنُ نَقُصُّ عَلَيْكَ أَحْسَنَ الْقَصَصِ',
      //             verseTranslation: 'We relate to you the best of stories',
      //             verseReferenceAr: 'سورة يوسف: ٣',
      //             verseReferenceEn: 'Surah Yusuf: 3',
      //           ),
      //         ),
      //       ),
      //     );
      //   },
      // ),
      // // // ── Zakat Calculator ──
      // // _GridItem(
      // //   label: 'zakat_title'.tr(),
      // //   subtitle: 'zakat_subtitle'.tr(),
      // //   icon: Icons.calculate_outlined,
      // //   color: const Color(0xFF10B981),
      // //   onTap: () {
      // //     Navigator.of(
      // //       context,
      // //       rootNavigator: true,
      // //     ).push(MaterialPageRoute(builder: (context) => const ZakatScreen()));
      // //   },
      // // ),
      // // // ── General Islamic Content (last item) ──
      // _GridItem(
      //   label: 'home_quick_general'.tr(),
      //   subtitle: 'home_quick_general_subtitle'.tr(),
      //   icon: FlutterIslamicIcons.lantern,
      //   color: const Color(0xFF10B981),
      //   onTap: () {
      //     Navigator.of(context, rootNavigator: true).push(
      //       MaterialPageRoute(
      //         builder: (context) => BlocProvider(
      //           create: (_) =>
      //               IslamicContentCubit(const GeneralIslamicDataSource())
      //                 ..loadCategories(),
      //           child: const IslamicContentPage(
      //             titleAr: 'محتوى إسلامي',
      //             titleEn: 'Islamic Content',
      //             verseText:
      //                 'إِنَّ هَٰذَا الْقُرْآنَ يَهْدِي لِلَّتِي هِيَ أَقْوَمُ',
      //             verseTranslation:
      //                 'Indeed, this Quran guides to that which is most suitable',
      //             verseReferenceAr: 'سورة الإسراء: ٩',
      //             verseReferenceEn: 'Surah Al-Isra: 9',
      //           ),
      //         ),
      //       ),
      //     );
      //   },
      // ),
    ];

    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 14.0;
        final width = (constraints.maxWidth - gap) / 2;
        return Column(
          children: [
            for (var row = 0; row < items.length; row += 2) ...[
              if (row > 0) const SizedBox(height: gap),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row; i < row + 2; i++) ...[
                      if (i != row) const SizedBox(width: gap),
                      Expanded(
                        child: i >= items.length
                            ? const SizedBox.shrink()
                            : _QuickAccessCard(
                                isDark: isDark,
                                item: items[i],
                                isLandscape: isLandscape,
                                width: width,
                              ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _GridItem {
  final String label;
  final Widget subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _GridItem({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class _QuickAccessCard extends StatelessWidget {
  final bool isDark;
  final _GridItem item;
  final bool isLandscape;
  final double width;

  const _QuickAccessCard({
    required this.isDark,
    required this.item,
    required this.width,
    required this.isLandscape,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        constraints: BoxConstraints(
          minHeight: width / (isLandscape ? 1.2 : 1.1),
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                : [Colors.white, Colors.grey.shade50],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? item.color.withValues(alpha: 0.2)
                : item.color.withValues(alpha: 0.15),
            width: 1.5,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PositionedDirectional(
              start: -15,
              bottom: -15,
              child: Icon(
                item.icon,
                size: width * 0.55,
                color: item.color.withValues(alpha: 0.12),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isLandscape ? 10 : 14),
              child: isLandscape
                  ? _buildLandscapeContent()
                  : _buildPortraitContent(),
            ),
          ],
        ),
      ),
    );
  }

  /// Landscape: Horizontal layout - icon on left, text on right
  Widget _buildLandscapeContent() {
    final iconSize = (width * 0.20).clamp(16.0, 22.0);

    return Row(
      children: [
        // Icon container - compact
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                item.color.withValues(alpha: 0.2),
                item.color.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: item.color.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(item.icon, size: iconSize, color: item.color),
        ),
        const SizedBox(width: 8),
        // Text content - FittedBox to auto-scale title
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title with FittedBox to fit in one line
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                ),
              ),
              const SizedBox(height: 2),
              _subtitle(9),
            ],
          ),
        ),
      ],
    );
  }

  Widget _subtitle(double fontSize) {
    final style = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
    );
    return DefaultTextStyle.merge(style: style, child: item.subtitle);
  }

  /// Portrait: Vertical layout - icon on top, text below
  Widget _buildPortraitContent() {
    final iconSize = (width * 0.16).clamp(20.0, 28.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Icon container
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                item.color.withValues(alpha: 0.2),
                item.color.withValues(alpha: 0.1),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: item.color.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Icon(item.icon, size: iconSize, color: item.color),
        ),
        const SizedBox(height: 8),
        const Spacer(),
        // Title
        Text(
          item.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black87,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 3),
        // Subtitle
        _subtitle(10),
      ],
    );
  }
}
