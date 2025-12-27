import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/reading/domain/view_models/surah_view.dart';
import 'package:furqan/core/dumb/reading/presentation/screens/listening_session.dart';
import 'package:furqan/core/dumb/reading/presentation/screens/reading_session.dart';
import 'package:furqan/core/entities/surah_entity.dart';
import 'package:furqan/features/reading/domain/reading_repo.dart';

enum ModeType { reading, listening, pages }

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
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          surah == null
              ? const Center(
                  child: CircularProgressIndicator(color: Color(0xFF059669)),
                )
              : SafeArea(
                  child: Column(
                    children: [
                      const SizedBox(height: 90),

                      // Question prompt
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            Text(
                              "How do you want to read",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? Colors.grey[400]
                                    : Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.surahName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Centered mode cards
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildModeCard(
                                  context: context,
                                  mode: ModeType.reading,
                                  title: "Reading Mode",
                                  subtitle:
                                      "Read ayah by ayah with translation",
                                  surah: surah!,
                                  icon: Icons.menu_book_rounded,
                                  highlight: false,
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
                        ),
                      ),
                      const SizedBox(height: 100), // Space for bottom nav
                    ],
                  ),
                ),

          // Floating back button
          Positioned(
            top: 60,
            left: 24,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.05),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.2)
                        : Colors.black.withOpacity(0.1),
                  ),
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 20,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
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
    required SurahView surah,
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
