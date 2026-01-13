import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class VerseAudioHighlight extends StatefulWidget {
  final AudioPlayer player;
  final String verseText;
  final bool isDark;
  final double fontSize;
  final String fontFamily;

  const VerseAudioHighlight({
    super.key,
    required this.player,
    required this.verseText,
    required this.isDark,
    this.fontSize = 24.0,
    this.fontFamily = "Amiri",
  });

  @override
  State<VerseAudioHighlight> createState() => _VerseAudioHighlightState();
}

class _VerseAudioHighlightState extends State<VerseAudioHighlight> {
  double _smoothedProgress = 0.0;

  // Quranic annotation marks that have no voice/audio
  // These are decorative symbols like pause marks, sajda marks, etc.
  static final RegExp _quranicMarksRegex = RegExp(
    r'[\u06D6-\u06ED\u0600-\u0605\u0610-\u061A\u064B-\u065F\u0670\u06D4\u06D5۝۩٭﴾﴿]',
  );

  // Check if a word contains only Quranic marks (no real letters)
  bool _isOnlyQuranicMarks(String word) {
    // Remove all Quranic marks and see if anything remains
    final withoutMarks = word.replaceAll(_quranicMarksRegex, '').trim();
    return withoutMarks.isEmpty;
  }

  double _smooth(double current, double target) {
    // Smaller = smoother and slower animation
    const smoothingFactor = 0.12;
    return current + (target - current) * smoothingFactor;
  }

  @override
  void didUpdateWidget(VerseAudioHighlight oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset the highlight progress when the verse text changes
    if (oldWidget.verseText != widget.verseText) {
      _smoothedProgress = 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Split verse into words
    final allWords = widget.verseText.split(RegExp(r'\s+'));

    // Create list of words with their indices and whether they're "real" words
    final wordData = <Map<String, dynamic>>[];
    int realWordCount = 0;

    for (int i = 0; i < allWords.length; i++) {
      final word = allWords[i];
      final isRealWord = !_isOnlyQuranicMarks(word);

      wordData.add({
        'word': word,
        'isRealWord': isRealWord,
        'realWordIndex': isRealWord ? realWordCount : -1,
      });

      if (isRealWord) {
        realWordCount++;
      }
    }

    final totalRealWords = realWordCount;

    return StreamBuilder<PlayerState>(
      stream: widget.player.playerStateStream,
      builder: (context, playerSnapshot) {
        final playerState = playerSnapshot.data;
        final playing = playerState?.playing ?? false;
        final processingState = playerState?.processingState;
        final isIdle = processingState == ProcessingState.idle;
        final buffering = processingState == ProcessingState.buffering;
        final completed = processingState == ProcessingState.completed;

        return StreamBuilder<Duration>(
          stream: widget.player.positionStream,
          builder: (context, positionSnapshot) {
            final position = positionSnapshot.data ?? Duration.zero;
            final duration = widget.player.duration ?? Duration.zero;

            // Force progress to 0 if player is idle (stopped) or has no duration
            // This prevents highlight from persisting when navigating to new verse
            double rawProgress = 0.0;
            if (!isIdle && duration.inMilliseconds > 0) {
              rawProgress = (position.inMilliseconds / duration.inMilliseconds)
                  .clamp(0.0, 1.0);
            }

            // If player is idle, reset smoothed progress immediately
            // This handles the case when user navigates to new verse
            if (isIdle || duration.inMilliseconds == 0) {
              _smoothedProgress = 0.0;
            } else {
              // Smooth the progress for fluid animation
              _smoothedProgress = _smooth(_smoothedProgress, rawProgress);
            }

            // Calculate which REAL word is currently being read
            // Only count words that actually have audio
            final currentRealWordIndex = totalRealWords > 0
                ? (_smoothedProgress * totalRealWords).floor().clamp(
                    0,
                    totalRealWords,
                  )
                : 0;

            // Show highlight only when actually playing or paused (not idle)
            // Don't show highlight when player is idle (stopped/navigated away)
            final isPaused =
                !playing &&
                !completed &&
                !isIdle &&
                position.inMilliseconds > 0 &&
                duration.inMilliseconds > 0;
            final showHighlight =
                (playing && !buffering && !completed && !isIdle) || isPaused;

            final highlightColor = widget.isDark
                ? const Color(0xff00D4AA) // Brighter green for dark mode
                : const Color(0xff059669); // Darker green for light mode

            final normalColor = widget.isDark ? Colors.white : Colors.black;

            final dimColor = widget.isDark
                ? Colors.white.withValues(alpha: 0.4)
                : Colors.black.withValues(alpha: 0.4);

            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: showHighlight
                    ? (widget.isDark
                          ? const Color(0xFF0F172A).withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.5))
                    : Colors.transparent,
              ),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8, // Space between words
                  runSpacing: 12, // Space between lines
                  children: List.generate(wordData.length, (index) {
                    final data = wordData[index];
                    final word = data['word'] as String;
                    final isRealWord = data['isRealWord'] as bool;
                    final realWordIndex = data['realWordIndex'] as int;

                    // For Quranic marks (non-real words), inherit the state of the previous real word
                    bool isHighlighted = false;
                    bool isCurrentWord = false;

                    if (isRealWord) {
                      isHighlighted =
                          showHighlight && realWordIndex < currentRealWordIndex;
                      isCurrentWord =
                          showHighlight &&
                          realWordIndex == currentRealWordIndex;
                    } else {
                      // For marks, check if the next real word has been reached
                      // Find the next real word's index
                      int nextRealWordIndex = -1;
                      for (int i = index + 1; i < wordData.length; i++) {
                        if (wordData[i]['isRealWord'] as bool) {
                          nextRealWordIndex =
                              wordData[i]['realWordIndex'] as int;
                          break;
                        }
                      }

                      if (nextRealWordIndex != -1) {
                        // Mark is highlighted if the next real word has been passed
                        isHighlighted =
                            showHighlight &&
                            nextRealWordIndex <= currentRealWordIndex;
                      } else {
                        // No next real word, check if we're past the last real word
                        isHighlighted =
                            showHighlight &&
                            currentRealWordIndex >= totalRealWords;
                      }
                    }

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOut,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: isCurrentWord
                            ? highlightColor.withValues(alpha: 0.3)
                            : isHighlighted
                            ? highlightColor.withValues(alpha: 0.15)
                            : Colors.transparent,
                      ),
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 150),
                        style: TextStyle(
                          fontFamily: widget.fontFamily,
                          fontSize: isCurrentWord
                              ? widget.fontSize *
                                    1.05 // Slightly larger current word
                              : widget.fontSize,
                          height: 1.8,
                          fontWeight: isCurrentWord
                              ? FontWeight.w900
                              : FontWeight.bold,
                          color: showHighlight
                              ? (isCurrentWord
                                    ? highlightColor
                                    : isHighlighted
                                    ? normalColor
                                    : dimColor)
                              : normalColor,
                        ),
                        child: Text(word),
                      ),
                    );
                  }),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
