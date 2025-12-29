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
      : "Check prayer times";

  return [
    QuickAccessCard(
      label: "Duaas",
      subtitle: "Supplications for daily life",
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
      label: "Adhkar",
      subtitle: "Remember Allah always",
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
      label: "Prayer Times",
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
      label: "Continue",
      subtitle: "Pick up where left off",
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
