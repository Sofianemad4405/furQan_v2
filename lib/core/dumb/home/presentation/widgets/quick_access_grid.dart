import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/duaas_and_azkar.dart';
import 'package:furqan/core/dumb/home/presentation/widgets/quick_access_card.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/presentation/screens/prayer_times_screen.dart';

List<QuickAccessCard> quickAccessCards(bool isDark, BuildContext context) {
  // Get next prayer from SharedPreferences
  final prefs = sl<Prefs>();
  final nextPrayer = prefs.nextPrayer;
  final prayerSubtitle = nextPrayer.isNotEmpty
      ? nextPrayer
      : 'home_quick_prayer_times_subtitle'.tr();

  return [
    QuickAccessCard(
      label: 'home_quick_duaas'.tr(),
      subtitle: 'home_quick_duaas_subtitle'.tr(),
      icon: Icons.volunteer_activism,
      color: Colors.purple,
      isDark: isDark,
      onTap: () {
        // Use rootNavigator to push to the root navigator (outside the indexed stack)
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (context) => Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              body: Stack(
                children: [
                  const Positioned.fill(child: AnimatedBackground()),
                  DuaasNavigator(
                    readDuaas: const {},
                    onToggleRead: (String id) {
                      // Handle read toggle in your app state if needed
                    },
                  ),
                ],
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
            builder: (context) => const Scaffold(
              backgroundColor: Colors.transparent,
              extendBody: true,
              body: Stack(
                children: [
                  Positioned.fill(child: AnimatedBackground()),
                  AzkarNavigator(),
                ],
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
