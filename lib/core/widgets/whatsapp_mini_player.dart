import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/features/listening/presentation/screens/listening_session.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/tafsir/presentation/screens/tafsir_listen_page.dart';
import 'package:furqan/features/tafsir/domain/models/tafsir_models.dart';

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
        // Animated size transition for smooth show/hide
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          height: state.hasAudio ? playerHeight : 0,
          child: state.hasAudio
              ? _buildPlayer(context, state)
              : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildPlayer(BuildContext context, AudioState state) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        if (state.audioType == AudioType.quran) {
          _navigateToListeningSession(context, state);
        } else if (state.audioType == AudioType.tafsir) {
          _navigateToTafsirPage(context, state);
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
            // Progress bar at top (thin line like WhatsApp)
            LinearProgressIndicator(
              value: state.duration != null && state.duration!.inSeconds > 0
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
                    // Close button (X) on the left - like WhatsApp
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        debugPrint('🛑 Close button tapped');
                        context.read<AudioCubit>().stop();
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

                    // Surah number badge (circular)
                    Container(
                      width: 32,
                      height: 32,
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
                          '${state.currentSurahNumber}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    // Center content: Surah name & Reciter
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min, // Fix RenderFlex
                          children: [
                            Text(
                              state.currentSurahNameArabic.isNotEmpty
                                  ? state.currentSurahNameArabic
                                  : state.currentSurahName,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 1),
                            Text(
                              state.reciterName.isNotEmpty
                                  ? state.reciterName
                                  : 'Unknown Reciter',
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
                    ),

                    // Play/Pause button on the right
                    if (state.isLoading)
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
                        icon: state.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        onTap: () =>
                            context.read<AudioCubit>().togglePlayPause(),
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
    AudioState state,
  ) async {
    // Fetch surah metadata to get revelationPlace and totalAyahs
    String revelationPlace = '';
    int totalAyahs = 0;

    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();

      if (state.currentSurahNumber > 0 &&
          state.currentSurahNumber <= surahs.length) {
        final surahMeta = surahs[state.currentSurahNumber - 1];
        revelationPlace = surahMeta.place;
        totalAyahs = surahMeta.count;
      }
    } catch (e) {
      debugPrint('Error loading surah metadata: $e');
    }

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => ListeningSessionScreen(
          surahNumber: state.currentSurahNumber,
          surahName: state.currentSurahName,
          surahNameArabic: state.currentSurahNameArabic,
          revelationPlace: revelationPlace,
          totalAyahs: totalAyahs,
          shouldContinueSession:
              true, // Continue playing from where we left off
        ),
      ),
      (route) => route.isFirst,
    );
  }

  void _navigateToTafsirPage(BuildContext context, AudioState state) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => TafsirListenPage(
          audio: TafsirAudio(
            id: 0,
            tafsirId: 0,
            name: state.tafsirTitle ?? '',
            url: state.audioUrl ?? '',
            suraId: state.currentSurahNumber,
          ),
          surahName: state.currentSurahName,
          surahNameArabic: state.currentSurahNameArabic,
          surahNumber: state.currentSurahNumber,
        ),
      ),
      (route) => route.isFirst,
    );
  }
}
