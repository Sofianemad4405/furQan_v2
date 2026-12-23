import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:gap/gap.dart';
import '../../domain/models/tafsir_models.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

class TafsirListenPage extends StatefulWidget {
  final TafsirAudio audio;
  final String surahName;
  final String surahNameArabic;
  final int surahNumber;

  const TafsirListenPage({
    super.key,
    required this.audio,
    required this.surahName,
    required this.surahNameArabic,
    this.surahNumber = 0,
  });

  @override
  State<TafsirListenPage> createState() => _TafsirListenPageState();
}

class _TafsirListenPageState extends State<TafsirListenPage> {
  AudioCubit get _audioCubit => context.read<AudioCubit>();

  // Local state for seeking to prevent BlocBuilder from fighting user interaction
  bool _isSeeking = false;
  Duration _seekingPosition = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      // Check if this exact tafsir audio is already playing
      final currentState = _audioCubit.state;
      final isAlreadyPlaying =
          currentState.hasAudio &&
          currentState.audioType == AudioType.tafsir &&
          currentState.audioUrl == widget.audio.url &&
          currentState.tafsirTitle == widget.audio.name;

      // Only reload audio if it's not already playing
      if (!isAlreadyPlaying) {
        // DON'T reset state - just load the new audio
        // resetState() causes loading state to show incorrectly
        await _audioCubit.loadTafsir(
          audioUrl: widget.audio.url,
          title: widget.audio.name,
          surahNumber: widget.surahNumber,
          surahName: widget.surahName,
          surahNameArabic: widget.surahNameArabic,
          autoPlay: true,
        );
      }
      // If already playing, do nothing - just show the current state
    } catch (e) {
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(context, 'Error loading audio: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: isLandscape
                ? _buildLandscapeLayout(isDark)
                : _buildPortraitLayout(isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout(bool isDark) {
    return Column(
      children: [
        _buildHeader(context, isDark),
        const Spacer(),
        _buildPlayerCard(isDark),
        const Spacer(flex: 2),
      ],
    );
  }

  Widget _buildLandscapeLayout(bool isDark) {
    return Row(
      children: [
        // Left side - Surah info and artwork
        Expanded(
          flex: 2,
          child: Padding(
            padding: const EdgeInsets.all(FurqanSpace.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildCompactHeader(context, isDark),
                const Spacer(),
                // Compact artwork
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: FurqanColors.emerald.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: FurqanColors.emerald.withValues(alpha: 0.2),
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.headphones_outlined,
                    size: 40,
                    color: FurqanColors.emerald,
                  ),
                ),
                const Gap(FurqanSpace.lg),
                Text(
                  widget.audio.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(FurqanSpace.xs),
                Text(
                  widget.surahNameArabic,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 14,
                    color: FurqanColors.emerald,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
        // Right side - Controls
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(FurqanSpace.lg),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildProgressBar(isDark),
                const Gap(FurqanSpace.xl),
                _buildControls(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCompactHeader(BuildContext context, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.expand_more_rounded,
            color: isDark ? Colors.white : Colors.black,
            size: 24,
          ),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        ),
        const SizedBox(width: FurqanSpace.sm),
        Text(
          'tafsir_playing'.tr(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.expand_more_rounded,
              color: isDark ? Colors.white : Colors.black,
              size: 32,
            ),
          ),
          Column(
            children: [
              Text(
                'tafsir_playing'.tr(),
                style: TextStyle(
                  fontSize: FurqanType.caption,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white54 : Colors.black54,
                  letterSpacing: 1.2,
                ),
              ),
              Text(
                widget.surahName,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildPlayerCard(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      decoration: BoxDecoration(
        color: isDark
            ? FurqanColors.night.withValues(alpha: 0.7)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Icon/Artwork placeholder
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: FurqanColors.emerald.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: FurqanColors.emerald.withValues(alpha: 0.2),
                width: 4,
              ),
            ),
            child: const Icon(
              Icons.headphones_outlined,
              size: 60,
              color: FurqanColors.emerald,
            ),
          ),
          const Gap(FurqanSpace.xxl),
          Text(
            widget.audio.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const Gap(FurqanSpace.sm),
          Text(
            widget.surahNameArabic,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 18,
              color: FurqanColors.emerald,
            ),
          ),
          const Gap(40),
          _buildProgressBar(isDark),
          const Gap(FurqanSpace.xxl),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildProgressBar(bool isDark) {
    return BlocBuilder<AudioCubit, AudioState>(
      builder: (context, state) {
        // Use local seeking position if user is dragging, otherwise use actual position
        final displayPosition = _isSeeking ? _seekingPosition : state.position;

        return ProgressBar(
          progress: displayPosition,
          total: state.duration ?? Duration.zero,
          onSeek: (duration) {
            // This is called when user releases - perform the actual seek
            _audioCubit.seek(duration);
            // Reset seeking state immediately after seeking
            setState(() => _isSeeking = false);
          },
          onDragStart: (details) {
            // Start tracking seeking to prevent position updates
            setState(() {
              _isSeeking = true;
              _seekingPosition = details.timeStamp;
            });
          },
          onDragUpdate: (details) {
            // Update local position while dragging for smooth UI
            setState(() {
              _seekingPosition = details.timeStamp;
            });
          },
          barHeight: 5,
          baseBarColor: isDark ? Colors.white10 : Colors.black12,
          progressBarColor: FurqanColors.emerald,
          bufferedBarColor: FurqanColors.emerald.withValues(alpha: 0.2),
          thumbColor: FurqanColors.emerald,
          thumbRadius: 8,
          timeLabelTextStyle: TextStyle(
            color: isDark ? Colors.white54 : Colors.black54,
            fontSize: FurqanType.caption,
          ),
        );
      },
    );
  }

  Widget _buildControls() {
    return BlocBuilder<AudioCubit, AudioState>(
      builder: (context, state) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: () => _audioCubit.seekForward(10),
              icon: const Icon(Icons.forward_10_rounded),
              iconSize: 32,
            ),
            const Gap(FurqanSpace.xl),
            if (state.isLoading)
              Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(20),
                child: const CircularProgressIndicator(
                  color: FurqanColors.emerald,
                  strokeWidth: 3,
                ),
              )
            else if (!state.isPlaying)
              IconButton(
                onPressed: _audioCubit.play,
                icon: const Icon(Icons.play_circle_fill_rounded),
                iconSize: 80,
                color: FurqanColors.emerald,
                padding: EdgeInsets.zero,
              )
            else
              IconButton(
                onPressed: _audioCubit.pause,
                icon: const Icon(Icons.pause_circle_filled_rounded),
                iconSize: 80,
                color: FurqanColors.emerald,
                padding: EdgeInsets.zero,
              ),
            const Gap(FurqanSpace.xl),
            IconButton(
              onPressed: () => _audioCubit.seekBackward(10),
              icon: const Icon(Icons.replay_10_rounded),
              iconSize: 32,
            ),
          ],
        );
      },
    );
  }
}
