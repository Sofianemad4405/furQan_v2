import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar&duaas/presentation/screens/azkar_navigator.dart';
import 'package:furqan/features/home/presentation/widgets/quick_access_card.dart';
import 'package:furqan/features/home/presentation/widgets/quick_access_list_tile.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/presentation/screens/ahadith_navigator.dart';
import 'package:furqan/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:furqan/features/tafsir/presentation/cubit/tafsir_cubit.dart';
import 'package:furqan/features/tafsir/presentation/screens/tafsir_main_page.dart';

/// Creates a smooth page transition animation
Route _createSmoothRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.easeInOutCubic;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      var offsetAnimation = animation.drive(tween);

      return SlideTransition(
        position: offsetAnimation,
        child: FadeTransition(
          opacity: animation,
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 400),
  );
}

/// Creates quick access cards for the home screen grid
/// [nextPrayer] - The next prayer time subtitle (optional, reads from prefs if not provided)
List<QuickAccessCard> quickAccessCards(
  bool isDark,
  BuildContext context, {
  String? nextPrayer,
}) {
  final prayerSubtitle = (nextPrayer != null && nextPrayer.isNotEmpty)
      ? nextPrayer
      : 'home_quick_prayer_times_subtitle'.tr();

  return [
    QuickAccessCard(
      label: 'home_quick_tafsir'.tr(),
      subtitle: 'home_quick_tafsir_subtitle'.tr(),
      icon: Icons.menu_book_rounded,
      color: Colors.teal,
      isDark: isDark,
      onTap: () {
        // Use rootNavigator to push to the root navigator (outside the indexed stack)
        Navigator.of(context, rootNavigator: true).push(
          _createSmoothRoute(
            BlocProvider(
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
    QuickAccessCard(
      label: 'home_quick_adhkar_and_duaas'.tr(),
      subtitle: 'home_quick_adhkar_and_duaas_subtitle'.tr(),
      icon: Icons.wb_sunny_rounded,
      color: Colors.amber,
      isDark: isDark,
      onTap: () {
        // Use rootNavigator to push to the root navigator (outside the indexed stack)
        Navigator.of(context, rootNavigator: true).push(
          _createSmoothRoute(
            BlocProvider(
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
    QuickAccessCard(
      label: 'home_quick_prayer_times'.tr(),
      subtitle: prayerSubtitle,
      icon: Icons.nightlight_round,
      color: Colors.indigo,
      isDark: isDark,
      onTap: () {
        // Use rootNavigator to push to the root navigator (outside the indexed stack)
        Navigator.of(context, rootNavigator: true).push(
          _createSmoothRoute(
            const Scaffold(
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
    QuickAccessCard(
      label: 'home_quick_ahadith'.tr(),
      subtitle: 'home_quick_ahadith_subtitle'.tr(),
      icon: Icons.auto_stories_rounded,
      color: const Color(0xFF6366F1),
      isDark: isDark,
      onTap: () {
        Navigator.of(context, rootNavigator: true).push(
          _createSmoothRoute(
            BlocProvider(
              create: (_) => AhadithCubit()..init(),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                extendBody: true,
                body: Stack(
                  children: [
                    const Positioned.fill(child: AnimatedBackground()),
                    AhadithNavigator(onBack: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  ];
}

/// Creates quick access list tiles for the home screen (list view layout)
/// [nextPrayer] - The next prayer time subtitle (optional, reads from prefs if not provided)
List<QuickAccessListTile> quickAccessListTiles(
  bool isDark,
  BuildContext context, {
  String? nextPrayer,
}) {
  final prayerSubtitle = (nextPrayer != null && nextPrayer.isNotEmpty)
      ? nextPrayer
      : 'home_quick_prayer_times_subtitle'.tr();

  return [
    QuickAccessListTile(
      label: 'home_quick_tafsir'.tr(),
      subtitle: 'home_quick_tafsir_subtitle'.tr(),
      icon: Icons.menu_book_rounded,
      color: Colors.teal,
      isDark: isDark,
      onTap: () {
        Navigator.of(context, rootNavigator: true).push(
          _createSmoothRoute(
            BlocProvider(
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
    QuickAccessListTile(
      label: 'home_quick_adhkar_and_duaas'.tr(),
      subtitle: 'home_quick_adhkar_and_duaas_subtitle'.tr(),
      icon: Icons.wb_sunny_rounded,
      color: Colors.amber,
      isDark: isDark,
      onTap: () {
        Navigator.of(context, rootNavigator: true).push(
          _createSmoothRoute(
            BlocProvider(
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
    QuickAccessListTile(
      label: 'home_quick_prayer_times'.tr(),
      subtitle: prayerSubtitle,
      icon: Icons.nightlight_round,
      color: Colors.indigo,
      isDark: isDark,
      onTap: () {
        Navigator.of(context, rootNavigator: true).push(
          _createSmoothRoute(
            const Scaffold(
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
    QuickAccessListTile(
      label: 'home_quick_ahadith'.tr(),
      subtitle: 'home_quick_ahadith_subtitle'.tr(),
      icon: Icons.auto_stories_rounded,
      color: const Color(0xFF6366F1),
      isDark: isDark,
      onTap: () {
        Navigator.of(context, rootNavigator: true).push(
          _createSmoothRoute(
            BlocProvider(
              create: (_) => AhadithCubit()..init(),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                extendBody: true,
                body: Stack(
                  children: [
                    const Positioned.fill(child: AnimatedBackground()),
                    AhadithNavigator(onBack: () => Navigator.of(context).pop()),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  ];
}
