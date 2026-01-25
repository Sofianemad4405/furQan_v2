import 'dart:ui' as ui;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_state.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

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
    final responsive = Responsive(context);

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
              _buildHeader(context, isDark, responsive),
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
                      return _buildAzkarList(state.items, responsive);
                    }

                    if (state is AzkarError) {
                      return _buildErrorWidget(state.message, responsive);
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

  Widget _buildHeader(
    BuildContext context,
    bool isDark,
    Responsive responsive,
  ) {
    final isLandscape = responsive.isLandscape;
    final padding = isLandscape ? 12.0 : responsive.sp(16);
    final horizontalPadding = isLandscape ? 16.0 : responsive.sp(20);
    final backButtonSize = isLandscape ? 32.0 : responsive.sp(40);
    final iconSize = isLandscape ? 16.0 : responsive.iconSize(20);
    final fontSize = isLandscape ? 14.0 : responsive.fontSize(18);
    final borderRadius = isLandscape ? 8.0 : responsive.radius(12);

    return Container(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        padding,
        horizontalPadding,
        padding,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: widget.onBack,
            child: Container(
              width: backButtonSize,
              height: backButtonSize,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: Icon(
                Icons.arrow_back,
                color: isDark ? Colors.white : Colors.black87,
                size: iconSize,
              ),
            ),
          ),
          SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
          Expanded(
            child: Text(
              widget.category.title,
              style: AzkarTheme.mainFont.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: isLandscape ? 44 : responsive.sp(56)),
        ],
      ),
    );
  }

  Widget _buildAzkarList(List<ZikrItemEntity> items, Responsive responsive) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(16),
        0,
        responsive.sp(16),
        responsive.sp(100),
      ),
      itemCount: items.length,
      separatorBuilder: (_, __) => SizedBox(height: responsive.sp(12)),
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
          responsive: responsive,
        );
      },
    );
  }

  Widget _buildErrorWidget(String message, Responsive responsive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: responsive.iconSize(48),
            color: Colors.red,
          ),
          SizedBox(height: responsive.sp(16)),
          Text(
            "Error loading azkar",
            style: TextStyle(
              fontSize: responsive.fontSize(16),
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          SizedBox(height: responsive.sp(8)),
          Text(
            message,
            style: TextStyle(
              fontSize: responsive.fontSize(12),
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: responsive.sp(16)),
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
  final Responsive responsive;

  const _ZikrCard({
    required this.zikr,
    required this.audioUrl,
    required this.gradient,
    required this.onTap,
    required this.responsive,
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
  late final String _playerId;

  @override
  void initState() {
    super.initState();
    _playerId = 'azkar_list_${widget.zikr.hashCode}';
    GlobalAudioManager().registerPlayer(_audioPlayer, _playerId);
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
    GlobalAudioManager().unregisterPlayer(_playerId);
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
        // Stop all other audio before playing
        await GlobalAudioManager().stopAllExcept(_playerId);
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
    final responsive = widget.responsive;

    return GestureDetector(
      onTap: widget.onTap, // Navigate to counter screen when tapping the card
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AzkarTheme.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(responsive.radius(16)),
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
              padding: EdgeInsets.symmetric(
                horizontal: responsive.sp(16),
                vertical: responsive.sp(12),
              ),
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
                        fontSize: responsive.fontSize(11),
                        fontWeight: FontWeight.w600,
                        color: AzkarTheme.emerald,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  // Count badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.sp(10),
                      vertical: responsive.sp(4),
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(
                        responsive.radius(12),
                      ),
                    ),
                    child: Text(
                      "x${widget.zikr.repeatCount}",
                      style: TextStyle(
                        fontSize: responsive.fontSize(12),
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
              padding: EdgeInsets.all(responsive.sp(16)),
              child: Text(
                widget.zikr.arabicText,
                style: AzkarTheme.arabicFont.copyWith(
                  fontSize: responsive.fontSize(20),
                  height: 1.8,
                  color: isDark ? Colors.white : Colors.black87,
                ),
                textAlign: TextAlign.right,
                textDirection: ui.TextDirection.rtl,
              ),
            ),

            // Action row
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.sp(16),
                vertical: responsive.sp(12),
              ),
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
                          width: responsive.sp(32),
                          height: responsive.sp(32),
                          decoration: BoxDecoration(
                            color: AzkarTheme.emerald,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: responsive.iconSize(18),
                          ),
                        ),
                        SizedBox(width: responsive.sp(8)),
                        Text(
                          _isPlaying ? "Playing" : "Start",
                          style: TextStyle(
                            fontSize: responsive.fontSize(14),
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Audio progress indicator
                  if (_isPlaying || _position.inMilliseconds > 0) ...[
                    SizedBox(width: responsive.sp(12)),
                    Expanded(
                      child: Container(
                        height: responsive.sp(4),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(
                            responsive.radius(2),
                          ),
                        ),
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: _progress,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AzkarTheme.emerald,
                              borderRadius: BorderRadius.circular(
                                responsive.radius(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: responsive.sp(8)),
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
                            fontSize: responsive.fontSize(10),
                            fontWeight: FontWeight.w600,
                            color: AzkarTheme.textSec,
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(width: responsive.sp(2)),
                        Icon(
                          _showTranslation
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AzkarTheme.textSec,
                          size: responsive.iconSize(16),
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
                padding: EdgeInsets.fromLTRB(
                  responsive.sp(16),
                  0,
                  responsive.sp(16),
                  responsive.sp(16),
                ),
                child: Text(
                  widget.zikr.translatedText,
                  style: TextStyle(
                    fontSize: responsive.fontSize(14),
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
