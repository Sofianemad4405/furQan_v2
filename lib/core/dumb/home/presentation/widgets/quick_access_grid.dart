import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/duaas_and_azkar.dart';
import 'package:furqan/core/dumb/home/presentation/widgets/quick_access_card.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/presentation/screens/prayer_times_screen.dart';

List<QuickAccessCard> quickAccessCards(bool isDark, BuildContext context) => [
  QuickAccessCard(
    label: "Duaas",
    subtitle: "Supplications for daily life",
    icon: Icons.volunteer_activism,
    color: Colors.purple,
    isDark: isDark,
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return DuaasNavigator(
              readDuaas: const {},
              onToggleRead: (String id) {
                // Handle read toggle in your app state if needed
              },
            );
          },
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
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return const AzkarNavigator();
          },
        ),
      );
    },
  ),
  QuickAccessCard(
    label: "Prayer Times",
    subtitle: "Next prayer in 2h 15m",
    icon: Icons.nightlight_round,
    color: Colors.indigo,
    isDark: isDark,
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return const PrayerTimesScreen();
          },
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
      // Navigator.push(
      //   context,
      //   MaterialPageRoute(
      //     builder: (context) {
      //      return const ContinueScreen();
      //     },
      //   ),
      // );
    },
  ),
];
