import 'package:audio_video_progress_bar/audio_video_progress_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:gap/gap.dart';
import 'package:just_audio/just_audio.dart';
import '../../domain/models/tafsir_models.dart';

class TafsirListenPage extends StatefulWidget {
  final TafsirAudio audio;
  final String surahName;
  final String surahNameArabic;

  const TafsirListenPage({
    super.key,
    required this.audio,
    required this.surahName,
    required this.surahNameArabic,
  });

  @override
  State<TafsirListenPage> createState() => _TafsirListenPageState();
}

class _TafsirListenPageState extends State<TafsirListenPage> {
  final AudioPlayer _player = AudioPlayer();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      await _player.setUrl(widget.audio.url);
      if (mounted) {
        setState(() => _isLoading = false);
        _player.play();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading audio: $e')));
      }
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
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
    return StreamBuilder<Duration>(
      stream: _player.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        return StreamBuilder<Duration?>(
          stream: _player.durationStream,
          builder: (context, snapshot) {
            final duration = snapshot.data ?? Duration.zero;
            return ProgressBar(
              progress: position,
              total: duration,
              buffered: _player.bufferedPosition,
              onSeek: (duration) {
                _player.seek(duration);
              },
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
      },
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () =>
              _player.seek(_player.position - const Duration(seconds: 10)),
          icon: const Icon(Icons.replay_10_rounded),
          iconSize: 32,
        ),
        const Gap(24),
        StreamBuilder<PlayerState>(
          stream: _player.playerStateStream,
          builder: (context, snapshot) {
            final playerState = snapshot.data;
            final processingState = playerState?.processingState;
            final playing = playerState?.playing;

            if (_isLoading ||
                processingState == ProcessingState.loading ||
                processingState == ProcessingState.buffering) {
              return Container(
                width: 80,
                height: 80,
                padding: const EdgeInsets.all(20),
                child: const CircularProgressIndicator(
                  color: Color(0xFF059669),
                  strokeWidth: 3,
                ),
              );
            } else if (playing != true) {
              return IconButton(
                onPressed: _player.play,
                icon: const Icon(Icons.play_circle_fill_rounded),
                iconSize: 80,
                color: const Color(0xFF059669),
                padding: EdgeInsets.zero,
              );
            } else if (processingState != ProcessingState.completed) {
              return IconButton(
                onPressed: _player.pause,
                icon: const Icon(Icons.pause_circle_filled_rounded),
                iconSize: 80,
                color: const Color(0xFF059669),
                padding: EdgeInsets.zero,
              );
            } else {
              return IconButton(
                onPressed: () => _player.seek(Duration.zero),
                icon: const Icon(Icons.replay_circle_filled_rounded),
                iconSize: 80,
                color: const Color(0xFF059669),
                padding: EdgeInsets.zero,
              );
            }
          },
        ),
        const Gap(24),
        IconButton(
          onPressed: () =>
              _player.seek(_player.position + const Duration(seconds: 10)),
          icon: const Icon(Icons.forward_10_rounded),
          iconSize: 32,
        ),
      ],
    );
  }
}
