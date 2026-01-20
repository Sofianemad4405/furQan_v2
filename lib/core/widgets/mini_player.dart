import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/dumb/listening/presentation/screens/listening_session.dart';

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
          onTap: () => _navigateToListeningSession(context, state),
          child: Container(
            margin: EdgeInsets.only(
              left: 8,
              right: 8,
              bottom: bottomPadding,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Progress bar at top
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: LinearProgressIndicator(
                    value: state.duration != null && state.duration!.inSeconds > 0
                        ? state.position.inSeconds / state.duration!.inSeconds
                        : 0,
                    minHeight: 3,
                    backgroundColor: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                    valueColor: AlwaysStoppedAnimation(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                
                // Main content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      // Surah number badge
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).colorScheme.primary,
                              Theme.of(context).colorScheme.primary.withValues(alpha: 0.8),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '${state.currentSurahNumber}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // Surah info
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              state.currentSurahNameArabic.isNotEmpty 
                                  ? state.currentSurahNameArabic 
                                  : state.currentSurahName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              state.reciterName.isNotEmpty 
                                  ? state.reciterName 
                                  : 'Unknown Reciter',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      
                      // Controls
                      if (state.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      else ...[
                        // Play/Pause button
                        Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => context.read<AudioCubit>().togglePlayPause(),
                            borderRadius: BorderRadius.circular(24),
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 8),
                        
                        // Close button
                        IconButton(
                          onPressed: () => context.read<AudioCubit>().stop(),
                          icon: Icon(
                            Icons.close_rounded,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                          iconSize: 22,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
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
  void _navigateToListeningSession(BuildContext context, AudioState state) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ListeningSessionScreen(
          surahNumber: state.currentSurahNumber,
          surahName: state.currentSurahName,
          surahNameArabic: state.currentSurahNameArabic,
          revelationPlace: '', // Will be loaded in the screen
          totalAyahs: 0, // Will be loaded in the screen
        ),
      ),
    );
  }
}
