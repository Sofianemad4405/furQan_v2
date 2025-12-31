import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/dumb/listening/presentation/screens/reciter_selection.dart';
import 'package:furqan/core/dumb/reading/data/enums/enums.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/core/dumb/reading/presentation/screens/reading_session.dart';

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
  @override
  void initState() {
    super.initState();

    final surahIndex = widget.surahNumber.toString().padLeft(3, '0');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReadingCubit>().loadSurah(surahIndex);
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
          BlocBuilder<ReadingCubit, ReadingState>(
            builder: (context, state) {
              if (state.status == ReadingStatus.loading) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF059669)),
                );
              }

              if (state.status == ReadingStatus.error) {
                log("error ${state.errorMessage}");
                return Center(
                  child: Text(
                    'Error: ${state.errorMessage}',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                );
              }

              if (state.status != ReadingStatus.loaded || state.surah == null) {
                return const SizedBox.shrink();
              }

              // final surah = state.surah!; // No longer needed directly here

              return SafeArea(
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
                                subtitle: "Read ayah by ayah with translation",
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
              );
            },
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
    required String subtitle,
    required IconData icon,
    required bool highlight,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () {
        final state = context.read<ReadingCubit>().state;
        if (state.surah == null) return;

        if (mode == ModeType.reading) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  ReadingSessionScreen(surahIndex: widget.surahNumber),
            ),
          );
        } else if (mode == ModeType.listening) {
          final surah = state.surah!;
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReciterSelectionPage(
                currentSurahNumber: widget.surahNumber,
                surahName: widget.surahName,
                surahNameArabic:
                    surah.name, // Using surah.name as Arabic fallback for now
                revelationPlace: 'Meccan', // TODO: Get from surah data
                totalAyahs: surah.count,
                isDark: isDark,
              ),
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
