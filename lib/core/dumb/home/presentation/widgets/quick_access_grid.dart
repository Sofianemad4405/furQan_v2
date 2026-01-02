import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/screens/azkar_navigator.dart';
import 'package:furqan/core/dumb/home/presentation/widgets/quick_access_card.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:furqan/features/tafsir/presentation/cubit/tafsir_cubit.dart';
import 'package:furqan/features/tafsir/presentation/screens/tafsir_main_page.dart';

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
    QuickAccessCard(
      label: 'home_quick_adhkar'.tr(),
      subtitle: 'home_quick_adhkar_subtitle'.tr(),
      icon: Icons.wb_sunny_rounded,
      color: Colors.amber,
      isDark: isDark,
      onTap: () {
        // Use rootNavigator to push to the root navigator (outside the indexed stack)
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
    QuickAccessCard(
      label: 'home_quick_prayer_times'.tr(),
      subtitle: prayerSubtitle,
      icon: Icons.nightlight_round,
      color: Colors.indigo,
      isDark: isDark,
      onTap: () {
        // Use rootNavigator to push to the root navigator (outside the indexed stack)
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
    QuickAccessCard(
      label: 'home_quick_continue'.tr(),
      subtitle: 'home_quick_continue_subtitle'.tr(),
      icon: Icons.menu_book_rounded,
      color: const Color(0xFF10B981),
      isDark: isDark,
      onTap: () {
        // Navigator.of(context, rootNavigator: true).push(
        //   MaterialPageRoute(
        //     builder: (context) => const Scaffold(
        //       backgroundColor: Colors.transparent,
        //       extendBody: true,
        //       body: Stack(
        //         children: [
        //           Positioned.fill(child: AnimatedBackground()),
        //           ContinueScreen(),
        //         ],
        //       ),
        //     ),
        //   ),
        // );
      },
    ),
  ];
}
