import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/cubit/azkar_state.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/widgets/azkar_theme.dart';

/// Screen displaying all azkar categories in a grid layout
class AzkarCategoriesScreen extends StatefulWidget {
  final Function(AzkarCategoryEntity) onSelect;
  final VoidCallback? onBack;

  const AzkarCategoriesScreen({super.key, required this.onSelect, this.onBack});

  @override
  State<AzkarCategoriesScreen> createState() => _AzkarCategoriesScreenState();
}

class _AzkarCategoriesScreenState extends State<AzkarCategoriesScreen> {
  bool _isLoaded = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  int? _playingIndex;
  bool _isPlaying = false;
  double _playProgress = 0.0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isLoaded) {
      _isLoaded = true;
      _loadCategories();
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadCategories() {
    final locale = context.locale.languageCode;
    context.read<AzkarCubit>().loadCategories(locale: locale);
  }

  Future<void> _playAudio(int index, String audioUrl) async {
    debugPrint('🔊 [AzkarCategories] Play button pressed for index: $index');
    debugPrint('🔊 [AzkarCategories] Audio URL: $audioUrl');

    if (audioUrl.isEmpty) {
      debugPrint('❌ [AzkarCategories] Audio URL is empty!');
      return;
    }

    try {
      if (_playingIndex == index && _isPlaying) {
        debugPrint('⏸️ [AzkarCategories] Pausing audio...');
        await _audioPlayer.pause();
        setState(() => _isPlaying = false);
      } else {
        debugPrint('▶️ [AzkarCategories] Starting audio playback...');
        setState(() {
          _playingIndex = index;
          _isPlaying = true;
          _playProgress = 0.0;
        });

        debugPrint('🔗 [AzkarCategories] Setting URL: $audioUrl');
        await _audioPlayer.setUrl(audioUrl);
        debugPrint('✅ [AzkarCategories] URL set successfully');

        // Listen to position for progress
        _audioPlayer.positionStream.listen((position) {
          final duration = _audioPlayer.duration;
          if (duration != null && duration.inMilliseconds > 0) {
            if (mounted) {
              setState(() {
                _playProgress =
                    (position.inMilliseconds / duration.inMilliseconds).clamp(
                      0.0,
                      1.0,
                    );
              });
            }
          }
        });

        await _audioPlayer.play();
        debugPrint('✅ [AzkarCategories] Play started');

        _audioPlayer.playerStateStream.listen((state) {
          debugPrint(
            '🎵 [AzkarCategories] Player state: ${state.processingState}',
          );
          if (state.processingState == ProcessingState.completed) {
            if (mounted) {
              setState(() {
                _isPlaying = false;
                _playingIndex = null;
                _playProgress = 0.0;
              });
            }
          }
        });
      }
    } catch (e, stackTrace) {
      debugPrint('❌ [AzkarCategories] Error playing audio: $e');
      debugPrint('❌ [AzkarCategories] Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _playingIndex = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Column(
        children: [
          _buildHeader(context, isDark),
          _buildSearchBar(isDark),
          Expanded(
            child: BlocBuilder<AzkarCubit, AzkarState>(
              builder: (context, state) {
                if (state is AzkarCategoriesLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AzkarTheme.emerald),
                  );
                }

                if (state is AzkarCategoriesLoaded) {
                  final filteredCategories = _filterCategories(
                    state.categories,
                  );
                  if (filteredCategories.isEmpty) {
                    return _buildEmptySearchState(isDark);
                  }
                  return _buildCategoriesGrid(filteredCategories);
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
    );
  }

  List<AzkarCategoryEntity> _filterCategories(
    List<AzkarCategoryEntity> categories,
  ) {
    if (_searchQuery.isEmpty) return categories;
    return categories.where((cat) {
      return cat.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          if (widget.onBack != null) ...[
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
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'azkar_title'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'azkar_source'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: 12,
                    color: AzkarTheme.textSec,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        child: TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value),
          style: AzkarTheme.mainFont.copyWith(
            color: isDark ? Colors.white : Colors.black87,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: 'azkar_search'.tr(),
            hintStyle: AzkarTheme.mainFont.copyWith(
              color: AzkarTheme.textSec,
              fontSize: 14,
            ),
            prefixIcon: Icon(Icons.search, color: AzkarTheme.textSec, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    child: Icon(
                      Icons.close,
                      color: AzkarTheme.textSec,
                      size: 18,
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearchState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 64,
            color: AzkarTheme.textSec.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'azkar_no_results'.tr(),
            style: AzkarTheme.mainFont.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'azkar_try_different_search'.tr(),
            style: AzkarTheme.mainFont.copyWith(
              fontSize: 14,
              color: AzkarTheme.textSec,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid(List<AzkarCategoryEntity> categories) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.0,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        // Get icon, emoji, gradient based on category title
        final gradient = AzkarTheme.getGradientForCategory(category.title);
        final emoji = AzkarTheme.getEmojiForCategory(category.title);
        final icon = AzkarTheme.getIconForCategory(category.title);
        final isCurrentlyPlaying = _playingIndex == index && _isPlaying;

        debugPrint(
          '📦 [AzkarCategories] Category ${category.title} audioUrl: ${category.audioUrl}',
        );

        return _CategoryCard(
          category: category,
          gradient: gradient,
          emoji: emoji,
          icon: icon,
          isPlaying: isCurrentlyPlaying,
          playProgress: isCurrentlyPlaying ? _playProgress : 0.0,
          onTap: () => widget.onSelect(category),
          onPlayTap: () {
            debugPrint(
              '🎯 [AzkarCategories] onPlayTap called for: ${category.title}',
            );
            _playAudio(index, category.audioUrl);
          },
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
            'azkar_error_loading'.tr(),
            style: AzkarTheme.mainFont.copyWith(
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AzkarTheme.mainFont.copyWith(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadCategories,
            style: ElevatedButton.styleFrom(
              backgroundColor: AzkarTheme.emerald,
            ),
            child: Text('common_retry'.tr()),
          ),
        ],
      ),
    );
  }
}

/// Individual category card widget
class _CategoryCard extends StatelessWidget {
  final AzkarCategoryEntity category;
  final List<Color> gradient;
  final String emoji;
  final IconData icon;
  final bool isPlaying;
  final double playProgress;
  final VoidCallback onTap;
  final VoidCallback onPlayTap;

  const _CategoryCard({
    required this.category,
    required this.gradient,
    required this.emoji,
    required this.icon,
    required this.isPlaying,
    required this.playProgress,
    required this.onTap,
    required this.onPlayTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Large background icon with low opacity
            Positioned(
              top: -20,
              right: -20,
              child: Icon(
                icon,
                size: 100,
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: emoji and play button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            emoji,
                            style: const TextStyle(fontSize: 20),
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onPlayTap,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: isPlaying
                                ? AzkarTheme.emerald
                                : Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isPlaying ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(),

                  // Title
                  Text(
                    category.title,
                    style: AzkarTheme.mainFont.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 8),

                  // Status text with real progress
                  Row(
                    children: [
                      // Item count indicator
                      if (category.itemCount > 0) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.format_list_bulleted_rounded,
                                size: 12,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${category.itemCount}',
                                style: AzkarTheme.mainFont.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withValues(alpha: 0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                      ],
                      if (isPlaying) ...[
                        Expanded(
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: playProgress,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        isPlaying ? 'azkar_playing'.tr() : 'azkar_listen'.tr(),
                        style: AzkarTheme.mainFont.copyWith(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
