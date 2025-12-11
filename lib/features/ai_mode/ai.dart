import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:furqan/features/ai_mode/data/consts/app_colors.dart';
import 'package:furqan/features/ai_mode/data/consts/constants.dart';
import 'package:furqan/features/ai_mode/data/models/mode_config.dart';
import 'package:furqan/features/ai_mode/presentation/screens/ayah_range.dart';

final List<ModeConfig> kModes = [
  const ModeConfig(
    id: 'hafiz',
    label: 'Memorization',
    arabic: 'حافظ القرآن',
    baseColor: AIModeColors.hafizBase,
    accentColor: AIModeColors.hafizAccent,
    icon: Icons.menu_book,
  ),
  const ModeConfig(
    id: 'tajweed',
    label: 'Tajweed',
    arabic: 'تحسين التجويد',
    baseColor: AIModeColors.tajweedBase,
    accentColor: AIModeColors.tajweedAccent,
    icon: Icons.mic,
  ),
  const ModeConfig(
    id: 'recitation',
    label: 'Recitation',
    arabic: 'مراجعة / تسميع',
    baseColor: AIModeColors.recitationBase,
    accentColor: AIModeColors.recitationAccent,
    icon: Icons.record_voice_over,
  ),
];

// // --- 3. MAIN LAYOUT (With Floating Glass Nav) ---

// class AiMode extends StatefulWidget {
//   const AiMode({super.key});

//   @override
//   State<AiMode> createState() => _AiModeState();
// }

// class _AiModeState extends State<AiMode> {
//   int _currentIndex = 0;

//   final List<Widget> _standardScreens = [
//     const Center(
//       child: Text("Home Page", style: TextStyle(color: Colors.white54)),
//     ),
//     const Center(
//       child: Text("Reading Page", style: TextStyle(color: Colors.white54)),
//     ),
//     const Center(
//       child: Text("Search Page", style: TextStyle(color: Colors.white54)),
//     ),
//     const SizedBox.shrink(), // AI Placeholder
//     const Center(
//       child: Text("Stats Page", style: TextStyle(color: Colors.white54)),
//     ),
//     const Center(
//       child: Text("Settings Page", style: TextStyle(color: Colors.white54)),
//     ),
//   ];

//   void _onTabTapped(int index) {
//     if (index == 3) {
//       // Navigate to AI Entrance
//       Navigator.of(context).push(
//         PageRouteBuilder(
//           pageBuilder: (_, __, ___) => const AiEntranceScreen(),
//           transitionsBuilder: (_, a, __, c) =>
//               FadeTransition(opacity: a, child: c),
//           transitionDuration: const Duration(milliseconds: 800),
//         ),
//       );
//     } else {
//       setState(() => _currentIndex = index);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBody: true,
//       body: Stack(
//         children: [
//           // Background
//           Positioned.fill(child: Container(color: AIModeColors.bgDark)),

//           // Content
//           _standardScreens[_currentIndex],

//           // Floating Nav Bar
//           Positioned(
//             bottom: 30,
//             left: 20,
//             right: 20,
//             child: GlassNavBar(
//               currentIndex: _currentIndex,
//               onTap: _onTabTapped,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // --- 4. GLASS NAVIGATION BAR ---

// class GlassNavBar extends StatelessWidget {
//   final int currentIndex;
//   final Function(int) onTap;

//   const GlassNavBar({
//     super.key,
//     required this.currentIndex,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(30),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
//         child: Container(
//           height: 80,
//           decoration: BoxDecoration(
//             color: const Color(0xFF0F172A).withOpacity(0.6),
//             borderRadius: BorderRadius.circular(30),
//             border: Border.all(color: Colors.white.withOpacity(0.1)),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.3),
//                 blurRadius: 20,
//                 offset: const Offset(0, 10),
//               ),
//             ],
//           ),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               _NavItem(
//                 icon: Icons.home_rounded,
//                 index: 0,
//                 currentIndex: currentIndex,
//                 onTap: onTap,
//               ),
//               _NavItem(
//                 icon: Icons.menu_book_rounded,
//                 index: 1,
//                 currentIndex: currentIndex,
//                 onTap: onTap,
//               ),
//               _NavItem(
//                 icon: Icons.search_rounded,
//                 index: 2,
//                 currentIndex: currentIndex,
//                 onTap: onTap,
//               ),

//               // Center AI Button
//               GestureDetector(
//                 onTap: () => onTap(3),
//                 child: const AiCenterButton(),
//               ),

//               _NavItem(
//                 icon: Icons.bar_chart_rounded,
//                 index: 4,
//                 currentIndex: currentIndex,
//                 onTap: onTap,
//               ),
//               _NavItem(
//                 icon: Icons.settings_rounded,
//                 index: 5,
//                 currentIndex: currentIndex,
//                 onTap: onTap,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _NavItem extends StatelessWidget {
//   final IconData icon;
//   final int index;
//   final int currentIndex;
//   final Function(int) onTap;

//   const _NavItem({
//     required this.icon,
//     required this.index,
//     required this.currentIndex,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     bool isSelected = index == currentIndex;
//     return IconButton(
//       icon: Icon(icon, color: isSelected ? Colors.white : Colors.grey),
//       onPressed: () => onTap(index),
//     );
//   }
// }

// --- 5. ENTRANCE SCREEN ---



// --- 6. AI DASHBOARD (The Hub) ---



// --- 7. SURAH SELECTION PAGE ---


// --- 8. AYAH RANGE SELECTOR ---


// --- 9. READY PAGE ---


// --- 10. ACTIVE SESSION & ENTRANCE ---


// --- 11. CHAT & REPORT (Helpers) ---


