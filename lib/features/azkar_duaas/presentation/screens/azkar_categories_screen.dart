import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/services/prayer_schedule_source.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/azkar_duaas/domain/azkar_context_planner.dart';
import 'package:furqan/features/azkar_duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_state.dart';
import 'package:furqan/features/azkar_duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/azkar_duaas/presentation/screens/favorites_azkar_screen.dart';
import 'package:furqan/features/azkar_duaas/presentation/screens/my_duas_screen.dart';
import 'package:furqan/features/azkar_duaas/presentation/screens/tasbih_screen.dart';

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
  AzkarTimeSlot _activeSlot = AzkarTimeSlot.morning;

  @override
  void initState() {
    super.initState();
    _resolveActiveSlot();
  }

  void _resolveActiveSlot() {
    try {
      final today = PrayerScheduleSource(
        sl<SharedPreferences>(),
      ).day(DateTime.now());
      _activeSlot = AzkarContextPlanner.activeSlot(
        now: DateTime.now(),
        fajr: today.fajr,
        dhuhr: today.dhuhr,
        asr: today.asr,
        isha: today.isha,
      );
    } catch (_) {
      _activeSlot = AzkarContextPlanner.activeSlot(now: DateTime.now());
    }
  }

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
    // Audio logic remains unchanged
    if (audioUrl.isEmpty) return;

    try {
      if (_playingIndex == index && _isPlaying) {
        await _audioPlayer.pause();
        setState(() => _isPlaying = false);
      } else {
        // Stop other audio sources (fire-and-forget)
        GlobalAudioManager().stopAllExcept('azkar_categories');
        setState(() {
          _playingIndex = index;
          _isPlaying = true;
          _playProgress = 0.0;
        });
        await _audioPlayer.setUrl(audioUrl);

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
        _audioPlayer.playerStateStream.listen((state) {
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
    } catch (e) {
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
    final size = MediaQuery.of(context).size;

    // Explicit orientation check used for layout switching
    final isLandscape = size.width > size.height;

    return SafeArea(
      bottom: false, // Handle bottom padding manually in lists
      child: isLandscape
          ? _buildLandscapeLayout(context, isDark, responsive, isLandscape)
          : _buildPortraitLayout(context, isDark, responsive, isLandscape),
    );
  }

  // --- Layouts ---

  /// Original vertical layout
  Widget _buildPortraitLayout(
    BuildContext context,
    bool isDark,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Column(
      children: [
        _buildHeader(context, isDark, responsive, isLandscape),
        _buildSearchBar(isDark, responsive, false),
        Expanded(child: _buildContentArea(isDark, responsive, false)),
      ],
    );
  }

  /// Split-screen landscape layout - similar to home page
  Widget _buildLandscapeLayout(
    BuildContext context,
    bool isDark,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // LEFT COLUMN: Header & Search
          Expanded(
            flex: 1,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, isDark, responsive, isLandscape),
                  SizedBox(height: responsive.sp(8)),
                  _buildSearchBar(isDark, responsive, true),
                  SizedBox(height: responsive.sp(24)),
                  // Decorative info card
                  Container(
                    padding: EdgeInsets.all(responsive.sp(16)),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AzkarTheme.emerald.withValues(alpha: 0.1),
                          AzkarTheme.emerald.withValues(alpha: 0.05),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(16),
                      ),
                      border: Border.all(
                        color: AzkarTheme.emerald.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.lightbulb_outline_rounded,
                              color: AzkarTheme.emerald,
                              size: responsive.iconSize(20),
                            ),
                            SizedBox(width: responsive.sp(8)),
                            Text(
                              'azkar_tip'.tr(),
                              style: AzkarTheme.mainFont.copyWith(
                                fontSize: responsive.fontSize(12),
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: responsive.sp(8)),
                        Text(
                          'azkar_tip_message'.tr(),
                          style: AzkarTheme.mainFont.copyWith(
                            fontSize: responsive.fontSize(10),
                            color: AzkarTheme.textSec,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: responsive.sp(16)),

          // RIGHT COLUMN: Grid Content
          Expanded(flex: 1, child: _buildContentArea(isDark, responsive, true)),
        ],
      ),
    );
  }

  /// Shared content area (The Grid / Loading / Error states)
  Widget _buildContentArea(
    bool isDark,
    Responsive responsive,
    bool isLandscape,
  ) {
    return BlocBuilder<AzkarCubit, AzkarState>(
      builder: (context, state) {
        if (state is AzkarCategoriesLoading) {
          return const Center(
            child: CircularProgressIndicator(color: AzkarTheme.emerald),
          );
        }

        if (state is AzkarCategoriesLoaded) {
          final filteredCategories = _filterCategories(state.categories);
          if (filteredCategories.isEmpty) {
            return _buildEmptySearchState(isDark, responsive);
          }
          return _buildCategoriesList(
            filteredCategories,
            responsive,
            isLandscape,
          );
        }

        if (state is AzkarError) {
          return _buildErrorWidget(state.message, responsive);
        }

        return const SizedBox.shrink();
      },
    );
  }

  // --- Logic & Components ---

  List<AzkarCategoryEntity> _filterCategories(
    List<AzkarCategoryEntity> categories,
  ) {
    if (_searchQuery.isEmpty) {
      return AzkarContextPlanner.orderCategories(categories, _activeSlot);
    }
    return categories.where((cat) {
      return cat.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  Future<void> _showAzkarRemindersSheet() async {
    final notificationService = sl<NotificationService>();
    final isArabic = context.locale.languageCode == 'ar';
    var enabled = await notificationService.areAzkarRemindersEnabled();
    final schedule = await notificationService.getDailyAzkarReminderSchedule();
    if (!mounted) return;

    String fmt(({int hour, int minute}) t) =>
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'تذكيرات الأذكار اليومية' : 'Daily Azkar Reminders',
                      style: AzkarTheme.mainFont.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeTrackColor: AzkarTheme.emerald,
                      title: Text(
                        isArabic
                            ? 'تفعيل إشعارات الصباح والمساء والنوم'
                            : 'Enable Morning, Evening & Sleep reminders',
                        style: AzkarTheme.mainFont.copyWith(fontSize: 14),
                      ),
                      value: enabled,
                      onChanged: (value) async {
                        setSheetState(() => enabled = value);
                        await notificationService.setAzkarRemindersEnabled(
                          value,
                          isArabic: isArabic,
                        );
                      },
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.wb_sunny_outlined,
                        color: AzkarTheme.emerald,
                      ),
                      title: Text(
                        isArabic ? 'أذكار الصباح' : 'Morning Azkar',
                        style: AzkarTheme.mainFont,
                      ),
                      trailing: Text(
                        fmt(schedule.morning),
                        style: AzkarTheme.mainFont.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.wb_twilight_rounded,
                        color: AzkarTheme.emerald,
                      ),
                      title: Text(
                        isArabic ? 'أذكار المساء' : 'Evening Azkar',
                        style: AzkarTheme.mainFont,
                      ),
                      trailing: Text(
                        fmt(schedule.evening),
                        style: AzkarTheme.mainFont.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.bedtime_outlined,
                        color: AzkarTheme.emerald,
                      ),
                      title: Text(
                        isArabic ? 'أذكار النوم' : 'Sleep Azkar',
                        style: AzkarTheme.mainFont,
                      ),
                      trailing: Text(
                        fmt(schedule.sleep),
                        style: AzkarTheme.mainFont.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    bool isDark,
    Responsive responsive,
    bool isLandscape,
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
            AppBackButton(
              contained: true,
              onPressed: widget.onBack,
              size: responsive.iconSize(isLandscape ? 10 : 20),
              containerSize: responsive.sp(isLandscape ? 20 : 40),
              containerBorderRadius: responsive.radius(12),
            ),
            SizedBox(width: responsive.sp(16)),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize:
                  MainAxisSize.min, // Important for landscape alignment
              children: [
                Text(
                  'azkar_title'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: responsive.fontSize(isLandscape ? 16 : 24),
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'azkar_source'.tr(),
                  style: AzkarTheme.mainFont.copyWith(
                    fontSize: responsive.fontSize(isLandscape ? 10 : 12),
                    color: AzkarTheme.textSec,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TasbihScreen()),
              );
            },
            tooltip: context.locale.languageCode == 'ar'
                ? 'ركن التسبيح'
                : 'Tasbih Corner',
            icon: Icon(
              Icons.touch_app_rounded,
              size: responsive.iconSize(isLandscape ? 16 : 24),
            ),
          ),
          IconButton(
            onPressed: _showAzkarRemindersSheet,
            tooltip: context.locale.languageCode == 'ar'
                ? 'تذكيرات الأذكار'
                : 'Azkar Reminders',
            icon: Icon(
              Icons.notifications_active_outlined,
              size: responsive.iconSize(isLandscape ? 16 : 24),
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MyDuasScreen(onBack: () => Navigator.pop(context)),
                ),
              );
            },
            icon: Icon(
              Icons.edit_note_rounded,
              size: responsive.iconSize(isLandscape ? 16 : 26),
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FavoritesAzkarScreen(
                    onBack: () => Navigator.pop(context),
                  ),
                ),
              );
            },
            icon: Icon(
              Icons.bookmark_border_rounded,
              size: responsive.iconSize(isLandscape ? 16 : 26),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark, Responsive responsive, bool isLandscape) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(20),
        responsive.sp(8),
        responsive.sp(20),
        responsive.sp(16),
      ),
      child: Container(
        height: responsive.sp(
          isLandscape ? 32 : 48,
        ), // Slightly tighter in landscape
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(responsive.radius(14)),
          // border: Border.all(
          //   color: isDark
          //       ? Colors.white.withValues(alpha: 0.1)
          //       : Colors.black.withValues(alpha: 0.08),
          // ),
        ),
        child: Center(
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
                fontSize: responsive.fontSize(12),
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
      ),
    );
  }

  Widget _buildCategoriesList(
    List<AzkarCategoryEntity> categories,
    Responsive responsive,
    bool isLandscape,
  ) {
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        responsive.sp(16),
        isLandscape ? responsive.sp(16) : 0,
        responsive.sp(16),
        responsive.sp(100),
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final gradient = AzkarTheme.getGradientForCategory(category.title);
        final icon = AzkarTheme.getIconForCategory(category.title);
        final isCurrentlyPlaying = _playingIndex == index && _isPlaying;
        final isFeaturedNow =
            _searchQuery.isEmpty &&
            category.id == AzkarContextPlanner.categoryIdForSlot(_activeSlot);

        return _CategoryListCard(
          category: category,
          gradient: gradient,
          icon: icon,
          isPlaying: isCurrentlyPlaying,
          playProgress: isCurrentlyPlaying ? _playProgress : 0.0,
          isFeaturedNow: isFeaturedNow,
          onTap: () => widget.onSelect(category),
          onPlayTap: () => _playAudio(index, category.audioUrl),
          responsive: responsive,
          isDark: Theme.of(context).brightness == Brightness.dark,
        );
      },
    );
  }

  Widget _buildEmptySearchState(bool isDark, Responsive responsive) {
    return Center(
      child: SingleChildScrollView(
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
      ),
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

class _CategoryListCard extends StatelessWidget {
  final AzkarCategoryEntity category;
  final List<Color> gradient;
  final IconData icon;
  final bool isPlaying;
  final double playProgress;
  final bool isFeaturedNow;
  final VoidCallback onTap;
  final VoidCallback onPlayTap;
  final Responsive responsive;
  final bool isDark;

  const _CategoryListCard({
    required this.category,
    required this.gradient,
    required this.icon,
    required this.isPlaying,
    required this.playProgress,
    this.isFeaturedNow = false,
    required this.onTap,
    required this.onPlayTap,
    required this.responsive,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    // Adjust height based on orientation for better landscape display
    final cardHeight = responsive.isLandscape
        ? 120.0 // Taller in landscape
        : responsive.sp(110); // Even taller in portrait

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: cardHeight,
        margin: EdgeInsets.only(bottom: responsive.sp(8)),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          boxShadow: [
            BoxShadow(
              color: gradient.first.withValues(alpha: 0.3),
              blurRadius: responsive.sp(12),
              offset: Offset(0, responsive.sp(4)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(responsive.radius(20)),
          child: Stack(
            children: [
              // Big opacity category icon as background
              Positioned(
                right: responsive.sp(-10),
                top: responsive.sp(-20),
                child: Opacity(
                  opacity: 0.15,
                  child: Icon(
                    icon,
                    size: responsive.iconSize(100),
                    color: Colors.white,
                  ),
                ),
              ),

              // Progress bar overlay if playing
              if (isPlaying)
                Positioned(
                  left: 0,
                  bottom: 0,
                  top: 0,
                  child: Container(
                    width: MediaQuery.of(context).size.width * playProgress,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ),

              // Content
              Padding(
                padding: EdgeInsets.all(responsive.sp(8)),
                child: Row(
                  children: [
                    // Category icon container
                    Container(
                      width: responsive.sp(45),
                      height: responsive.sp(45),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(
                          responsive.radius(16),
                        ),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          icon,
                          color: Colors.white,
                          size: responsive.iconSize(20),
                        ),
                      ),
                    ),
                    SizedBox(width: responsive.sp(12)),

                    // Title and count
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            category.title,
                            style: AzkarTheme.mainFont.copyWith(
                              fontSize: responsive.fontSize(16),
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.1,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: responsive.sp(4)),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: responsive.sp(8),
                                  vertical: responsive.sp(2),
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(
                                    responsive.radius(12),
                                  ),
                                ),
                                child: Text(
                                  'adhkar_items_count'.tr(
                                    namedArgs: {
                                      'count': '${category.itemCount}',
                                    },
                                  ),
                                  style: AzkarTheme.mainFont.copyWith(
                                    fontSize: responsive.fontSize(10),
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: 0.95),
                                  ),
                                ),
                              ),
                              if (isFeaturedNow) ...[
                                SizedBox(width: responsive.sp(6)),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: responsive.sp(8),
                                    vertical: responsive.sp(2),
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.28),
                                    borderRadius: BorderRadius.circular(
                                      responsive.radius(12),
                                    ),
                                  ),
                                  child: Text(
                                    context.locale.languageCode == 'ar'
                                        ? 'الآن'
                                        : 'Now',
                                    style: AzkarTheme.mainFont.copyWith(
                                      fontSize: responsive.fontSize(10),
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Play button and arrow
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (category.audioUrl.isNotEmpty)
                          GestureDetector(
                            onTap: onPlayTap,
                            child: Container(
                              padding: EdgeInsets.all(responsive.sp(6)),
                              decoration: BoxDecoration(
                                color: isPlaying
                                    ? Colors.white
                                    : Colors.white.withValues(alpha: 0.25),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Icon(
                                isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: isPlaying
                                    ? gradient.first
                                    : Colors.white,
                                size: responsive.iconSize(18),
                              ),
                            ),
                          ),
                        SizedBox(height: responsive.sp(4)),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: responsive.iconSize(14),
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
