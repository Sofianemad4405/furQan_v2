import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/features/reading/presentation/reader_audio.dart';
import 'package:furqan/features/reading/presentation/verse_playback.dart';
import 'package:furqan/features/reading/presentation/widgets/verse_actions.dart';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_state.dart';

class SurahLyricsView extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final String surahNameArabic;
  final ScrollController scrollController;

  const SurahLyricsView({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.surahNameArabic,
    required this.scrollController,
  });

  @override
  State<SurahLyricsView> createState() => _SurahLyricsViewState();
}

class _SurahLyricsViewState extends State<SurahLyricsView> with ReaderAudio {
  int? _currentlyPlayingAyah;

  @override
  void updateAudioHighlight(VerseSelection? verse) {
    _currentlyPlayingAyah = verse?.ayah;
  }

  // Keys for scrolling
  final Map<int, GlobalKey> _ayahKeys = {};

  @override
  void initState() {
    super.initState();
    // Load surah data using named parameter
    context.read<MushafTextCubit>().loadSurah(surahNumber: widget.surahNumber);
  }

  void _scrollToAyah(int ayahNumber) {
    final key = _ayahKeys[ayahNumber];
    if (key != null) {
      final ctx = key.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.1, // Near top
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? FurqanColors.night : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.surahNameArabic,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: FurqanType.stat,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    Text(
                      widget.surahName,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Content
          Expanded(
            child: BlocListener<AudioCubit, AudioState>(
              listenWhen: (prev, curr) =>
                  // Same surah and highlight changed
                  curr.currentSurahNumber == widget.surahNumber &&
                  prev.position != curr.position,
              listener: (context, audioState) {
                // AudioState doesn't track verse, but we can use highlightedAyahNumber from MushafTextState
                final mushafState = context.read<MushafTextCubit>().state;
                if (mushafState.highlightedAyahNumber != null) {
                  _scrollToAyah(mushafState.highlightedAyahNumber!);
                }
              },
              child: BlocBuilder<MushafTextCubit, MushafTextState>(
                builder: (context, state) {
                  if (state.status == MushafTextStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.status == MushafTextStatus.error) {
                    return Center(child: Text(state.errorMessage ?? 'Error'));
                  }

                  final surah = state.currentSurah;
                  if (surah == null) {
                    return const Center(child: Text('Surah not found'));
                  }

                  return BlocBuilder<AudioCubit, AudioState>(
                    builder: (context, audioState) {
                      // Use highlightedAyahNumber from MushafTextState for verse highlight
                      final currentAyahNumber =
                          audioState.currentSurahNumber == widget.surahNumber
                          ? state.highlightedAyahNumber
                          : null;

                      return ListView.separated(
                        controller: widget.scrollController,
                        padding: const EdgeInsets.all(20),
                        itemCount: surah.ayahs.length + 1, // +1 for Footer
                        separatorBuilder: (_, __) => const SizedBox(height: FurqanSpace.lg),
                        itemBuilder: (context, index) {
                          if (index == surah.ayahs.length) {
                            return const SizedBox(height: 80); // Bottom padding
                          }

                          final ayah = surah.ayahs[index];
                          // Ensure key exists
                          _ayahKeys.putIfAbsent(
                            ayah.ayahNumber,
                            () => GlobalKey(),
                          );

                          final isPlaying =
                              ayah.ayahNumber == currentAyahNumber;
                          final isSelected =
                              ayah.ayahNumber == state.selectedAyah?.ayahNumber;
                          final isLocalPlaying =
                              _currentlyPlayingAyah == ayah.ayahNumber;

                          return _buildAyahCard(
                            key: _ayahKeys[ayah.ayahNumber],
                            ayah: ayah,
                            isDark: isDark,
                            isArabic: context.locale.languageCode == 'ar',
                            isPlaying: isPlaying || isLocalPlaying,
                            isSelected: isSelected,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAyahCard({
    required Key? key,
    required MushafTextAyah ayah,
    required bool isDark,
    required bool isArabic,
    required bool isPlaying,
    required bool isSelected,
  }) {
    return GestureDetector(
      key: key,
      onTap: () => _showAyahActionsSheet(ayah),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(FurqanSpace.lg),
        decoration: BoxDecoration(
          color: isPlaying
              ? FurqanColors.emerald.withValues(alpha: 0.1)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03)),
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          border: Border.all(
            color: isPlaying
                ? FurqanColors.emerald.withValues(alpha: 0.3)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Ayah Number & Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isPlaying
                        ? FurqanColors.emerald
                        : (isDark ? Colors.white10 : Colors.black12),
                    borderRadius: BorderRadius.circular(FurqanRadius.md),
                  ),
                  child: Text(
                    '${ayah.ayahNumber}',
                    style: TextStyle(
                      color: isPlaying
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black54),
                      fontWeight: FontWeight.bold,
                      fontSize: FurqanType.caption,
                    ),
                  ),
                ),
                Icon(
                  Icons.more_horiz_rounded,
                  color: isDark ? Colors.white24 : Colors.black26,
                ),
              ],
            ),
            const SizedBox(height: FurqanSpace.md),
            // Arabic Text
            Text(
              ayah.arabicText,
              textAlign: TextAlign.justify,
              textDirection: ui.TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 24,
                height: 2.0,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: FurqanSpace.md),
            // Translation
            Text(
              ayah.translationText,
              textAlign: TextAlign.left,
              textDirection: ui.TextDirection.ltr,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAyahActionsSheet(MushafTextAyah ayah) {
    context.read<MushafTextCubit>().selectAyah(ayah);
    VerseActions(context, ayah: ayah).show(
      ayah.surahNumber,
      ayah.ayahNumber,
      onListen: () => listenToVerse(ayah.surahNumber, ayah.ayahNumber),
    );
  }
}
