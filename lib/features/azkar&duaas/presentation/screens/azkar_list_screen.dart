import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_state.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_interaction_cubit.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_interaction_state.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/zikr_card.dart';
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

  Future<void> _showTimePicker(
    BuildContext context,
    ZikrItemEntity item,
  ) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = TimeOfDay.now();
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: now,
      builder: (context, child) {
        return Theme(
          data: isDark ? ThemeData.dark() : ThemeData.light(),
          child: child!,
        );
      },
    );

    if (pickedTime != null && mounted) {
      final now = DateTime.now();
      final dt = DateTime(
        now.year,
        now.month,
        now.day,
        pickedTime.hour,
        pickedTime.minute,
      );

      context.read<AzkarInteractionCubit>().addReminder(
        zekrId: item.id,
        time: dt,
        title: "azkar_reminder_title".tr(),
        body: "azkar_reminder_body".tr(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${"azkar_reminder_set".tr()} ${pickedTime.format(context)}',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);

    // Provide default translations for reminder strings if missing
    // or assume they exist. For robustness, I'll use hardcoded fallback in tr() calls or ensure keys exist.
    // Given tr() logic, it returns key if missing.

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
                  child:
                      BlocBuilder<AzkarInteractionCubit, AzkarInteractionState>(
                        builder: (context, interactionState) {
                          final isFavorite = interactionState.favorites
                              .contains(item.id);

                          return ZikrCard(
                            key: ValueKey(item.id),
                            zikr: item,
                            audioUrl: audioUrl,
                            gradient: widget.gradient,
                            onTap: () => widget.onSelect(item),
                            responsive: responsive,
                            onCompleted: () => _moveToNext(items.length),
                            isFavorite: isFavorite,
                            onFavoriteToggle: (_) => context
                                .read<AzkarInteractionCubit>()
                                .toggleFavorite(item),
                            onReminderTap: () => _showTimePicker(context, item),
                          );
                        },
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
