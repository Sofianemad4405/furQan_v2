import 'dart:async';

import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/dumb/reading/presentation/widgets/ayah_card.dart';
import 'package:furqan/core/dumb/reading/domain/view_models/surah_view.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';

class ReadingSessionScreen extends StatefulWidget {
  final SurahView surah;
  const ReadingSessionScreen({super.key, required this.surah});

  @override
  State<ReadingSessionScreen> createState() => _ReadingSessionScreenState();
}

class _ReadingSessionScreenState extends State<ReadingSessionScreen> {
  int _seconds = 0;
  Timer? _timer;
  int _currentAyah = 0; // Changed to 0 for 0-indexed verses array
  final bool _isPlaying = false;
  final bool _isLiked = false;
  late final AudioPlayer _player;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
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
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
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
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.black54,
                                    ),
                                  ),
                                  Text(
                                    widget.surah.name,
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
                                "${_currentAyah + 1}/${widget.surah.verses.length}",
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
                          surah: widget.surah,
                          verseNumber: _currentAyah,
                          player: _player,
                          openSheet: () {},
                          toggleAyahToLikes: () {},
                        ),
                        const Gap(20),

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
                                if (_currentAyah > 0) {
                                  setState(() => _currentAyah--);
                                }
                              }),
                              Text(
                                "${_currentAyah + 1} of ${widget.surah.verses.length}",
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
                                () {
                                  if (_currentAyah <
                                      (widget.surah.verses.length - 1)) {
                                    setState(() => _currentAyah++);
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
