import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_state.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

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
      GlobalAudioManager().registerPlayer(_audioPlayer, 'azkar_categories');
    }
  }

  @override
  void dispose() {
    GlobalAudioManager().unregisterPlayer('azkar_categories');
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
        // Stop all other audio sources first (single audio source rule)
        await GlobalAudioManager().stopAllExcept('azkar_categories');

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
    final responsive = Responsive(context);

    return SafeArea(
      child: Column(
        children: [
          _buildHeader(context, isDark, responsive),
          _buildSearchBar(isDark, responsive),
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
                    return _buildEmptySearchState(isDark, responsive);
                  }
                  return _buildCategoriesGrid(filteredCategories, responsive);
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

  Widget _buildHeader(
    BuildContext context,
    bool isDark,
    Responsive responsive,
  ) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(20),
        responsive.sp(16),
        responsive.sp(20),
        responsive.sp(8),
      ),
      child: Row(
        children: [
          if (widget.onBack != null) ...[
            GestureDetector(
              onTap: widget.onBack,
              child: Container(
                width: responsive.sp(40),
                height: responsive.sp(40),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(responsive.radius(12)),
                ),
                child: Icon(
                  Icons.arrow_back,
                  color: isDark ? Colors.white : Colors.black87,
                  size: responsive.iconSize(20),
                ),
              ),
            ),
            SizedBox(width: responsive.sp(16)),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'azkar_title'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: responsive.fontSize(24),
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'azkar_source'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: responsive.fontSize(12),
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

  Widget _buildSearchBar(bool isDark, Responsive responsive) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(20),
        responsive.sp(8),
        responsive.sp(20),
        responsive.sp(16),
      ),
      child: Container(
        height: responsive.sp(48),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(responsive.radius(14)),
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
            fontSize: responsive.fontSize(14),
          ),
          decoration: InputDecoration(
            hintText: 'azkar_search'.tr(),
            hintStyle: AzkarTheme.mainFont.copyWith(
              color: AzkarTheme.textSec,
              fontSize: responsive.fontSize(14),
            ),
            prefixIcon: Icon(
              Icons.search,
              color: AzkarTheme.textSec,
              size: responsive.iconSize(20),
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    child: Icon(
                      Icons.close,
                      color: AzkarTheme.textSec,
                      size: responsive.iconSize(18),
                    ),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(
              horizontal: responsive.sp(16),
              vertical: responsive.sp(14),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySearchState(bool isDark, Responsive responsive) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: responsive.iconSize(64),
            color: AzkarTheme.textSec.withValues(alpha: 0.5),
          ),
          SizedBox(height: responsive.sp(16)),
          Text(
            'azkar_no_results'.tr(),
            style: AzkarTheme.mainFont.copyWith(
              fontSize: responsive.fontSize(18),
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          SizedBox(height: responsive.sp(8)),
          Text(
            'azkar_try_different_search'.tr(),
            style: AzkarTheme.mainFont.copyWith(
              fontSize: responsive.fontSize(14),
              color: AzkarTheme.textSec,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesGrid(
    List<AzkarCategoryEntity> categories,
    Responsive responsive,
  ) {
    final isLandscape = responsive.isLandscape;
    final crossAxisCount = isLandscape
        ? 4
        : responsive.gridColumns(mobile: 2, tablet: 3, desktop: 4);
    final childAspectRatio = isLandscape ? 1.1 : 1.0;
    final spacing = isLandscape ? 10.0 : responsive.sp(12);

    return GridView.builder(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(16),
        0,
        responsive.sp(16),
        responsive.sp(100),
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: childAspectRatio,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final gradient = AzkarTheme.getGradientForCategory(category.title);
        final icon = AzkarTheme.getIconForCategory(category.title);
        final isCurrentlyPlaying = _playingIndex == index && _isPlaying;

        return _CategoryGridCard(
          category: category,
          gradient: gradient,
          icon: icon,
          isPlaying: isCurrentlyPlaying,
          playProgress: isCurrentlyPlaying ? _playProgress : 0.0,
          onTap: () => widget.onSelect(category),
          onPlayTap: () => _playAudio(index, category.audioUrl),
          responsive: responsive,
          isCompact: isLandscape,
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
            'azkar_error_loading'.tr(),
            style: AzkarTheme.mainFont.copyWith(
              fontSize: responsive.fontSize(16),
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : Colors.black87,
            ),
          ),
          SizedBox(height: responsive.sp(8)),
          Text(
            message,
            style: AzkarTheme.mainFont.copyWith(
              fontSize: responsive.fontSize(12),
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: responsive.sp(16)),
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

class _CategoryGridCard extends StatelessWidget {
  final AzkarCategoryEntity category;
  final List<Color> gradient;
  final IconData icon;
  final bool isPlaying;
  final double playProgress;
  final VoidCallback onTap;
  final VoidCallback onPlayTap;
  final Responsive responsive;
  final bool isCompact;

  const _CategoryGridCard({
    required this.category,
    required this.gradient,
    required this.icon,
    required this.isPlaying,
    required this.playProgress,
    required this.onTap,
    required this.onPlayTap,
    required this.responsive,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    // Compact sizing for landscape
    final borderRadius = isCompact ? 14.0 : responsive.radius(20);
    final padding = isCompact ? 12.0 : responsive.sp(16);
    final iconContainerSize = isCompact ? 36.0 : responsive.sp(48);
    final iconSize = isCompact ? 20.0 : responsive.iconSize(26);
    final titleFontSize = isCompact ? 12.0 : responsive.fontSize(14);
    final countFontSize = isCompact ? 10.0 : responsive.fontSize(12);
    final playButtonSize = isCompact ? 28.0 : responsive.sp(32);
    final playIconSize = isCompact ? 16.0 : responsive.iconSize(18);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.3),
              blurRadius: isCompact ? 8 : responsive.sp(12),
              offset: Offset(0, isCompact ? 3 : responsive.sp(4)),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background Icon
            Positioned(
              right: isCompact ? -10 : responsive.sp(-15),
              bottom: isCompact ? -10 : responsive.sp(-15),
              child: Icon(
                icon,
                size: isCompact ? 60 : responsive.iconSize(90),
                color: Colors.white.withValues(alpha: 0.15),
              ),
            ),

            // Content
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon Container
                  Container(
                    width: iconContainerSize,
                    height: iconContainerSize,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(
                        isCompact ? 10 : responsive.radius(14),
                      ),
                    ),
                    child: Center(
                      child: Icon(icon, size: iconSize, color: Colors.white),
                    ),
                  ),
                  const Spacer(),

                  // Title
                  Text(
                    category.title,
                    style: AzkarTheme.mainFont.copyWith(
                      fontSize: titleFontSize,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isCompact ? 6 : responsive.sp(8)),

                  // Bottom Row: Count & Play Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (category.itemCount > 0)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 6 : responsive.sp(8),
                            vertical: isCompact ? 3 : responsive.sp(4),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(
                              isCompact ? 6 : responsive.radius(8),
                            ),
                          ),
                          child: Text(
                            '${category.itemCount}',
                            style: AzkarTheme.mainFont.copyWith(
                              fontSize: countFontSize,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),

                      // Play Button
                      GestureDetector(
                        onTap: onPlayTap,
                        child: Container(
                          width: playButtonSize,
                          height: playButtonSize,
                          decoration: BoxDecoration(
                            color: isPlaying
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(
                              isCompact ? 8 : responsive.radius(10),
                            ),
                          ),
                          child: Icon(
                            isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            color: isPlaying ? gradient.first : Colors.white,
                            size: playIconSize,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Playing progress bar
                  if (isPlaying) ...[
                    SizedBox(height: responsive.sp(8)),
                    Container(
                      height: responsive.sp(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(
                          responsive.radius(2),
                        ),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: playProgress,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              responsive.radius(2),
                            ),
                          ),
                        ),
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
  }
}
