import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:gap/gap.dart';
import '../../domain/models/tafsir_models.dart';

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

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      await _audioCubit.loadTafsir(
        audioUrl: widget.audio.url,
        title: widget.audio.name,
        surahNumber: widget.surahNumber,
        surahName: widget.surahName,
        surahNameArabic: widget.surahNameArabic,
        autoPlay: true,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading audio: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, isDark),
                const Spacer(),
                _buildPlayerCard(isDark),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ],
      ),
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
                  fontSize: 12,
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
          const SizedBox(width: 48), // Spacer for balance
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
            ? const Color(0xFF0F172A).withValues(alpha: 0.7)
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
              color: const Color(0xFF059669).withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF059669).withValues(alpha: 0.2),
                width: 4,
              ),
            ),
            child: const Icon(
              Icons.headphones_rounded,
              size: 60,
              color: Color(0xFF059669),
            ),
          ),
          const Gap(32),
          Text(
            widget.audio.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const Gap(8),
          Text(
            widget.surahNameArabic,
            style: const TextStyle(
              fontFamily: 'Amiri',
              fontSize: 18,
              color: Color(0xFF059669),
            ),
          ),
          const Gap(40),
          _buildProgressBar(isDark),
          const Gap(32),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildProgressBar(bool isDark) {
    return BlocBuilder<AudioCubit, AudioState>(
      builder: (context, state) {
        return ProgressBar(
          progress: state.position,
          total: state.duration ?? Duration.zero,
          onSeek: (duration) => _audioCubit.seek(duration),
          barHeight: 5,
          baseBarColor: isDark ? Colors.white10 : Colors.black12,
          progressBarColor: const Color(0xFF059669),
          bufferedBarColor: const Color(0xFF059669).withValues(alpha: 0.2),
          thumbColor: const Color(0xFF059669),
          thumbRadius: 8,
          timeLabelTextStyle: TextStyle(
            color: isDark ? Colors.white54 : Colors.black54,
            fontSize: 12,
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
              onPressed: () => _audioCubit.seekBackward(10),
              icon: const Icon(Icons.replay_10_rounded),
              iconSize: 32,
            ),
            const Gap(24),
            if (state.isLoading)
              Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(20),
                child: const CircularProgressIndicator(
                  color: Color(0xFF059669),
                  strokeWidth: 3,
                ),
              )
            else if (!state.isPlaying)
              IconButton(
                onPressed: _audioCubit.play,
                icon: const Icon(Icons.play_circle_fill_rounded),
                iconSize: 80,
                color: const Color(0xFF059669),
                padding: EdgeInsets.zero,
              )
            else
              IconButton(
                onPressed: _audioCubit.pause,
                icon: const Icon(Icons.pause_circle_filled_rounded),
                iconSize: 80,
                color: const Color(0xFF059669),
                padding: EdgeInsets.zero,
              ),
            const Gap(24),
            IconButton(
              onPressed: () => _audioCubit.seekForward(10),
              icon: const Icon(Icons.forward_10_rounded),
              iconSize: 32,
            ),
          ],
        );
      },
    );
  }
}
