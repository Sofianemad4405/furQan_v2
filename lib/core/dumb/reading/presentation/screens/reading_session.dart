import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/dumb/reading/data/enums/enums.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah_meta.dart';
import 'package:furqan/core/dumb/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/core/dumb/reading/presentation/widgets/ayah_card.dart';
import 'package:furqan/core/dumb/reading/presentation/widgets/sheets/surah_selection_sheet.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';

class ReadingSessionScreen extends StatefulWidget {
  const ReadingSessionScreen({super.key, required this.surahIndex});
  final int surahIndex;

  @override
  State<ReadingSessionScreen> createState() => _ReadingSessionScreenState();
}

class _ReadingSessionScreenState extends State<ReadingSessionScreen> {
  int _seconds = 0;
  Timer? _timer;
  late final AudioPlayer _player;
  late int _currentSurahIndex;
  List<SurahMeta> _surahs = [];

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _currentSurahIndex = widget.surahIndex;
    _startTimer();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted) {
        setState(() {
          _surahs = surahs;
        });
      }
    } catch (e) {
      // Failed to load surahs - sheet will be disabled
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) => setState(() => _seconds++),
    );
  }

  void _resetSession() {
    setState(() {
      _seconds = 0;
    });
    // Stop and reset audio player
    _player.stop();
  }

  Future<void> _openSurahSelectionSheet() async {
    if (_surahs.isEmpty) return;

    final selectedSurahIndex = await showSurahSelectionSheet(
      context: context,
      surahs: _surahs,
      currentSurahIndex: _currentSurahIndex,
    );

    if (selectedSurahIndex != null &&
        selectedSurahIndex != _currentSurahIndex) {
      // User selected a different surah
      setState(() {
        _currentSurahIndex = selectedSurahIndex;
      });

      // Reset all counters and timer
      _resetSession();

      // Load the new surah
      if (mounted) {
        final formattedIndex = selectedSurahIndex.toString().padLeft(3, '0');
        context.read<ReadingCubit>().loadSurah(formattedIndex);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _player.dispose();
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
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          BlocBuilder<ReadingCubit, ReadingState>(
            builder: (context, state) {
              if (state.status != ReadingStatus.loaded || state.surah == null) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF059669)),
                );
              }

              final surah = state.surah!;
              // Safety: Clamp index to valid range
              print(
                '🟢 ReadingSession RAW index: ${state.currentVerseIndex}, verses: ${surah.verses.length}',
              );
              final currentVerseIndex = state.currentVerseIndex.clamp(
                0,
                surah.verses.length - 1,
              );
              print('🟢 ReadingSession CLAMPED index: $currentVerseIndex');

              return SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      // physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Column(
                          children: [
                            // Top Bar
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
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
                                          color: isDark
                                              ? Colors.white54
                                              : Colors.black54,
                                        ),
                                      ),
                                      Text(
                                        surah.name,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: isDark
                                              ? Colors.white
                                              : Colors.black,
                                        ),
                                      ),
                                    ],
                                  ),
                                  _circleBtn(
                                    Icons.more_horiz_rounded,
                                    isDark,
                                    () {},
                                  ),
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
                                    "${currentVerseIndex + 1}/${surah.verses.length}",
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

                            const Gap(20),
                            AyahCard(
                              verseNumber: currentVerseIndex + 1,
                              player: _player,
                              openSheet: _openSurahSelectionSheet,
                              toggleAyahToLikes: () {
                                context.read<ReadingCubit>().toggleLike();
                              },
                              surahIndex: _currentSurahIndex,
                            ),
                            const Gap(20),

                            // Bottom Nav
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 24,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _circleBtn(
                                    Icons.arrow_back_rounded,
                                    isDark,
                                    () async {
                                      // Always stop and reset audio player when navigating
                                      // This ensures the player is in idle state for the new verse
                                      await _player.stop();
                                      if (mounted) {
                                        // ignore: use_build_context_synchronously
                                        context
                                            .read<ReadingCubit>()
                                            .previousVerse();
                                      }
                                    },
                                  ),
                                  Text(
                                    "${currentVerseIndex + 1} of ${surah.verses.length}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.black54,
                                    ),
                                  ),
                                  _circleBtn(
                                    Icons.arrow_forward_rounded,
                                    isDark,
                                    () async {
                                      // Always stop and reset audio player when navigating
                                      // This ensures the player is in idle state for the new verse
                                      await _player.stop();
                                      if (mounted) {
                                        // ignore: use_build_context_synchronously
                                        context
                                            .read<ReadingCubit>()
                                            .nextVerse();
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const Gap(40), // Extra space at bottom
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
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
