import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/features/listening/presentation/screens/listening_session.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';

/// A WhatsApp-style mini player that appears ABOVE the app content
///
/// This is NOT an overlay. It's part of the layout flow.
/// When visible, it pushes content down. When hidden, space collapses.
///
/// **Location:** `/lib/core/widgets/whatsapp_mini_player.dart`
/// **Used in:** `/lib/app/root_page.dart` (as part of Column layout)
class WhatsAppMiniPlayer extends StatelessWidget {
  const WhatsAppMiniPlayer({super.key});

  /// Height of the mini player when visible
  static const double playerHeight = 52.0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioCubit, AudioState>(
      builder: (context, state) {
        // Decide if we should show the player
        // Show if playing Quran OR if we have a last played Quran session to resume
        final isPlayingSurah =
            state.hasAudio && state.audioType == AudioType.quran;
        final hasLastSurah = state.lastPlayedSurahNumber != null;

        // Show if currently playing Surah OR if we have a last Surah (even if Azkar is playing)
        // User request: "stop the surah but keep it on the home page" even if Azkar plays
        final shouldShow = isPlayingSurah || hasLastSurah;

        // Animated size transition for smooth show/hide
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          height: shouldShow ? playerHeight : 0,
          child: shouldShow
              ? _buildPlayer(context, state)
              : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildPlayer(BuildContext context, AudioState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    // Determine what to display (Current Surah or Last Played Surah)
    final isPlayingSurah = state.hasAudio && state.audioType == AudioType.quran;

    // Fallback to last played if not currently playing Surah
    final displaySurahNumber = isPlayingSurah
        ? state.currentSurahNumber
        : (state.lastPlayedSurahNumber ?? 0);

    final displaySurahName = isPlayingSurah
        ? (state.currentSurahNameArabic.isNotEmpty
              ? state.currentSurahNameArabic
              : state.currentSurahName)
        : (state.lastPlayedSurahNameArabic ?? state.lastPlayedSurahName ?? '');

    final displayReciterName = isPlayingSurah
        ? state.reciterName
        : (state.lastReciterName ?? 'Unknown Reciter');

    // If showing last surah while Azkar is playing, show as Paused in UI
    final isPlaying = isPlayingSurah && state.isPlaying;

    return GestureDetector(
      onTap: () {
        if (isPlayingSurah) {
          _navigateToListeningSession(context, state.currentSurahNumber);
        } else if (state.lastPlayedSurahNumber != null) {
          // Navigate to last played session
          _navigateToListeningSession(context, state.lastPlayedSurahNumber!);
        }
      },
      child: Container(
        height: playerHeight,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          border: Border(
            bottom: BorderSide(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.shade200,
              width: 0.5,
            ),
          ),
        ),
        child: Column(
          children: [
            // Progress bar at top
            // Only show progress if currently playing Quran, otherwise 0/indeterminate
            LinearProgressIndicator(
              value:
                  isPlayingSurah &&
                      state.duration != null &&
                      state.duration!.inSeconds > 0
                  ? state.position.inSeconds / state.duration!.inSeconds
                  : 0,
              minHeight: 2,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(primaryColor),
            ),

            // Main content row
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    // Close button (X)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        debugPrint('🛑 Close button tapped');
                        context.read<AudioCubit>().dismiss();
                      },
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: const BoxDecoration(shape: BoxShape.circle),
                        child: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.6)
                              : Colors.grey.shade600,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Surah number badge
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            primaryColor,
                            primaryColor.withValues(alpha: 0.8),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$displaySurahNumber',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Surah info
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            displaySurahName,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            displayReciterName,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.6)
                                  : Colors.grey.shade600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    // Play/Pause button
                    if (state.isLoading && isPlayingSurah)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(primaryColor),
                          ),
                        ),
                      )
                    else
                      _buildIconButton(
                        context,
                        icon: isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        onTap: () {
                          if (isPlayingSurah) {
                            context.read<AudioCubit>().togglePlayPause();
                          } else {
                            // Resume last played surah
                            if (state.lastAudioUrl != null) {
                              final isLocal =
                                  state.lastAudioUrl!.startsWith('/') ||
                                  state.lastAudioUrl!.startsWith('file://');
                              context.read<AudioCubit>().loadSurah(
                                audioUrl: state.lastAudioUrl!,
                                surahNumber: state.lastPlayedSurahNumber!,
                                surahName: state.lastPlayedSurahName!,
                                surahNameArabic:
                                    state.lastPlayedSurahNameArabic!,
                                reciterName: state.lastReciterName!,
                                moshafServer: state.lastMoshafServer,
                                reciterId: state.lastReciterId,
                                moshafId: state.lastMoshafId,
                                autoPlay: true,
                                isLocalFile: isLocal,
                              );
                            }
                          }
                        },
                        size: 28,
                        color: primaryColor,
                        backgroundColor: primaryColor.withValues(alpha: 0.1),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onTap,
    required double size,
    required Color color,
    Color? backgroundColor,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: size, color: color),
        ),
      ),
    );
  }

  void _navigateToListeningSession(
    BuildContext context,
    int surahNumber,
  ) async {
    // Fetch surah metadata to get revelationPlace and totalAyahs
    String revelationPlace = '';
    int totalAyahs = 0;
    String surahName = '';
    String surahNameArabic = '';

    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();

      if (surahNumber > 0 && surahNumber <= surahs.length) {
        final surahMeta = surahs[surahNumber - 1];
        revelationPlace = surahMeta.place;
        totalAyahs = surahMeta.count;
        surahName = surahMeta.title;
        surahNameArabic = surahMeta.titleAr;
      }
    } catch (e) {
      debugPrint('Error loading surah metadata: $e');
    }

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => ListeningSessionScreen(
          surahNumber: surahNumber,
          surahName: surahName,
          surahNameArabic: surahNameArabic,
          revelationPlace: revelationPlace,
          totalAyahs: totalAyahs,
          shouldContinueSession: true,
        ),
      ),
      (route) => route.isFirst,
    );
  }
}
