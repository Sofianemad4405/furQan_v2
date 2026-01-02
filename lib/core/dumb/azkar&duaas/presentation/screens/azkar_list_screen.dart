import 'dart:ui' as ui;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/cubit/azkar_state.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/widgets/azkar_theme.dart';

/// Screen displaying azkar items for a specific category
class AzkarListScreen extends StatefulWidget {
  final AzkarCategoryEntity category;
  final List<Color> gradient;
  final IconData icon;
  final VoidCallback onBack;
  final Function(ZikrItemEntity) onSelect;

  const AzkarListScreen({
    super.key,
    required this.category,
    required this.gradient,
    required this.icon,
    required this.onBack,
    required this.onSelect,
  });

  @override
  State<AzkarListScreen> createState() => _AzkarListScreenState();
}

class _AzkarListScreenState extends State<AzkarListScreen> {
  bool _isLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isLoaded) {
      _isLoaded = true;
      _loadAzkarItems();
    }
  }

  void _loadAzkarItems() {
    final locale = context.locale.languageCode;
    context.read<AzkarCubit>().loadAzkarItems(
      category: widget.category,
      locale: locale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          widget.onBack();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, isDark),
              Expanded(
                child: BlocBuilder<AzkarCubit, AzkarState>(
                  builder: (context, state) {
                    if (state is AzkarItemsLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AzkarTheme.emerald,
                        ),
                      );
                    }

                    if (state is AzkarItemsLoaded) {
                      return _buildAzkarList(state.items);
                    }

                    if (state is AzkarError) {
                      return _buildErrorWidget(state.message);
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black87,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              widget.category.title,
              style: AzkarTheme.mainFont.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 56), // Balance the back button
        ],
      ),
    );
  }

  Widget _buildAzkarList(List<ZikrItemEntity> items) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = items[index];
        // Use the category audio URL since individual items may not have audio
        final audioUrl = item.audioUrl.isNotEmpty
            ? item.audioUrl
            : widget.category.audioUrl;

        return _ZikrCard(
          zikr: item,
          audioUrl: audioUrl,
          gradient: widget.gradient,
          onTap: () => widget.onSelect(item),
        );
      },
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            "Error loading azkar",
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadAzkarItems,
            style: ElevatedButton.styleFrom(
              backgroundColor: AzkarTheme.emerald,
            ),
            child: const Text("Retry"),
          ),
        ],
      ),
    );
  }
}

/// Individual zikr card matching the mockup design
class _ZikrCard extends StatefulWidget {
  final ZikrItemEntity zikr;
  final String audioUrl;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _ZikrCard({
    required this.zikr,
    required this.audioUrl,
    required this.gradient,
    required this.onTap,
  });

  @override
  State<_ZikrCard> createState() => _ZikrCardState();
}

class _ZikrCardState extends State<_ZikrCard> {
  bool _showTranslation = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;

  @override
  void initState() {
    super.initState();
    _initAudioListeners();
  }

  void _initAudioListeners() {
    _positionSubscription = _audioPlayer.positionStream.listen((pos) {
      if (mounted) setState(() => _position = pos);
    });

    _durationSubscription = _audioPlayer.durationStream.listen((dur) {
      if (mounted && dur != null) setState(() => _duration = dur);
    });

    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
          if (state.processingState == ProcessingState.completed) {
            _isPlaying = false;
            _position = Duration.zero;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlay() async {
    debugPrint('🔊 [ZikrCard] Play button pressed');
    debugPrint('🔊 [ZikrCard] Audio URL: ${widget.audioUrl}');

    if (widget.audioUrl.isEmpty) {
      debugPrint('❌ [ZikrCard] Audio URL is empty!');
      return;
    }

    try {
      if (_isPlaying) {
        debugPrint('⏸️ [ZikrCard] Pausing audio...');
        await _audioPlayer.pause();
      } else {
        if (_audioPlayer.processingState == ProcessingState.idle ||
            _audioPlayer.processingState == ProcessingState.completed) {
          debugPrint('🔗 [ZikrCard] Setting URL: ${widget.audioUrl}');
          await _audioPlayer.setUrl(widget.audioUrl);
          debugPrint('✅ [ZikrCard] URL set successfully');
        }
        debugPrint('▶️ [ZikrCard] Starting playback...');
        await _audioPlayer.play();
        debugPrint('✅ [ZikrCard] Play started');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [ZikrCard] Error playing audio: $e');
      debugPrint('❌ [ZikrCard] Stack trace: $stackTrace');
    }
  }

  double get _progress {
    if (_duration.inMilliseconds == 0) return 0;
    return (_position.inMilliseconds / _duration.inMilliseconds).clamp(
      0.0,
      1.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: widget.onTap, // Navigate to counter screen when tapping the card
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AzkarTheme.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title and count
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.05),
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Title
                  Expanded(
                    child: Text(
                      'azkar_recite'.tr(),
                      style: AzkarTheme.mainFont.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AzkarTheme.emerald,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  // Count badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "x${widget.zikr.repeatCount}",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Arabic text
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                widget.zikr.arabicText,
                style: AzkarTheme.arabicFont.copyWith(
                  fontSize: 20,
                  height: 1.8,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                textAlign: TextAlign.right,
                textDirection: ui.TextDirection.rtl,
              ),
            ),

            // Action row
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.05),
                  ),
                ),
              ),
              child: Row(
                children: [
                  // Play button for audio
                  GestureDetector(
                    onTap: _togglePlay,
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AzkarTheme.emerald,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _isPlaying ? "Playing" : "Start",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Audio progress indicator
                  if (_isPlaying || _position.inMilliseconds > 0) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AzkarTheme.emerald,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ] else
                    const Spacer(),

                  // Toggle translation button
                  GestureDetector(
                    onTap: () =>
                        setState(() => _showTranslation = !_showTranslation),
                    child: Row(
                      children: [
                        Text(
                          _showTranslation ? "HIDE" : "SHOW",
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AzkarTheme.textSec,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          _showTranslation
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AzkarTheme.textSec,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Translation (expandable)
            if (_showTranslation && widget.zikr.translatedText.isNotEmpty)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Text(
                  widget.zikr.translatedText,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : Colors.black54,
                    height: 1.5,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
