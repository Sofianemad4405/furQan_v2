import 'dart:ui' as ui;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For HapticFeedback
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart'; // For recording progress
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_state.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:confetti/confetti.dart';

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
  int _currentIndex = 0;
  late PageController _pageController;

  // Search state
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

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
          if (_isSearching) {
            setState(() {
              _isSearching = false;
              _searchQuery = '';
              _searchController.clear();
            });
          } else {
            widget.onBack();
          }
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
                      final filteredItems = _getFilteredItems(state.items);

                      if (filteredItems.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: responsive.iconSize(48),
                                color: isDark
                                    ? Colors.white.withOpacity(0.5)
                                    : Colors.black.withOpacity(0.5),
                              ),
                              SizedBox(height: responsive.sp(16)),
                              Text(
                                'azkar_no_results'.tr(),
                                style: TextStyle(
                                  fontSize: responsive.fontSize(16),
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return _buildAzkarStories(
                        filteredItems,
                        responsive,
                        isDark,
                      );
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

  List<ZikrItemEntity> _getFilteredItems(List<ZikrItemEntity> items) {
    if (_searchQuery.isEmpty) return items;
    final query = _searchQuery.toLowerCase();
    return items.where((item) {
      return item.arabicText.contains(query) ||
          item.translatedText.toLowerCase().contains(query);
    }).toList();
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

    if (_isSearching) {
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
              onTap: () {
                setState(() {
                  _isSearching = false;
                  _searchQuery = '';
                  _searchController.clear();
                  // Reset pagination if needed
                  if (_pageController.hasClients) {
                    _pageController.jumpToPage(0);
                  }
                  _currentIndex = 0;
                });
              },
              child: Container(
                width: backButtonSize,
                height: backButtonSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.close_rounded,
                  size: iconSize,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),
            SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
            Expanded(
              child: Container(
                height: backButtonSize,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                      _currentIndex = 0;
                      if (_pageController.hasClients) {
                        _pageController.jumpToPage(0);
                      }
                    });
                  },
                  autofocus: true,
                  style: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: fontSize,
                  ),
                  decoration: InputDecoration(
                    hintText: 'azkar_search'.tr(),
                    hintStyle: TextStyle(
                      color: isDark ? Colors.white54 : Colors.black45,
                      fontSize: fontSize,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical:
                          (backButtonSize - fontSize * 1.5) /
                          2, // Centering text vertically
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: isDark ? Colors.white54 : Colors.black45,
                      size: iconSize,
                    ),
                  ),
                  cursorColor: AzkarTheme.emerald,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        padding,
        horizontalPadding,
        padding,
      ),
      child: Row(
        children: [
          AppBackButton(
            contained: true,
            onPressed: widget.onBack,
            size: iconSize,
            containerSize: backButtonSize,
            containerBorderRadius: borderRadius,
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
          SizedBox(width: isLandscape ? 12 : responsive.sp(16)),
          // Search button
          Container(
            width: backButtonSize,
            height: backButtonSize,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.1)
                    : Colors.black.withValues(alpha: 0.1),
              ),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                Icons.search_rounded,
                size: iconSize,
                color: isDark ? Colors.white : Colors.black87,
              ),
              onPressed: () {
                setState(() {
                  _isSearching = true;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAzkarStories(
    List<ZikrItemEntity> items,
    Responsive responsive,
    bool isDark,
  ) {
    return Column(
      children: [
        // Story progress indicators
        _buildStoryIndicators(items.length, responsive),
        SizedBox(height: responsive.sp(12)),
        // PageView with single card
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: items.length,
            // physics: const NeverScrollableScrollPhysics(), // Disable swipe
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              final item = items[index];
              final audioUrl = item.audioUrl.isNotEmpty
                  ? item.audioUrl
                  : widget.category.audioUrl;

              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: responsive.sp(16)),
                  child: _ZikrCard(
                    key: ValueKey(item.id),
                    zikr: item,
                    audioUrl: audioUrl,
                    gradient: widget.gradient,
                    onTap: () => widget.onSelect(item),
                    responsive: responsive,
                    onCompleted: () => _moveToNext(items.length),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStoryIndicators(int count, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: responsive.sp(16)),
      child: Row(
        children: List.generate(count, (index) {
          final isActive = index == _currentIndex;
          final isPassed = index < _currentIndex;

          return Expanded(
            child: Container(
              height: 3,
              margin: EdgeInsets.symmetric(horizontal: responsive.sp(2)),
              decoration: BoxDecoration(
                color: isPassed
                    ? AzkarTheme.emerald
                    : (isActive
                          ? AzkarTheme.emerald.withValues(alpha: 0.5)
                          : Colors.grey.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  void _moveToNext(int totalCount) {
    if (_currentIndex < totalCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // All azkar completed
      widget.onBack();
    }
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

/// Individual zikr card with INLINE counter - no navigation needed
///
/// UX Improvement: Inline interaction is better because:
/// 1. Users maintain visual context of the zikr they're counting
/// 2. No navigation friction - simple tap to count
/// 3. Audio controls are always visible
/// 4. Completion celebration happens in place
///
/// State Management: All state is local to this widget:
/// - count: persists during the session (reset available)
/// - audio player: independent per card
/// - confetti: triggered on completion
class _ZikrCard extends StatefulWidget {
  final ZikrItemEntity zikr;
  final String audioUrl;
  final List<Color> gradient;
  final VoidCallback onTap; // For future use (e.g., detail view)
  final Responsive responsive;
  final VoidCallback onCompleted; // Called when target is reached

  const _ZikrCard({
    super.key,
    required this.zikr,
    required this.audioUrl,
    required this.gradient,
    required this.onTap,
    required this.responsive,
    required this.onCompleted,
  });

  @override
  State<_ZikrCard> createState() => _ZikrCardState();
}

class _ZikrCardState extends State<_ZikrCard>
    with SingleTickerProviderStateMixin {
  // Counter state
  int _count = 0;
  bool _hasCompletedOnce = false;

  // UI state
  bool _showTranslation = false;

  // Audio state
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration?>? _durationSubscription;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  late final String _playerId;
  // Animation
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _playerId = 'azkar_inline_${widget.zikr.hashCode}';
    GlobalAudioManager().registerPlayer(_audioPlayer, _playerId);
    _initAudioListeners();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut),
    );

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 1),
    );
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
    _scaleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _incrementCount() {
    setState(() => _count++);
    HapticFeedback.lightImpact();

    // Trigger scale animation
    _scaleController.forward().then((_) => _scaleController.reverse());

    // Record progress to database
    context.read<UserProgressCubit>().recordDuasAndAzkar(count: 1);

    // Check if target reached
    if (_count >= widget.zikr.repeatCount && !_hasCompletedOnce) {
      _hasCompletedOnce = true;
      HapticFeedback.heavyImpact();
      _confettiController.play();

      // Auto-advance to next after celebration
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          widget.onCompleted();
        }
      });
    }
  }

  void _resetCount() {
    setState(() {
      _count = 0;
      _hasCompletedOnce = false;
    });
    HapticFeedback.mediumImpact();
  }

  Future<void> _togglePlay() async {
    if (widget.audioUrl.isEmpty) return;

    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        // Stop other audio sources (fire-and-forget)
        GlobalAudioManager().stopAllExcept(_playerId);
        if (_audioPlayer.processingState == ProcessingState.idle ||
            _audioPlayer.processingState == ProcessingState.completed) {
          await _audioPlayer.setUrl(widget.audioUrl);
        }
        await _audioPlayer.play();
      }
    } catch (e) {
      debugPrint('❌ [ZikrCard] Error playing audio: $e');
    }
  }

  Future<void> _seekBackward() async {
    final newPos = _position - const Duration(seconds: 10);
    await _audioPlayer.seek(newPos < Duration.zero ? Duration.zero : newPos);
  }

  Future<void> _seekForward() async {
    final newPos = _position + const Duration(seconds: 10);
    await _audioPlayer.seek(newPos > _duration ? _duration : newPos);
  }

  double get _progress {
    if (_duration.inMilliseconds == 0) return 0;
    return (_position.inMilliseconds / _duration.inMilliseconds).clamp(
      0.0,
      1.0,
    );
  }

  double get _counterProgress {
    if (widget.zikr.repeatCount == 0) return 0;
    return (_count / widget.zikr.repeatCount).clamp(0.0, 1.0);
  }

  bool get _isCompleted => _count >= widget.zikr.repeatCount;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = widget.responsive;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AzkarTheme.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          border: Border.all(
            color: _isCompleted
                ? AzkarTheme.emerald.withValues(alpha: 0.5)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.05)),
            width: _isCompleted ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with progress indicator
              _buildHeader(isDark, responsive),

              // Arabic text - TAP TO COUNT
              _buildCounterArea(isDark, responsive),

              // Audio controls row
              _buildAudioControls(isDark, responsive),

              // Translation (expandable)
              if (_showTranslation && widget.zikr.translatedText.isNotEmpty)
                _buildTranslation(isDark, responsive),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark, Responsive responsive) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(12),
      ),
      decoration: BoxDecoration(
        color: _isCompleted
            ? AzkarTheme.emerald.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(responsive.radius(20)),
        ),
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
          // Progress indicator
          SizedBox(
            width: responsive.sp(42),
            height: responsive.sp(42),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // Inner padding to ensure stroke isn't cut off
                Padding(
                  padding: const EdgeInsets.all(2),
                  child: CircularProgressIndicator(
                    value: _counterProgress,
                    strokeWidth: 3,
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(
                      _isCompleted ? AzkarTheme.emerald : widget.gradient.first,
                    ),
                  ),
                ),
                Text(
                  '$_count',
                  style: TextStyle(
                    fontSize: responsive.fontSize(14),
                    fontWeight: FontWeight.bold,
                    color: _isCompleted
                        ? AzkarTheme.emerald
                        : (isDark ? Colors.white : Colors.black87),
                  ),
                ),
                if (_isCompleted)
                  Positioned(
                    bottom: -1,
                    right: -1,
                    child: Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: isDark ? AzkarTheme.cardDark : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.check_circle,
                        color: AzkarTheme.emerald,
                        size: responsive.iconSize(14),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: responsive.sp(12)),

          // Title and target
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'azkar_tap_to_count'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: responsive.fontSize(11),
                    fontWeight: FontWeight.w600,
                    color: AzkarTheme.emerald,
                    letterSpacing: 0.5,
                  ),
                ),
                SizedBox(height: responsive.sp(2)),
                Text(
                  '${'azkar_target'.tr()}: ${widget.zikr.repeatCount}',
                  style: TextStyle(
                    fontSize: responsive.fontSize(10),
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ],
            ),
          ),

          // Reset button (visible when count > 0)
          if (_count > 0)
            GestureDetector(
              onTap: _resetCount,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.sp(12),
                  vertical: responsive.sp(6),
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(responsive.radius(12)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh,
                      size: responsive.iconSize(14),
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    SizedBox(width: responsive.sp(4)),
                    Text(
                      'azkar_reset'.tr(),
                      style: TextStyle(
                        fontSize: responsive.fontSize(11),
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCounterArea(bool isDark, Responsive responsive) {
    return GestureDetector(
      onTap: _count < widget.zikr.repeatCount ? _incrementCount : null,
      behavior: HitTestBehavior.opaque,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              AzkarTheme.emerald,
              Colors.amber,
              Colors.blue,
              Colors.pink,
            ],
          ),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(responsive.sp(16)),
            child: Column(
              children: [
                // Arabic text
                Text(
                  widget.zikr.arabicText,
                  style: AzkarTheme.arabicFont.copyWith(
                    fontSize: responsive.fontSize(20),
                    height: 1.8,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.right,
                  textDirection: ui.TextDirection.rtl,
                ),
                SizedBox(height: responsive.sp(8)),
                // Subtle hint
                Text(
                  '✨ ${'azkar_tap_anywhere'.tr()}',
                  style: TextStyle(
                    fontSize: responsive.fontSize(11),
                    color: isDark ? Colors.white38 : Colors.black26,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioControls(bool isDark, Responsive responsive) {
    return Container(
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
      child: Column(
        children: [
          // Main controls row
          Row(
            children: [
              // Rewind 10s
              GestureDetector(
                onTap: _seekBackward,
                child: Icon(
                  Icons.replay_10,
                  color: isDark ? Colors.white54 : Colors.black45,
                  size: responsive.iconSize(22),
                ),
              ),
              SizedBox(width: responsive.sp(12)),

              // Play/Pause
              GestureDetector(
                onTap: _togglePlay,
                child: Container(
                  width: responsive.sp(40),
                  height: responsive.sp(40),
                  decoration: const BoxDecoration(
                    color: AzkarTheme.emerald,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: responsive.iconSize(24),
                  ),
                ),
              ),
              SizedBox(width: responsive.sp(12)),

              // Forward 10s
              GestureDetector(
                onTap: _seekForward,
                child: Icon(
                  Icons.forward_10,
                  color: isDark ? Colors.white54 : Colors.black45,
                  size: responsive.iconSize(22),
                ),
              ),

              SizedBox(width: responsive.sp(16)),

              // Progress bar
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: responsive.sp(4),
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
                    if (_duration.inSeconds > 0)
                      Padding(
                        padding: EdgeInsets.only(top: responsive.sp(4)),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(_position),
                              style: TextStyle(
                                fontSize: responsive.fontSize(9),
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                            Text(
                              _formatDuration(_duration),
                              style: TextStyle(
                                fontSize: responsive.fontSize(9),
                                color: isDark ? Colors.white38 : Colors.black38,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              SizedBox(width: responsive.sp(12)),

              // Toggle translation button
              GestureDetector(
                onTap: () =>
                    setState(() => _showTranslation = !_showTranslation),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!_isPlaying) ...[
                      Text(
                        (_showTranslation
                                ? 'azkar_hide_translation'
                                : 'azkar_show_translation')
                            .tr(),
                        style: TextStyle(
                          fontSize: responsive.fontSize(11),
                          color: AzkarTheme.textSec,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: responsive.sp(4)),
                    ],
                    Icon(
                      _showTranslation
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AzkarTheme.textSec,
                      size: responsive.iconSize(24),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTranslation(bool isDark, Responsive responsive) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(16),
        0,
        responsive.sp(16),
        responsive.sp(16),
      ),
      child: Text(
        widget.zikr.translatedText,
        textDirection: ui.TextDirection.ltr,
        style: TextStyle(
          fontSize: responsive.fontSize(14),
          color: isDark ? Colors.white70 : Colors.black54,
          height: 1.5,
        ),
      ),
    );
  }

  String _formatDuration(Duration d) {
    final min = d.inMinutes.toString();
    final sec = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$min:$sec';
  }
}
