// import 'dart:async';
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// // import 'package:google_fonts/google_fonts.dart'; // Uncomment if you add the package

// // void main() {
// //   SystemChrome.setSystemUIOverlayStyle(
// //     const SystemUiOverlayStyle(
// //       statusBarColor: Colors.transparent,
// //       statusBarIconBrightness: Brightness.light,
// //     ),
// //   );
// //   runApp(const NoorApp());
// // }

// // --- THEME & CONSTANTS ---

// class AppTheme {
//   static const bgDark = Color(0xFF0F172A); // Slate 900
//   static const cardDark = Color(0xFF1E293B);
//   static const emerald = Color(0xFF10B981);
//   static const amber = Color(0xFFF59E0B);
//   static const indigo = Color(0xFF6366F1);
//   static const textSec = Color(0xFF94A3B8); // Slate 400

//   static TextStyle get arabicFont => const TextStyle(
//     fontFamily: 'Amiri',
//     fontSize: 24,
//     height: 1.8,
//   ); // Fallback if no GoogleFonts
// }

// // --- DATA MODELS ---

// class Category {
//   final String id;
//   final String title;
//   final String arabic;
//   final IconData icon;
//   final List<Color> gradient;
//   final int count;

//   Category({
//     required this.id,
//     required this.title,
//     required this.arabic,
//     required this.icon,
//     required this.gradient,
//     required this.count,
//   });
// }

// class ZikrItem {
//   final int id;
//   final String text;
//   final String textEn;
//   final String meaning;
//   final int target;
//   final String notes;
//   final int hassanat;

//   ZikrItem({
//     required this.id,
//     required this.text,
//     required this.textEn,
//     required this.meaning,
//     required this.target,
//     required this.notes,
//     required this.hassanat,
//   });
// }

// class DuaItem {
//   final String id;
//   final String title;
//   final String arabic;
//   final String transliteration;
//   final String translation;
//   final String categoryId;
//   final int reward;

//   DuaItem({
//     required this.id,
//     required this.title,
//     required this.arabic,
//     required this.transliteration,
//     required this.translation,
//     required this.categoryId,
//     required this.reward,
//   });
// }

// // --- MOCK DATA ---

// final List<Category> kAzkarCategories = [
//   Category(
//     id: 'morning',
//     title: 'Morning',
//     arabic: 'أذكار الصباح',
//     icon: Icons.wb_sunny_rounded,
//     gradient: [Colors.orange.shade400, Colors.amber.shade700],
//     count: 24,
//   ),
//   Category(
//     id: 'evening',
//     title: 'Evening',
//     arabic: 'أذكار المساء',
//     icon: Icons.nights_stay_rounded,
//     gradient: [Colors.indigo.shade500, Colors.purple.shade700],
//     count: 22,
//   ),
//   Category(
//     id: 'prayer',
//     title: 'Post Prayer',
//     arabic: 'أذكار الصلاة',
//     icon: Icons.back_hand_rounded,
//     gradient: [Colors.teal.shade500, Colors.blue.shade700],
//     count: 8,
//   ),
// ];

// final List<ZikrItem> kAzkarList = [
//   ZikrItem(
//     id: 1,
//     text: "سُبْحَانَ اللهِ وَبِحَمْدِهِ",
//     textEn: "Subhan Allahi wa bihamdihi",
//     meaning: "Glory is to Allah and praise is to Him.",
//     target: 100,
//     notes: "Forgives sins like foam of the sea.",
//     hassanat: 10,
//   ),
//   ZikrItem(
//     id: 2,
//     text: "أَسْتَغْفِرُ اللهَ",
//     textEn: "Astaghfirullah",
//     meaning: "I seek forgiveness from Allah.",
//     target: 100,
//     notes: "Removes anxiety.",
//     hassanat: 10,
//   ),
// ];

// final List<Category> kDuaaCategories = [
//   Category(
//     id: 'morning',
//     title: 'Morning',
//     arabic: 'الصباح',
//     icon: Icons.wb_twilight_rounded,
//     gradient: [Colors.orange.shade400, Colors.deepOrange.shade600],
//     count: 5,
//   ),
//   Category(
//     id: 'travel',
//     title: 'Travel',
//     arabic: 'السفر',
//     icon: Icons.flight_takeoff_rounded,
//     gradient: [Colors.blue.shade400, Colors.cyan.shade600],
//     count: 3,
//   ),
//   Category(
//     id: 'protection',
//     title: 'Protection',
//     arabic: 'التحصين',
//     icon: Icons.security_rounded,
//     gradient: [Colors.red.shade400, Colors.pink.shade700],
//     count: 7,
//   ),
//   Category(
//     id: 'eating',
//     title: 'Eating',
//     arabic: 'الطعام',
//     icon: Icons.restaurant_rounded,
//     gradient: [Colors.green.shade400, Colors.lime.shade700],
//     count: 4,
//   ),
// ];

// final List<DuaItem> kDuaaList = [
//   DuaItem(
//     id: 'd1',
//     title: 'Waking Up',
//     arabic: 'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا',
//     transliteration: "Alhamdu lillahil-ladhi ahyana...",
//     translation: "Praise is to Allah Who gives us life...",
//     categoryId: 'morning',
//     reward: 10,
//   ),
//   DuaItem(
//     id: 'd2',
//     title: 'For Travel',
//     arabic: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا',
//     transliteration: "Subhanal-ladhi sakh-khara lana...",
//     translation: "Glory to Him who has subjected this to us...",
//     categoryId: 'travel',
//     reward: 20,
//   ),
// ];

// // --- MAIN APP SHELL ---

// class NoorApp extends StatefulWidget {
//   const NoorApp({super.key});

//   @override
//   State<NoorApp> createState() => _NoorAppState();
// }

// class _NoorAppState extends State<NoorApp> {
//   int _currentIndex = 1; // Start at Azkar for demo
//   final Set<String> _readDuaas = {}; // Global state for read tracking

//   void _toggleDuaRead(String id) {
//     setState(() {
//       if (_readDuaas.contains(id)) {
//         _readDuaas.remove(id);
//       } else {
//         _readDuaas.add(id);
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // We maintain state using IndexedStack or switching widgets
//     final pages = [
//       const Center(
//         child: Text("Chat Placeholder", style: TextStyle(color: Colors.white)),
//       ), // 0
//       const AzkarNavigator(), // 1
//       DuaasNavigator(readDuaas: _readDuaas, onToggleRead: _toggleDuaRead), // 2
//     ];

//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData.light(),
//       darkTheme: ThemeData.dark().copyWith(
//         scaffoldBackgroundColor: AppTheme.bgDark,
//         colorScheme: const ColorScheme.dark(primary: AppTheme.emerald),
//       ),
//       themeMode: ThemeMode.system,
//       home: Scaffold(
//         body: Stack(
//           children: [
//             // Global Background Pattern
//             Positioned.fill(
//               child: CustomPaint(painter: IslamicPatternPainter()),
//             ),

//             // Body
//             pages[_currentIndex],

//             // Bottom Nav
//             Positioned(
//               bottom: 20,
//               left: 20,
//               right: 20,
//               child: GlassNavBar(
//                 currentIndex: _currentIndex,
//                 onTap: (index) => setState(() => _currentIndex = index),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // --- 1. ATHKAR MODULE ---

// class AzkarNavigator extends StatefulWidget {
//   const AzkarNavigator({super.key});

//   @override
//   State<AzkarNavigator> createState() => _AzkarNavigatorState();
// }

// class _AzkarNavigatorState extends State<AzkarNavigator> {
//   Category? selectedCategory;
//   ZikrItem? selectedZikr;

//   @override
//   Widget build(BuildContext context) {
//     // 3. Counter Page
//     if (selectedZikr != null && selectedCategory != null) {
//       return ZikrCounterScreen(
//         zikr: selectedZikr!,
//         category: selectedCategory!,
//         onBack: () => setState(() => selectedZikr = null),
//       );
//     }
//     // 2. List Page
//     if (selectedCategory != null) {
//       return AzkarListScreen(
//         category: selectedCategory!,
//         onBack: () => setState(() => selectedCategory = null),
//         onSelect: (zikr) => setState(() => selectedZikr = zikr),
//       );
//     }
//     // 1. Categories Page
//     return AzkarCategoriesScreen(
//       onSelect: (cat) => setState(() => selectedCategory = cat),
//     );
//   }
// }

// class AzkarCategoriesScreen extends StatelessWidget {
//   final Function(Category) onSelect;
//   const AzkarCategoriesScreen({super.key, required this.onSelect});

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(24.0),
//             child: Row(
//               children: [
//                 // Back Button
//                 GlassIconButton(
//                   icon: Icons.arrow_back,
//                   onTap: () => Navigator.of(context).pop(),
//                 ),
//                 const SizedBox(width: 16),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFF10B981), Color(0xFF0D9488)],
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppTheme.emerald.withValues(alpha: 0.3),
//                         blurRadius: 10,
//                       ),
//                     ],
//                     border: Border.all(color: Colors.white10),
//                   ),
//                   child: const Icon(
//                     Icons.menu_book_rounded,
//                     color: Colors.white,
//                     size: 20,
//                   ),
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         "Athkar & Duas",
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Text(
//                         "Fortress of the Muslim",
//                         style: TextStyle(
//                           color: Theme.of(context).brightness == Brightness.dark
//                               ? AppTheme.textSec
//                               : Colors.black54,
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: ListView.separated(
//               padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
//               itemCount: kAzkarCategories.length,
//               separatorBuilder: (_, __) => const SizedBox(height: 16),
//               itemBuilder: (context, index) {
//                 final cat = kAzkarCategories[index];
//                 return GestureDetector(
//                   onTap: () => onSelect(cat),
//                   child: Container(
//                     height: 140,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(24),
//                       gradient: LinearGradient(
//                         colors: cat.gradient,
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: cat.gradient.first.withValues(alpha: 0.3),
//                           blurRadius: 15,
//                           offset: const Offset(0, 5),
//                         ),
//                       ],
//                     ),
//                     child: Stack(
//                       children: [
//                         Positioned(
//                           right: -20,
//                           bottom: -20,
//                           child: Icon(
//                             cat.icon,
//                             size: 140,
//                             color: Colors.white.withValues(alpha: 0.1),
//                           ),
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.all(20),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   GlassIcon(icon: cat.icon),
//                                   GlassTag(text: "${cat.count} Azkar"),
//                                 ],
//                               ),
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     cat.title,
//                                     style: const TextStyle(
//                                       fontSize: 22,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.white,
//                                     ),
//                                   ),
//                                   Text(
//                                     cat.arabic,
//                                     style: AppTheme.arabicFont.copyWith(
//                                       fontSize: 18,
//                                       color: Colors.white70,
//                                       height: 1,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class AzkarListScreen extends StatelessWidget {
//   final Category category;
//   final VoidCallback onBack;
//   final Function(ZikrItem) onSelect;

//   const AzkarListScreen({
//     super.key,
//     required this.category,
//     required this.onBack,
//     required this.onSelect,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         onBack();
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         body: SafeArea(
//           child: Column(
//             children: [
//               // Header with back button and title in same row
//               Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Row(
//                   children: [
//                     // Back Button
//                     GlassIconButton(icon: Icons.arrow_back, onTap: onBack),
//                     const SizedBox(width: 16),
//                     // Category Icon
//                     Container(
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(colors: category.gradient),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Icon(category.icon, color: Colors.white, size: 20),
//                     ),
//                     const SizedBox(width: 12),
//                     // Title
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             category.title,
//                             style: const TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Text(
//                             category.arabic,
//                             style: AppTheme.arabicFont.copyWith(
//                               fontSize: 14,
//                               color: AppTheme.textSec,
//                               height: 1,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               // Azkar List
//               Expanded(
//                 child: ListView.separated(
//                   padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
//                   itemCount: kAzkarList.length,
//                   separatorBuilder: (_, __) => const SizedBox(height: 12),
//                   itemBuilder: (context, index) {
//                     final zikr = kAzkarList[index];
//                     return _ExpandableZikrTile(
//                       zikr: zikr,
//                       category: category,
//                       onTap: () => onSelect(zikr),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class ZikrCounterScreen extends StatefulWidget {
//   final ZikrItem zikr;
//   final Category category;
//   final VoidCallback onBack;

//   const ZikrCounterScreen({
//     super.key,
//     required this.zikr,
//     required this.category,
//     required this.onBack,
//   });

//   @override
//   State<ZikrCounterScreen> createState() => _ZikrCounterScreenState();
// }

// class _ZikrCounterScreenState extends State<ZikrCounterScreen> {
//   int count = 0;
//   int hassanat = 0;
//   late Timer _timer;
//   int seconds = 0;

//   @override
//   void initState() {
//     super.initState();
//     _timer = Timer.periodic(
//       const Duration(seconds: 1),
//       (timer) => setState(() => seconds++),
//     );
//   }

//   @override
//   void dispose() {
//     _timer.cancel();
//     super.dispose();
//   }

//   void _increment() {
//     if (count < widget.zikr.target) {
//       setState(() {
//         count++;
//         hassanat += widget.zikr.hassanat;
//       });
//       HapticFeedback.lightImpact();
//     }
//   }

//   String get _formattedTime {
//     final m = (seconds ~/ 60).toString().padLeft(2, '0');
//     final s = (seconds % 60).toString().padLeft(2, '0');
//     return "$m:$s";
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final secondaryTextColor = isDark ? AppTheme.textSec : Colors.black54;
//     double progress = count / widget.zikr.target;
//     final isCompleted = count >= widget.zikr.target;

//     return WillPopScope(
//       onWillPop: () async {
//         widget.onBack();
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//         body: SafeArea(
//           child: SingleChildScrollView(
//             child: Column(
//               children: [
//                 // Header with back and reset buttons
//                 Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       GlassIconButton(icon: Icons.close, onTap: widget.onBack),
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(8),
//                             decoration: BoxDecoration(
//                               gradient: LinearGradient(
//                                 colors: widget.category.gradient,
//                               ),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Icon(
//                               widget.category.icon,
//                               color: Colors.white,
//                               size: 20,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 widget.category.title,
//                                 style: const TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               GlassTag(
//                                 text: _formattedTime,
//                                 icon: Icons.timer_outlined,
//                                 color: isDark
//                                     ? AppTheme.emerald
//                                     : Theme.of(context).primaryColor,
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       GlassIconButton(
//                         icon: Icons.refresh,
//                         onTap: () => setState(() {
//                           count = 0;
//                           hassanat = 0;
//                           seconds = 0;
//                         }),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 20),

//                 // Arabic Text Card
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: GlassContainer(
//                     child: Padding(
//                       padding: const EdgeInsets.all(24),
//                       child: Column(
//                         children: [
//                           Text(
//                             widget.zikr.text,
//                             textAlign: TextAlign.center,
//                             style: AppTheme.arabicFont.copyWith(
//                               fontSize: 26,
//                               height: 1.6,
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           Text(
//                             widget.zikr.textEn,
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                               color: secondaryTextColor,
//                               fontSize: 13,
//                               fontStyle: FontStyle.italic,
//                             ),
//                           ),
//                           Divider(
//                             color: isDark
//                                 ? Colors.white10
//                                 : Colors.black.withValues(alpha: 0.05),
//                             height: 24,
//                           ),
//                           Text(
//                             widget.zikr.meaning,
//                             textAlign: TextAlign.center,
//                             style: TextStyle(
//                               color: secondaryTextColor,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 40),

//                 // Counter Button
//                 GestureDetector(
//                   onTap: _increment,
//                   child: Container(
//                     width: 200,
//                     height: 200,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       gradient: RadialGradient(
//                         colors: [
//                           widget.category.gradient.first.withValues(alpha: 0.3),
//                           Colors.transparent,
//                         ],
//                       ),
//                     ),
//                     child: Stack(
//                       alignment: Alignment.center,
//                       children: [
//                         // Progress Ring
//                         SizedBox(
//                           width: 180,
//                           height: 180,
//                           child: CircularProgressIndicator(
//                             value: progress,
//                             strokeWidth: 10,
//                             backgroundColor: isDark
//                                 ? Colors.white.withValues(alpha: 0.1)
//                                 : Colors.black.withValues(alpha: 0.05),
//                             valueColor: AlwaysStoppedAnimation(
//                               isCompleted
//                                   ? AppTheme.emerald
//                                   : widget.category.gradient.first,
//                             ),
//                           ),
//                         ),
//                         // Inner Circle
//                         Container(
//                           width: 150,
//                           height: 150,
//                           decoration: BoxDecoration(
//                             color: isDark ? AppTheme.cardDark : Colors.white,
//                             shape: BoxShape.circle,
//                             boxShadow: [
//                               BoxShadow(
//                                 color: isDark
//                                     ? Colors.black.withValues(alpha: 0.4)
//                                     : Colors.black.withValues(alpha: 0.1),
//                                 blurRadius: 20,
//                                 spreadRadius: 5,
//                               ),
//                             ],
//                             border: Border.all(
//                               color: isDark
//                                   ? Colors.white.withValues(alpha: 0.1)
//                                   : Colors.black.withValues(alpha: 0.05),
//                               width: 2,
//                             ),
//                           ),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               if (isCompleted)
//                                 const Icon(
//                                   Icons.check_circle,
//                                   color: AppTheme.emerald,
//                                   size: 48,
//                                 )
//                               else ...[
//                                 Text(
//                                   "$count",
//                                   style: TextStyle(
//                                     fontSize: 48,
//                                     fontWeight: FontWeight.bold,
//                                     color: widget.category.gradient.first,
//                                   ),
//                                 ),
//                                 Text(
//                                   "/ ${widget.zikr.target}",
//                                   style: TextStyle(
//                                     color: secondaryTextColor,
//                                     fontSize: 14,
//                                   ),
//                                 ),
//                               ],
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 40),

//                 // Stats Row
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: GlassContainer(
//                           child: Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: Column(
//                               children: [
//                                 const Icon(
//                                   Icons.star,
//                                   color: AppTheme.amber,
//                                   size: 24,
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   "$hassanat",
//                                   style: const TextStyle(
//                                     fontSize: 20,
//                                     fontWeight: FontWeight.bold,
//                                     color: AppTheme.amber,
//                                   ),
//                                 ),
//                                 const Text(
//                                   "Hassanat",
//                                   style: TextStyle(
//                                     fontSize: 10,
//                                     color: Colors.grey,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: GlassContainer(
//                           child: Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: Column(
//                               children: [
//                                 Icon(
//                                   Icons.track_changes,
//                                   color: widget.category.gradient.first,
//                                   size: 24,
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   "${(progress * 100).round()}%",
//                                   style: TextStyle(
//                                     fontSize: 20,
//                                     fontWeight: FontWeight.bold,
//                                     color: widget.category.gradient.first,
//                                   ),
//                                 ),
//                                 const Text(
//                                   "Progress",
//                                   style: TextStyle(
//                                     fontSize: 10,
//                                     color: Colors.grey,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),

//                 const SizedBox(height: 16),

//                 // Virtue Note
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 24),
//                   child: GlassContainer(
//                     child: Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Row(
//                         children: [
//                           Icon(
//                             Icons.info_outline,
//                             color: widget.category.gradient.last,
//                             size: 20,
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               widget.zikr.notes,
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: secondaryTextColor,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),

//                 const SizedBox(height: 40),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // --- 2. DUAAS MODULE ---

// class DuaasNavigator extends StatefulWidget {
//   final Set<String> readDuaas;
//   final Function(String) onToggleRead;

//   const DuaasNavigator({
//     super.key,
//     required this.readDuaas,
//     required this.onToggleRead,
//   });

//   @override
//   State<DuaasNavigator> createState() => _DuaasNavigatorState();
// }

// class _DuaasNavigatorState extends State<DuaasNavigator> {
//   Category? selectedCategory;

//   @override
//   Widget build(BuildContext context) {
//     if (selectedCategory != null) {
//       return DuaasListScreen(
//         category: selectedCategory!,
//         readDuaas: widget.readDuaas,
//         onToggleRead: widget.onToggleRead,
//         onBack: () => setState(() => selectedCategory = null),
//       );
//     }
//     return DuaaCategoriesScreen(
//       readDuaas: widget.readDuaas,
//       onSelect: (cat) => setState(() => selectedCategory = cat),
//     );
//   }
// }

// class DuaaCategoriesScreen extends StatelessWidget {
//   final Function(Category) onSelect;
//   final Set<String> readDuaas;

//   const DuaaCategoriesScreen({
//     super.key,
//     required this.onSelect,
//     required this.readDuaas,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.transparent,
//       floatingActionButton: Padding(
//         padding: const EdgeInsets.only(bottom: 90),
//         child: FloatingActionButton(
//           onPressed: () =>
//               showDialog(context: context, builder: (_) => const AiDuaDialog()),
//           backgroundColor: AppTheme.indigo,
//           child: const Icon(Icons.auto_awesome, color: Colors.white),
//         ),
//       ),
//       body: SafeArea(
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(24),
//               child: Row(
//                 children: [
//                   // Back Button
//                   GlassIconButton(
//                     icon: Icons.arrow_back,
//                     onTap: () => Navigator.of(context).pop(),
//                   ),
//                   const SizedBox(width: 16),
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFF6366F1), Color(0xFFA855F7)],
//                       ),
//                       borderRadius: BorderRadius.circular(16),
//                       border: Border.all(color: Colors.white10),
//                     ),
//                     child: const Icon(
//                       Icons.volunteer_activism_rounded,
//                       color: Colors.white,
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           "Duaas",
//                           style: TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         Text(
//                           "Supplications",
//                           style: TextStyle(
//                             color:
//                                 Theme.of(context).brightness == Brightness.dark
//                                 ? AppTheme.textSec
//                                 : Colors.black54,
//                             fontSize: 12,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: GridView.builder(
//                 padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   childAspectRatio: 0.85,
//                   crossAxisSpacing: 12,
//                   mainAxisSpacing: 12,
//                 ),
//                 itemCount: kDuaaCategories.length,
//                 itemBuilder: (context, index) {
//                   final cat = kDuaaCategories[index];
//                   // Simple logic: filter mock list by category ID
//                   // In real app, filter proper list
//                   final catDuaas = kDuaaList
//                       .where((d) => d.categoryId == cat.id)
//                       .toList(); // Simplified mock logic
//                   final total = catDuaas.isEmpty
//                       ? 5
//                       : catDuaas.length; // Mock total if empty
//                   final read = catDuaas.isEmpty
//                       ? 0
//                       : catDuaas.where((d) => readDuaas.contains(d.id)).length;

//                   return GestureDetector(
//                     onTap: () => onSelect(cat),
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: AppTheme.cardDark,
//                         borderRadius: BorderRadius.circular(24),
//                         border: Border.all(
//                           color: Colors.white.withValues(alpha: 0.05),
//                         ),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withValues(alpha: 0.2),
//                             blurRadius: 10,
//                           ),
//                         ],
//                       ),
//                       child: Stack(
//                         children: [
//                           // Gradient Overlay
//                           Positioned.fill(
//                             child: Container(
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(24),
//                                 gradient: LinearGradient(
//                                   colors: cat.gradient,
//                                   begin: Alignment.topLeft,
//                                   end: Alignment.bottomRight,
//                                   stops: const [0, 0.6],
//                                 ),
//                               ),
//                               child: Opacity(
//                                 opacity: 0.2,
//                                 child: Container(color: Colors.black),
//                               ),
//                             ),
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.all(16),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Row(
//                                   mainAxisAlignment:
//                                       MainAxisAlignment.spaceBetween,
//                                   children: [
//                                     GlassContainer(
//                                       color: cat.gradient.first.withValues(alpha: 
//                                         0.2,
//                                       ),
//                                       child: Padding(
//                                         padding: const EdgeInsets.all(8),
//                                         child: Icon(
//                                           cat.icon,
//                                           size: 20,
//                                           color: Colors.white,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 const Spacer(),
//                                 Text(
//                                   cat.title,
//                                   style: const TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                                 Text(
//                                   cat.arabic,
//                                   style: AppTheme.arabicFont.copyWith(
//                                     fontSize: 14,
//                                     color: Colors.white70,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Align(
//                                   alignment: Alignment.bottomRight,
//                                   child: Container(
//                                     padding: const EdgeInsets.symmetric(
//                                       horizontal: 8,
//                                       vertical: 4,
//                                     ),
//                                     decoration: BoxDecoration(
//                                       color: Colors.black26,
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                     child: Text(
//                                       "$read/$total",
//                                       style: const TextStyle(
//                                         fontSize: 10,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class DuaasListScreen extends StatelessWidget {
//   final Category category;
//   final VoidCallback onBack;
//   final Set<String> readDuaas;
//   final Function(String) onToggleRead;

//   const DuaasListScreen({
//     super.key,
//     required this.category,
//     required this.onBack,
//     required this.readDuaas,
//     required this.onToggleRead,
//   });

//   @override
//   Widget build(BuildContext context) {
//     // Filter logic
//     final duaas = kDuaaList.where((d) => d.categoryId == category.id).toList();
//     // If empty use mock list for demo
//     final displayList = duaas.isEmpty ? kDuaaList : duaas;

//     final readCount = displayList.where((d) => readDuaas.contains(d.id)).length;
//     final width = MediaQuery.of(context).size.width;
//     return WillPopScope(
//       onWillPop: () async {
//         onBack();
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         body: SafeArea(
//           child: Column(
//             children: [
//               // Header with back button
//               Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Row(
//                   children: [
//                     // Back Button
//                     GlassIconButton(icon: Icons.arrow_back, onTap: onBack),
//                     const SizedBox(width: 16),
//                     // Category Icon
//                     Container(
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(colors: category.gradient),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Icon(category.icon, color: Colors.white, size: 20),
//                     ),
//                     const SizedBox(width: 12),
//                     // Title
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             category.title,
//                             style: const TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           Text(
//                             category.arabic,
//                             style: AppTheme.arabicFont.copyWith(
//                               fontSize: 14,
//                               color: AppTheme.textSec,
//                               height: 1,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     // Progress
//                     Column(
//                       children: [
//                         Text(
//                           "$readCount",
//                           style: const TextStyle(
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                             color: AppTheme.emerald,
//                           ),
//                         ),
//                         Text(
//                           "/${displayList.length}",
//                           style: const TextStyle(
//                             color: Colors.grey,
//                             fontSize: 12,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),

//               Expanded(
//                 child: ListView.separated(
//                   padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
//                   itemCount: displayList.length,
//                   separatorBuilder: (_, __) => const SizedBox(height: 12),
//                   itemBuilder: (context, index) {
//                     return _DuaaTile(
//                       duaa: displayList[index],
//                       category: category,
//                       isRead: readDuaas.contains(displayList[index].id),
//                       onToggleRead: () => onToggleRead(displayList[index].id),
//                     );
//                   },
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _DuaaTile extends StatefulWidget {
//   final DuaItem duaa;
//   final Category category;
//   final bool isRead;
//   final VoidCallback onToggleRead;

//   const _DuaaTile({
//     required this.duaa,
//     required this.category,
//     required this.isRead,
//     required this.onToggleRead,
//   });

//   @override
//   State<_DuaaTile> createState() => _DuaaTileState();
// }

// class _DuaaTileState extends State<_DuaaTile> {
//   bool isExpanded = false;

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => setState(() => isExpanded = !isExpanded),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         decoration: BoxDecoration(
//           color: widget.isRead
//               ? AppTheme.emerald.withValues(alpha: 0.15)
//               : AppTheme.cardDark.withValues(alpha: 0.6),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: widget.isRead
//                 ? AppTheme.emerald.withValues(alpha: 0.6)
//                 : Colors.white10,
//             width: widget.isRead ? 2 : 1,
//           ),
//           gradient: widget.isRead
//               ? null
//               : LinearGradient(
//                   colors: [
//                     widget.category.gradient.first.withValues(alpha: 0.05),
//                     Colors.transparent,
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//           boxShadow: widget.isRead
//               ? [
//                   BoxShadow(
//                     color: AppTheme.emerald.withValues(alpha: 0.2),
//                     blurRadius: 10,
//                     spreadRadius: 2,
//                   ),
//                 ]
//               : [],
//         ),
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   child: Row(
//                     children: [
//                       // Completed check icon - more prominent
//                       if (widget.isRead)
//                         Container(
//                           padding: const EdgeInsets.all(6),
//                           decoration: const BoxDecoration(
//                             color: AppTheme.emerald,
//                             shape: BoxShape.circle,
//                           ),
//                           child: const Icon(
//                             Icons.check,
//                             size: 14,
//                             color: Colors.white,
//                           ),
//                         ),
//                       if (widget.isRead) const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           widget.duaa.title,
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: widget.isRead
//                                 ? AppTheme.emerald
//                                 : Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Icon(
//                   isExpanded
//                       ? Icons.keyboard_arrow_up
//                       : Icons.keyboard_arrow_down,
//                   color: widget.isRead ? AppTheme.emerald : Colors.grey,
//                   size: 20,
//                 ),
//               ],
//             ),
//             const SizedBox(height: 10),
//             Align(
//               alignment: Alignment.centerRight,
//               child: Text(
//                 widget.duaa.arabic,
//                 style: AppTheme.arabicFont.copyWith(
//                   fontSize: 22,
//                   height: 1.5,
//                   color: widget.isRead
//                       ? AppTheme.emerald.withValues(alpha: 0.9)
//                       : Colors.white,
//                 ),
//                 textAlign: TextAlign.right,
//               ),
//             ),
//             if (isExpanded) ...[
//               const Divider(color: Colors.white10, height: 24),
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _InfoRow(
//                     "Transliteration",
//                     widget.duaa.transliteration,
//                     italic: true,
//                   ),
//                   const SizedBox(height: 12),
//                   _InfoRow("Translation", widget.duaa.translation),
//                 ],
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: GlassTag(
//                       text: "Reward: ${widget.duaa.reward}",
//                       icon: Icons.star_rounded,
//                       color: AppTheme.amber,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   // Mark as Read Button - Enhanced
//                   Expanded(
//                     child: GestureDetector(
//                       onTap: widget.onToggleRead,
//                       child: AnimatedContainer(
//                         duration: const Duration(milliseconds: 200),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 10,
//                         ),
//                         decoration: BoxDecoration(
//                           color: widget.isRead
//                               ? AppTheme.emerald
//                               : Colors.white.withValues(alpha: 0.1),
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: widget.isRead
//                                 ? AppTheme.emerald
//                                 : Colors.white.withValues(alpha: 0.2),
//                             width: 2,
//                           ),
//                           boxShadow: widget.isRead
//                               ? [
//                                   BoxShadow(
//                                     color: AppTheme.emerald.withValues(alpha: 0.3),
//                                     blurRadius: 8,
//                                   ),
//                                 ]
//                               : [],
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               widget.isRead
//                                   ? Icons.check_circle
//                                   : Icons.circle_outlined,
//                               size: 18,
//                               color: widget.isRead ? Colors.white : Colors.grey,
//                             ),
//                             const SizedBox(width: 8),
//                             Flexible(
//                               child: Text(
//                                 widget.isRead ? "Completed" : "Mark as Read",
//                                 style: TextStyle(
//                                   fontSize: 13,
//                                   fontWeight: FontWeight.bold,
//                                   color: widget.isRead
//                                       ? Colors.white
//                                       : Colors.grey,
//                                 ),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _InfoRow(String label, String content, {bool italic = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label.toUpperCase(),
//           style: const TextStyle(
//             fontSize: 10,
//             color: Colors.grey,
//             letterSpacing: 1.5,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           content,
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.white70,
//             fontStyle: italic ? FontStyle.italic : FontStyle.normal,
//             height: 1.4,
//           ),
//         ),
//       ],
//     );
//   }
// }
// // --- 3. ASK AI DIALOG ---

// class AiDuaDialog extends StatefulWidget {
//   const AiDuaDialog({super.key});

//   @override
//   State<AiDuaDialog> createState() => _AiDuaDialogState();
// }

// class _AiDuaDialogState extends State<AiDuaDialog> {
//   final TextEditingController _controller = TextEditingController();
//   bool isTyping = false;
//   DuaItem? result;

//   void _search() {
//     if (_controller.text.isEmpty) return;
//     setState(() => isTyping = true);
//     Future.delayed(const Duration(seconds: 2), () {
//       setState(() {
//         isTyping = false;
//         result = DuaItem(
//           id: 'ai1',
//           title: "Duaa for ${_controller.text}",
//           arabic: "رَبِّ اشْرَحْ لِي صَدْرِي",
//           transliteration: "Rabbish-rah li sadri...",
//           translation: "My Lord, expand for me my breast [with assurance]...",
//           categoryId: 'ai',
//           reward: 50,
//         );
//       });
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.transparent,
//       body: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
//         child: Center(
//           child: Container(
//             width: MediaQuery.of(context).size.width * 0.9,
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               color: Theme.of(context).brightness == Brightness.dark
//                   ? AppTheme.bgDark
//                   : Colors.white,
//               borderRadius: BorderRadius.circular(24),
//               border: Border.all(
//                 color: Theme.of(context).brightness == Brightness.dark
//                     ? Colors.white10
//                     : Colors.black12,
//               ),
//               boxShadow: const [
//                 BoxShadow(color: Colors.black26, blurRadius: 40),
//               ],
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Row(
//                       children: [
//                         Icon(Icons.auto_awesome, color: AppTheme.indigo),
//                         SizedBox(width: 8),
//                         Text(
//                           "Ask Noor AI",
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ],
//                     ),
//                     GestureDetector(
//                       onTap: () => Navigator.pop(context),
//                       child: const Icon(Icons.close, color: Colors.grey),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 20),

//                 if (result == null) ...[
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withValues(alpha: 0.05),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: TextField(
//                       controller: _controller,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: const InputDecoration(
//                         border: InputBorder.none,
//                         hintText: "E.g., Duaa for anxiety...",
//                         hintStyle: TextStyle(color: Colors.grey),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton.icon(
//                     onPressed: isTyping ? null : _search,
//                     icon: isTyping
//                         ? const SizedBox(
//                             width: 16,
//                             height: 16,
//                             child: CircularProgressIndicator(strokeWidth: 2),
//                           )
//                         : const Icon(Icons.search),
//                     label: Text(isTyping ? "Finding..." : "Find Duaa"),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: AppTheme.indigo,
//                       foregroundColor: Colors.white,
//                       minimumSize: const Size(double.infinity, 50),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                   ),
//                 ] else ...[
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: AppTheme.cardDark,
//                       borderRadius: BorderRadius.circular(16),
//                       border: const Border(
//                         left: BorderSide(color: AppTheme.indigo, width: 4),
//                       ),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           result!.title,
//                           style: const TextStyle(
//                             color: AppTheme.indigo,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Align(
//                           alignment: Alignment.centerRight,
//                           child: Text(
//                             result!.arabic,
//                             style: AppTheme.arabicFont,
//                           ),
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           result!.translation,
//                           style: const TextStyle(
//                             color: Colors.grey,
//                             fontSize: 12,
//                             fontStyle: FontStyle.italic,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   Row(
//                     children: [
//                       Expanded(
//                         child: OutlinedButton.icon(
//                           onPressed: () {},
//                           icon: const Icon(Icons.copy, size: 16),
//                           label: const Text("Copy"),
//                           style: OutlinedButton.styleFrom(
//                             foregroundColor: Colors.grey,
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed: () => setState(() {
//                             result = null;
//                             _controller.clear();
//                           }),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: AppTheme.indigo,
//                           ),
//                           child: const Text("Ask Another"),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// // --- SHARED COMPONENTS ---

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
//         filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
//         child: Container(
//           height: 70,
//           color: Theme.of(context).brightness == Brightness.dark
//               ? const Color(0xFF0F172A).withValues(alpha: 0.8)
//               : Colors.white.withValues(alpha: 0.8),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               _NavItem(
//                 icon: Icons.chat_bubble_outline_rounded,
//                 label: "AI Chat",
//                 index: 0,
//                 currentIndex: currentIndex,
//                 onTap: onTap,
//               ),
//               Container(width: 1, height: 30, color: Colors.white10),
//               _NavItem(
//                 icon: Icons.menu_book_rounded,
//                 label: "Azkar",
//                 index: 1,
//                 currentIndex: currentIndex,
//                 onTap: onTap,
//               ),
//               Container(width: 1, height: 30, color: Colors.white10),
//               _NavItem(
//                 icon: Icons.volunteer_activism_rounded,
//                 label: "Duaas",
//                 index: 2,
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
//   final String label;
//   final int index;
//   final int currentIndex;
//   final Function(int) onTap;

//   const _NavItem({
//     required this.icon,
//     required this.label,
//     required this.index,
//     required this.currentIndex,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     bool isSelected = index == currentIndex;
//     return GestureDetector(
//       onTap: () => onTap(index),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             icon,
//             color: isSelected ? AppTheme.emerald : Colors.grey,
//             size: 24,
//           ),
//           const SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 10,
//               color: isSelected ? AppTheme.emerald : Colors.grey,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class GlassContainer extends StatelessWidget {
//   final Widget child;
//   final Color color;
//   const GlassContainer({
//     super.key,
//     required this.child,
//     this.color = Colors.white,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return Container(
//       decoration: BoxDecoration(
//         color: isDark ? color.withValues(alpha: 0.05) : color.withValues(alpha: 0.1),
//         borderRadius: BorderRadius.circular(24),
//         border: Border.all(
//           color: isDark
//               ? Colors.white.withValues(alpha: 0.05)
//               : Colors.black.withValues(alpha: 0.05),
//         ),
//       ),
//       child: child,
//     );
//   }
// }

// class GlassIconButton extends StatelessWidget {
//   final IconData icon;
//   final VoidCallback onTap;
//   const GlassIconButton({super.key, required this.icon, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return GestureDetector(
//       onTap: onTap,
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(50),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
//           child: Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: isDark
//                   ? Colors.white.withValues(alpha: 0.1)
//                   : Colors.black.withValues(alpha: 0.05),
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: isDark
//                     ? Colors.white.withValues(alpha: 0.1)
//                     : Colors.black.withValues(alpha: 0.05),
//               ),
//             ),
//             child: Icon(icon, color: isDark ? Colors.white : Colors.black87),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class GlassIcon extends StatelessWidget {
//   final IconData icon;
//   const GlassIcon({super.key, required this.icon});

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     return Container(
//       padding: const EdgeInsets.all(8),
//       decoration: BoxDecoration(
//         color: isDark
//             ? Colors.white.withValues(alpha: 0.2)
//             : Colors.black.withValues(alpha: 0.05),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Icon(icon, color: Colors.white, size: 20),
//     );
//   }
// }

// class GlassTag extends StatelessWidget {
//   final String text;
//   final IconData? icon;
//   final Color color;

//   const GlassTag({
//     super.key,
//     required this.text,
//     this.icon,
//     this.color = Colors.white,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.1),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: color.withValues(alpha: 0.2)),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           if (icon != null) ...[
//             Icon(icon, size: 12, color: color),
//             const SizedBox(width: 4),
//           ],
//           Text(
//             text,
//             style: TextStyle(
//               color: color,
//               fontSize: 10,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _ExpandableZikrTile extends StatefulWidget {
//   final ZikrItem zikr;
//   final Category category;
//   final VoidCallback onTap;

//   const _ExpandableZikrTile({
//     required this.zikr,
//     required this.category,
//     required this.onTap,
//   });

//   @override
//   State<_ExpandableZikrTile> createState() => _ExpandableZikrTileState();
// }

// class _ExpandableZikrTileState extends State<_ExpandableZikrTile> {
//   bool isExpanded = false;

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final secondaryTextColor = isDark ? AppTheme.textSec : Colors.black54;

//     return GestureDetector(
//       onTap: widget.onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: isDark
//                 ? Colors.white.withValues(alpha: 0.05)
//                 : Colors.black.withValues(alpha: 0.05),
//           ),
//           color: isDark
//               ? AppTheme.cardDark.withValues(alpha: 0.6)
//               : Colors.white.withValues(alpha: 0.8),
//         ),
//         child: Stack(
//           children: [
//             // Gradient Overlay
//             Positioned.fill(
//               child: Container(
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(20),
//                   gradient: LinearGradient(
//                     colors: [
//                       widget.category.gradient.first.withValues(alpha: 0.1),
//                       Colors.transparent,
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                 ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Target count and expand icon in same row
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       GlassTag(text: "${widget.zikr.target}x"),
//                       GestureDetector(
//                         onTap: () => setState(() => isExpanded = !isExpanded),
//                         child: Container(
//                           padding: const EdgeInsets.all(6),
//                           decoration: BoxDecoration(
//                             color: isDark
//                                 ? Colors.white.withValues(alpha: 0.1)
//                                 : Colors.black.withValues(alpha: 0.05),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               Icon(
//                                 isExpanded
//                                     ? Icons.keyboard_arrow_up
//                                     : Icons.keyboard_arrow_down,
//                                 size: 16,
//                                 color: Colors.grey,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 16),

//                   // Arabic text
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: Text(
//                       widget.zikr.text,
//                       style: AppTheme.arabicFont.copyWith(fontSize: 22),
//                       textAlign: TextAlign.right,
//                     ),
//                   ),
//                   const SizedBox(height: 8),

//                   // Transliteration
//                   Text(
//                     widget.zikr.textEn,
//                     style: TextStyle(
//                       color: secondaryTextColor,
//                       fontSize: 11,
//                       fontStyle: FontStyle.italic,
//                     ),
//                   ),
//                   const SizedBox(height: 4),

//                   // Meaning
//                   Text(
//                     widget.zikr.meaning,
//                     style: TextStyle(color: secondaryTextColor, fontSize: 12),
//                   ),

//                   // Expanded Section - Virtue
//                   if (isExpanded) ...[
//                     const Divider(color: Colors.black12, height: 24),
//                     Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Icon(
//                           Icons.star_outline,
//                           size: 16,
//                           color: widget.category.gradient.first,
//                         ),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const Text(
//                                 "VIRTUE",
//                                 style: TextStyle(
//                                   fontSize: 10,
//                                   color: Colors.grey,
//                                   letterSpacing: 1.5,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 widget.zikr.notes,
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   color: isDark
//                                       ? Colors.white70
//                                       : Colors.black87,
//                                   fontStyle: FontStyle.italic,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class IslamicPatternPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = Colors.white.withValues(alpha: 0.02)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1;
//     const double step = 60;
//     for (double y = 0; y < size.height; y += step) {
//       for (double x = 0; x < size.width; x += step) {
//         canvas.drawCircle(Offset(x, y), step / 3, paint);
//       }
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
