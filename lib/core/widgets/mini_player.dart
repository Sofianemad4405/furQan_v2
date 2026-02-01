import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/features/listening/presentation/screens/listening_session.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/tafsir/presentation/screens/tafsir_listen_page.dart';
import 'package:furqan/features/tafsir/domain/models/tafsir_models.dart';

/// A persistent mini-player that shows at the bottom of the app when audio is playing
///
/// **Location:** `/lib/core/widgets/mini_player.dart`
/// **Used in:** `/lib/app/root_page.dart` (inside body Stack)
class MiniPlayer extends StatelessWidget {
  final double bottomPadding;

  const MiniPlayer({super.key, this.bottomPadding = 100});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioCubit, AudioState>(
      builder: (context, state) {
        // Don't show if no audio is loaded
        if (!state.hasAudio) {
          return const SizedBox.shrink();
        }

        return GestureDetector(
          onTap: () {
            if (state.audioType == AudioType.quran) {
              _navigateToListeningSession(context, state);
            } else if (state.audioType == AudioType.tafsir) {
              _navigateToTafsirPage(context, state);
            }
          },
          child: Container(
            margin: EdgeInsets.only(left: 12, right: 12, bottom: bottomPadding),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Progress bar at top (thinner)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: LinearProgressIndicator(
                    value:
                        state.duration != null && state.duration!.inSeconds > 0
                        ? state.position.inSeconds / state.duration!.inSeconds
                        : 0,
                    minHeight: 2,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.outline.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),

                // Main content (more compact)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      // Surah number badge (smaller)
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: state.audioType == AudioType.adhkar
                              ? const Icon(
                                  Icons.spa_rounded,
                                  color: Colors.white,
                                  size: 20,
                                )
                              : Text(
                                  '${state.currentSurahNumber}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Surah info (compact)
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.audioType == AudioType.adhkar
                                  ? (state.adhkarTitle ?? '')
                                  : (state.currentSurahNameArabic.isNotEmpty
                                        ? state.currentSurahNameArabic
                                        : state.currentSurahName),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              state.audioType == AudioType.adhkar
                                  ? (state.adhkarCategory ?? '')
                                  : (state.reciterName.isNotEmpty
                                        ? state.reciterName
                                        : 'Unknown Reciter'),
                              style: TextStyle(
                                fontSize: 11,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // Controls (smaller)
                      if (state.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(6),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else ...[
                        // Play/Pause button (smaller)
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () =>
                                context.read<AudioCubit>().togglePlayPause(),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                state.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                        ),

                        // Close button (smaller)
                        IconButton(
                          onPressed: () => context.read<AudioCubit>().stop(),
                          icon: Icon(
                            Icons.close_rounded,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurface.withValues(alpha: 0.5),
                            size: 18,
                          ),
                          padding: EdgeInsets.zero,
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Navigate to the listening session with current audio data
  void _navigateToListeningSession(BuildContext context, AudioState state) async {
    // Fetch surah metadata to get revelationPlace and totalAyahs
    String revelationPlace = '';
    int totalAyahs = 0;
    
    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      
      if (state.currentSurahNumber > 0 && state.currentSurahNumber <= surahs.length) {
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
        ),
      ),
      (route) => route.isFirst,
    );
  }

  /// Navigate to the tafsir listen page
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
