import 'dart:developer';

import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:async';

import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/entities/surah_entity.dart';
import 'package:furqan/features/reading/domain/entities/surah_base_entity.dart';
import 'package:furqan/features/reading/domain/reading_repo.dart'; // For Timer

// --- MOCK DATA ---
// const List<Map<String, dynamic>> _surahs = [
//   {
//     'num': 1,
//     'en': 'Al-Fatiha',
//     'ar': 'الفاتحة',
//     'meaning': 'The Opening',
//     'ayahs': 7,
//     'type': 'Makki',
//     'duration': '0:45',
//   },
//   {
//     'num': 2,
//     'en': 'Al-Baqarah',
//     'ar': 'البقرة',
//     'meaning': 'The Cow',
//     'ayahs': 286,
//     'type': 'Madani',
//     'duration': '2:15:00',
//   },
//   {
//     'num': 3,
//     'en': 'Al-Imran',
//     'ar': 'آل عمران',
//     'meaning': 'Family of Imran',
//     'ayahs': 200,
//     'type': 'Madani',
//     'duration': '1:45:00',
//   },
//   {
//     'num': 18,
//     'en': 'Al-Kahf',
//     'ar': 'الكهف',
//     'meaning': 'The Cave',
//     'ayahs': 110,
//     'type': 'Makki',
//     'duration': '25:30',
//   },
//   {
//     'num': 36,
//     'en': 'Ya-Sin',
//     'ar': 'يس',
//     'meaning': 'Ya-Sin',
//     'ayahs': 83,
//     'type': 'Makki',
//     'duration': '15:20',
//   },
//   {
//     'num': 67,
//     'en': 'Al-Mulk',
//     'ar': 'الملك',
//     'meaning': 'The Sovereignty',
//     'ayahs': 30,
//     'type': 'Makki',
//     'duration': '6:15',
//   },
// ];

enum ModeType { reading, listening, pages }

const List<Map<String, String>> _reciters = [
  {
    'id': '1',
    'name': 'Mishary Alafasy',
    'img': 'https://i.pravatar.cc/150?img=11',
  },
  {
    'id': '2',
    'name': 'Abdul Rahman Al-Sudais',
    'img': 'https://i.pravatar.cc/150?img=12',
  },
  {
    'id': '3',
    'name': 'Saud Al-Shuraim',
    'img': 'https://i.pravatar.cc/150?img=13',
  },
  {
    'id': '4',
    'name': 'Maher Al-Muaiqly',
    'img': 'https://i.pravatar.cc/150?img=14',
  },
];

/// --------------------------------------------------------------------------
/// 1. LANDING PAGE
/// --------------------------------------------------------------------------
class ReadingLandingScreen extends StatefulWidget {
  const ReadingLandingScreen({super.key});

  @override
  State<ReadingLandingScreen> createState() => _ReadingLandingScreenState();
}

class _ReadingLandingScreenState extends State<ReadingLandingScreen> {
  List<SurahBaseEntity> surahs = [];
  @override
  void initState() {
    super.initState();
    _getSurahs();
  }

  void _getSurahs() async {
    final readingRepo = sl<ReadingRepo>();
    surahs = await readingRepo.getSurahs();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  // Large Icon with Glow
                  Container(
                    width: 160,
                    height: 160,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                const Color(0xFF059669).withOpacity(0.2),
                                Colors.transparent,
                              ]
                            : [
                                const Color(0xFF10B981).withOpacity(0.2),
                                Colors.transparent,
                              ],
                      ),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.1)
                            : const Color(0xFF10B981).withOpacity(0.3),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF10B981).withOpacity(0.2),
                          blurRadius: 60,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.menu_book_rounded,
                      size: 64,
                      color: isDark
                          ? const Color(0xFF34D399)
                          : const Color(0xFF059669),
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Title
                  Text(
                    "Start Your Quran\nReading Journey",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Subtitle
                  Text(
                    "Select a Surah and begin your spiritual journey. Each ayah you read brings you closer to Allah.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: isDark
                          ? Colors.blueGrey[400]
                          : Colors.blueGrey[600],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // CTA Button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () => _showSurahDialog(context, surahs),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFF059669).withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        "Choose Surah",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSurahDialog(BuildContext context, List<SurahBaseEntity> surahs) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Surah Selection",
      pageBuilder: (_, __, ___) => SurahSelectionDialog(surahs: surahs),
      transitionBuilder: (ctx, a1, a2, child) => Transform.scale(
        scale: Curves.easeOutBack.transform(a1.value),
        child: child,
      ),
    );
  }
}

/// --------------------------------------------------------------------------
/// 2. SURAH SELECTION DIALOG
/// --------------------------------------------------------------------------
class SurahSelectionDialog extends StatefulWidget {
  const SurahSelectionDialog({super.key, required this.surahs});
  final List<SurahBaseEntity> surahs;

  @override
  State<SurahSelectionDialog> createState() => _SurahSelectionDialogState();
}

class _SurahSelectionDialogState extends State<SurahSelectionDialog> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  List<SurahBaseEntity> get _filteredSurahs {
    if (_searchQuery.isEmpty) return widget.surahs;
    return widget.surahs.where((surah) {
      return surah.surahName.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          surah.surahNameArabic.contains(_searchQuery) ||
          surah.surahNameTranslation.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    log(widget.surahs.length.toString());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.6,
              maxWidth: 600,
            ),
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1E293B).withOpacity(0.95),
                        const Color(0xFF0F172A).withOpacity(0.98),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.95),
                        Colors.grey.shade50.withOpacity(0.98),
                      ],
                    ),
              borderRadius: BorderRadius.circular(0),
              border: Border.all(
                color: isDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.shade300,
                width: 1.5,
              ),
            ),
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.6,
              child: Column(
                children: [
                  // Header with close button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 16, 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF059669), Color(0xFF10B981)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF059669).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Select Surah",
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                "${widget.surahs.length} Surahs Available",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withOpacity(0.05)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(
                              Icons.close_rounded,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withOpacity(0.05)
                            : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.grey.shade300,
                        ),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        style: TextStyle(
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                        decoration: InputDecoration(
                          hintText: 'Search by name or number...',
                          hintStyle: TextStyle(
                            color: isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade600,
                            fontSize: 14,
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: isDark
                                ? Colors.grey.shade500
                                : Colors.grey.shade600,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.clear_rounded,
                                    color: isDark
                                        ? Colors.grey.shade500
                                        : Colors.grey.shade600,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Divider
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: isDark
                        ? Colors.white.withOpacity(0.08)
                        : Colors.grey.shade200,
                  ),

                  // Surah List
                  Expanded(
                    child: _filteredSurahs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.search_off_rounded,
                                  size: 64,
                                  color: isDark
                                      ? Colors.grey.shade700
                                      : Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No Surahs Found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: isDark
                                        ? Colors.grey.shade500
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Try searching with a different term',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? Colors.grey.shade600
                                        : Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredSurahs.length,
                            // shrinkWrap: true,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (ctx, index) {
                              final surah = _filteredSurahs[index];
                              final surahNumber =
                                  widget.surahs.indexOf(surah) + 1;

                              return Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    Navigator.pop(context);
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ModeSelectionScreen(
                                          surahNumber: surahNumber - 1,
                                          surahName: surah.surahName,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      gradient: isDark
                                          ? LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Colors.white.withOpacity(0.06),
                                                Colors.white.withOpacity(0.02),
                                              ],
                                            )
                                          : LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Colors.white,
                                                Colors.grey.shade50,
                                              ],
                                            ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isDark
                                            ? Colors.white.withOpacity(0.08)
                                            : Colors.grey.shade200,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        // Surah Number
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: isDark
                                                  ? [
                                                      const Color(
                                                        0xFF059669,
                                                      ).withOpacity(0.2),
                                                      const Color(
                                                        0xFF10B981,
                                                      ).withOpacity(0.1),
                                                    ]
                                                  : [
                                                      const Color(
                                                        0xFF10B981,
                                                      ).withOpacity(0.15),
                                                      const Color(
                                                        0xFF059669,
                                                      ).withOpacity(0.08),
                                                    ],
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: const Color(
                                                0xFF10B981,
                                              ).withOpacity(0.3),
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              "$surahNumber",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Color(0xFF059669),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),

                                        // Surah Info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                surah.surahName,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                  color: isDark
                                                      ? Colors.white
                                                      : const Color(0xFF0F172A),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Row(
                                                children: [
                                                  Flexible(
                                                    child: Container(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 6,
                                                            vertical: 2,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: isDark
                                                            ? Colors.white
                                                                  .withOpacity(
                                                                    0.05,
                                                                  )
                                                            : Colors
                                                                  .grey
                                                                  .shade200,
                                                      ),
                                                      child: Text(
                                                        surah
                                                            .surahNameTranslation,
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color: isDark
                                                              ? Colors
                                                                    .grey
                                                                    .shade400
                                                              : Colors
                                                                    .grey
                                                                    .shade700,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        maxLines: 1,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Icon(
                                                    Icons.circle,
                                                    size: 3,
                                                    color: isDark
                                                        ? Colors.grey.shade600
                                                        : Colors.grey.shade400,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    "${surah.totalAyah} Ayahs",
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: isDark
                                                          ? Colors.grey.shade500
                                                          : Colors
                                                                .grey
                                                                .shade600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Arabic Name
                                        Text(
                                          surah.surahNameArabic,
                                          style: const TextStyle(
                                            fontFamily: 'Amiri',
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF10B981),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// --------------------------------------------------------------------------
/// 3. MODE SELECTION
/// --------------------------------------------------------------------------
class ModeSelectionScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  const ModeSelectionScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
  });

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> {
  SurahEntity? surah;
  @override
  void initState() {
    super.initState();
    _getSurah(widget.surahNumber);
  }

  void _getSurah(int no) {
    final readingRepo = sl<ReadingRepo>();
    readingRepo.getSurahWithAudioAndTranslation(no).then((value) {
      setState(() {
        surah = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          surah == null
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF059669)),
                )
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        "Choose Mode",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        "How to experience Surah ${widget.surahName}?",
                        style: TextStyle(
                          fontSize: 16,
                          color: isDark
                              ? Colors.blueGrey[200]
                              : Colors.blueGrey[600],
                        ),
                      ),
                      const SizedBox(height: 40),

                      _buildModeCard(
                        context: context,
                        mode: ModeType.reading,
                        title: "Reading Mode",
                        subtitle: "Read ayah by ayah with translation",
                        surah: surah!,
                        icon: Icons.menu_book_rounded,
                        highlight: true,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 16),
                      _buildModeCard(
                        context: context,
                        mode: ModeType.listening,
                        title: "Listening Mode",
                        subtitle: "Listen to beautiful recitations",
                        surah: surah!,
                        icon: Icons.headphones_rounded,
                        highlight: false,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 16),
                      _buildModeCard(
                        context: context,
                        mode: ModeType.pages,
                        title: "Pages Mode",
                        subtitle: "Read traditional Mushaf pages",
                        surah: surah!,
                        icon: Icons.auto_stories_rounded,
                        highlight: false,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildModeCard({
    required BuildContext context,
    required ModeType mode,
    required String title,
    required SurahEntity surah,
    required String subtitle,
    required IconData icon,
    required bool highlight,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () {
        if (mode == ModeType.reading) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReadingSessionScreen(surah: surah),
            ),
          );
        } else if (mode == ModeType.listening) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ListeningSessionScreen(surah: surah),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark
              ? (highlight
                    ? const Color(0xFF059669).withOpacity(0.1)
                    : Colors.white.withOpacity(0.05))
              : (highlight
                    ? const Color(0xFF059669).withOpacity(0.05)
                    : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: highlight
                ? const Color(0xFF059669)
                : (isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.grey.withOpacity(0.2)),
            width: highlight ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: highlight
                    ? const Color(0xFF059669)
                    : (isDark ? Colors.white54 : Colors.black54),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? Colors.blueGrey[300]
                          : Colors.blueGrey[500],
                    ),
                  ),
                ],
              ),
            ),
            if (highlight)
              const Icon(Icons.check_circle_rounded, color: Color(0xFF059669)),
          ],
        ),
      ),
    );
  }
}

/// --------------------------------------------------------------------------
/// 4. READING SESSION (Spotify-Style Lyrics Card)
/// --------------------------------------------------------------------------
class ReadingSessionScreen extends StatefulWidget {
  final SurahEntity surah;
  const ReadingSessionScreen({super.key, required this.surah});

  @override
  State<ReadingSessionScreen> createState() => _ReadingSessionScreenState();
}

class _ReadingSessionScreenState extends State<ReadingSessionScreen> {
  int _seconds = 0;
  Timer? _timer;
  int _currentAyah = 1;
  bool _isPlaying = false;
  bool _isLiked = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) => setState(() => _seconds++),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _circleBtn(
                        Icons.arrow_back_ios_new_rounded,
                        isDark,
                        () => Navigator.pop(context),
                      ),
                      Column(
                        children: [
                          Text(
                            "Reading Mode",
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white54 : Colors.black54,
                            ),
                          ),
                          Text(
                            widget.surah.surahName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                        ],
                      ),
                      _circleBtn(Icons.more_horiz_rounded, isDark, () {}),
                    ],
                  ),
                ),

                // Stats Row
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      _statChip(
                        Icons.timer_outlined,
                        _formattedTime,
                        "Time",
                        isDark,
                      ),
                      const SizedBox(width: 10),
                      _statChip(
                        Icons.menu_book_rounded,
                        "$_currentAyah/${widget.surah.totalAyah}",
                        "Ayahs",
                        isDark,
                      ),
                      const SizedBox(width: 10),
                      _statChip(
                        Icons.star_border_rounded,
                        "${(_seconds * 0.5).toInt()}",
                        "Hasanat",
                        isDark,
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Main Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  height: MediaQuery.of(context).size.height * 0.55,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A).withOpacity(0.6)
                        : Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            // Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Icon(
                                  Icons.share_outlined,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black45,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      widget.surah.surahName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF059669),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        "$_currentAyah",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _isLiked = !_isLiked),
                                  child: Icon(
                                    _isLiked
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: _isLiked
                                        ? Colors.red
                                        : (isDark
                                              ? Colors.white54
                                              : Colors.black45),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            // Text
                            const Text(
                              "بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ",
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: 32,
                                height: 1.8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Spacer(),
                            // Controls
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _reciterAvatar(_reciters[0]['img']!),
                                const SizedBox(width: 20),
                                GestureDetector(
                                  onTap: () =>
                                      setState(() => _isPlaying = !_isPlaying),
                                  child: Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF059669),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(
                                            0xFF059669,
                                          ).withOpacity(0.4),
                                          blurRadius: 10,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      _isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 32,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Icon(
                                  Icons.translate_rounded,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black45,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Divider(
                              color: isDark ? Colors.white10 : Colors.black12,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "In the name of Allah, the Entirely Merciful, the Especially Merciful.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? Colors.blueGrey[200]
                                    : Colors.blueGrey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // Bottom Nav
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 24,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _circleBtn(Icons.arrow_back_rounded, isDark, () {
                        if (_currentAyah > 1) setState(() => _currentAyah--);
                      }),
                      Text(
                        "$_currentAyah of ${widget.surah.totalAyah}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                      _circleBtn(Icons.arrow_forward_rounded, isDark, () {
                        if (_currentAyah < (widget.surah.totalAyah)) {
                          setState(() => _currentAyah++);
                        }
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String val, String label, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.grey.withOpacity(0.2),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF059669)),
            const SizedBox(height: 4),
            Text(
              val,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleBtn(IconData icon, bool isDark, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
        ),
        child: Icon(
          icon,
          size: 20,
          color: isDark ? Colors.white : Colors.black87,
        ),
      ),
    );
  }

  Widget _reciterAvatar(String url) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF059669).withOpacity(0.5)),
        image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover),
      ),
    );
  }
}

/// --------------------------------------------------------------------------
/// 5. LISTENING SESSION (Premium Player)
/// --------------------------------------------------------------------------
class ListeningSessionScreen extends StatefulWidget {
  final SurahEntity surah;
  const ListeningSessionScreen({super.key, required this.surah});

  @override
  State<ListeningSessionScreen> createState() => _ListeningSessionScreenState();
}

class _ListeningSessionScreenState extends State<ListeningSessionScreen> {
  int _seconds = 0;
  Timer? _timer;
  bool _isPlaying = false;
  double _progress = 30.0;
  Map<String, String> _currentReciter = _reciters[0];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) => setState(() => _seconds++),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  void _showReciterDialog(bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select Reciter",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 16),
            ..._reciters
                .map(
                  (r) => ListTile(
                    onTap: () {
                      setState(() => _currentReciter = r);
                      Navigator.pop(ctx);
                    },
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundImage: NetworkImage(r['img']!),
                    ),
                    title: Text(
                      r['name']!,
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    trailing: _currentReciter['id'] == r['id']
                        ? const Icon(Icons.check, color: Color(0xFF059669))
                        : null,
                  ),
                )
                .toList(),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Column(
                        children: [
                          Text(
                            "Listening Mode",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          Text(
                            "Listen to complete Surah",
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white54 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.playlist_play_rounded,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                        onPressed: () {},
                      ), // List placeholder
                    ],
                  ),
                ),

                const Spacer(),

                // Main Player Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A).withOpacity(0.6)
                        : Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Avatar
                      GestureDetector(
                        onTap: () => _showReciterDialog(isDark),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(
                                    0xFF059669,
                                  ).withOpacity(0.3),
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF059669,
                                    ).withOpacity(0.2),
                                    blurRadius: 40,
                                  ),
                                ],
                                image: DecorationImage(
                                  image: NetworkImage(_currentReciter['img']!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Container(
                              width: 140,
                              height: 140,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.black.withOpacity(0.3),
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Info
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isDark ? Colors.white24 : Colors.black12,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          color: isDark
                              ? Colors.white.withOpacity(0.05)
                              : Colors.grey.withOpacity(0.05),
                        ),
                        child: Text(
                          "SURAH ${widget.surah.surahNo}",
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.surah.surahName,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        widget.surah.surahNameArabic,
                        style: const TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 22,
                          color: Color(0xFF059669),
                        ),
                      ),
                      const SizedBox(height: 8),

                      GestureDetector(
                        onTap: () => _showReciterDialog(isDark),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Recited by ${_currentReciter['name']}",
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark
                                    ? Colors.blueGrey[200]
                                    : Colors.blueGrey[500],
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: Colors.grey,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Progress (Above Slider)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formattedTime,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            "duration",
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          activeTrackColor: const Color(0xFF059669),
                          inactiveTrackColor: isDark
                              ? Colors.white10
                              : Colors.black12,
                          thumbColor: const Color(0xFF059669),
                          overlayColor: const Color(
                            0xFF059669,
                          ).withOpacity(0.2),
                        ),
                        child: Slider(
                          value: _progress,
                          min: 0,
                          max: 100,
                          onChanged: (v) => setState(() => _progress = v),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Controls
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.skip_previous_rounded,
                              size: 32,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: Column(
                              children: [
                                Icon(
                                  Icons.replay_5_rounded,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                ),
                                const Text(
                                  "-5s",
                                  style: TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                            onPressed: () => setState(
                              () => _seconds = (_seconds - 5).clamp(0, 9999),
                            ),
                          ),
                          GestureDetector(
                            onTap: () =>
                                setState(() => _isPlaying = !_isPlaying),
                            child: Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: const Color(0xFF059669),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF059669,
                                    ).withOpacity(0.4),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 40,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Column(
                              children: [
                                Icon(
                                  Icons.forward_5_rounded,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                ),
                                const Text(
                                  "+5s",
                                  style: TextStyle(fontSize: 10),
                                ),
                              ],
                            ),
                            onPressed: () => setState(() => _seconds += 5),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.skip_next_rounded,
                              size: 32,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Metadata Chips
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 24,
                  ),
                  child: Row(
                    children: [
                      _metaChip(
                        Icons.access_time_rounded,
                        "Duration",
                        "widget.surah['duration']",
                        isDark,
                      ),
                      const SizedBox(width: 12),
                      _metaChip(
                        Icons.place_outlined,
                        "Type",
                        widget.surah.revelationPlace,
                        isDark,
                      ),
                      const SizedBox(width: 12),
                      _metaChip(
                        Icons.format_list_numbered_rounded,
                        "Ayahs",
                        "${widget.surah.totalAyah}",
                        isDark,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String label, String value, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF0F172A).withOpacity(0.5)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.black.withOpacity(0.05),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: const Color(0xFF059669)),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
                color: Colors.grey,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
