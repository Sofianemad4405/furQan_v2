import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_interaction_repository.dart';
import 'package:furqan/features/azkar_duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_interaction_cubit.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_interaction_state.dart';
import 'package:furqan/features/azkar_duaas/presentation/screens/add_dua_screen.dart';
import 'package:furqan/features/azkar_duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/features/azkar_duaas/presentation/widgets/zikr_card.dart';

class MyDuasScreen extends StatefulWidget {
  final VoidCallback onBack;

  const MyDuasScreen({super.key, required this.onBack});

  @override
  State<MyDuasScreen> createState() => _MyDuasScreenState();
}

class _MyDuasScreenState extends State<MyDuasScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _searchController = TextEditingController();

  List<ZikrItemEntity> _allDuas = [];
  List<ZikrItemEntity> _filteredDuas = [];
  bool _isLoading = true;
  int _currentIndex = 0;
  bool _isSearching = false;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadDuas();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDuas() async {
    setState(() => _isLoading = true);
    try {
      final duas = await context.read<AzkarInteractionRepository>().getMyDuas();
      if (!mounted) return;
      _allDuas = duas;
      _filterDuas();
    } catch (_) {
      if (mounted) SnackBarHelper.showSnackBarOnce(context,'errors_general'.tr());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteDua(int id) async {
    try {
      await context.read<AzkarInteractionRepository>().deleteDua(id);
    } catch (_) {
      if (mounted) SnackBarHelper.showSnackBarOnce(context,'errors_general'.tr());
      return;
    }
    if (!mounted) return;
    await _loadDuas();
    if (mounted) SnackBarHelper.showSnackBarOnce(context,'azkar_dua_deleted'.tr());
  }

  void _filterDuas() {
    if (_searchQuery.isEmpty) {
      setState(() => _filteredDuas = _allDuas);
    } else {
      final query = _searchQuery.toLowerCase();
      setState(() {
        _filteredDuas = _allDuas.where((dua) {
          return dua.arabicText.contains(query) ||
              dua.translatedText.toLowerCase().contains(query);
        }).toList();
        _currentIndex = 0;
        if (_pageController.hasClients) {
          _pageController.jumpToPage(0);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);

    // Gradient for personal duas (Purple/Indigo style)
    const personalGradient = [
      Color(0xFF8B5CF6), // Violet
      Color(0xFF6366F1), // Indigo
    ];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, isDark, responsive),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AzkarTheme.emerald,
                          ),
                        )
                      : (_allDuas.isEmpty
                            ? _buildEmptyState(isDark, responsive, false)
                            : (_filteredDuas.isEmpty
                                  ? _buildEmptyState(isDark, responsive, true)
                                  : _buildDuasList(
                                      personalGradient,
                                      responsive,
                                    ))),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddDuaScreen()),
          );
          if (result == true) {
            _loadDuas(); // Reload if new dua was added
          }
        },
        backgroundColor: AzkarTheme.emerald,
        child: const Icon(Icons.add, color: Colors.white),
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
                  _filterDuas();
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
                  color: isDark ? Colors.white : FurqanColors.night,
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
                    _searchQuery = value;
                    _filterDuas();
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
                      vertical: (backButtonSize - fontSize * 1.5) / 2,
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
              'azkar_my_duas'.tr(),
              style: AzkarTheme.mainFont.copyWith(
                fontSize: fontSize,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
          if (_allDuas.isNotEmpty)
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
                  setState(() => _isSearching = true);
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, Responsive responsive, bool isSearch) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSearch ? Icons.search_off_rounded : Icons.edit_note_rounded,
            size: responsive.iconSize(48),
            color: isDark ? Colors.white54 : Colors.black45,
          ),
          SizedBox(height: responsive.sp(16)),
          Text(
            isSearch ? 'azkar_no_results'.tr() : 'azkar_no_personal_duas'.tr(),
            style: TextStyle(
              fontSize: responsive.fontSize(16),
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          if (!isSearch) ...[
            SizedBox(height: responsive.sp(24)),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddDuaScreen()),
                );
                if (result == true) {
                  _loadDuas();
                }
              },
              icon: const Icon(
                Icons.add_rounded,
                size: 20,
                color: Colors.white,
              ),
              label: Text(
                'azkar_add_new_dua'.tr(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AzkarTheme.emerald,
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.sp(24),
                  vertical: responsive.sp(12),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(FurqanRadius.lg),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDuasList(List<Color> gradient, Responsive responsive) {
    return Column(
      children: [
        _buildStoryIndicators(_filteredDuas.length, responsive),
        SizedBox(height: responsive.sp(12)),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _filteredDuas.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              final item = _filteredDuas[index];

              return SizedBox.expand(
                child:
                    BlocBuilder<AzkarInteractionCubit, AzkarInteractionState>(
                      builder: (context, interactionState) {
                        final isBookmarked = interactionState.favorites
                            .contains(item.id);

                        return ZikrCard(
                          key: ValueKey(item.id),
                          zikr: item,
                          categoryName: 'azkar_my_duas'.tr(),
                          audioUrl: '',
                          gradient: gradient,
                          onTap: () {},
                          responsive: responsive,
                          isBookmarked: isBookmarked,
                          onBookmarkToggle: (_) => context
                              .read<AzkarInteractionCubit>()
                              .toggleFavorite(item),
                          onDelete: () => _showDeleteConfirmation(item.id),
                        );
                      },
                    ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _showDeleteConfirmation(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('common_delete'.tr()),
        content: Text('azkar_confirm_delete_dua'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'common_cancel'.tr(),
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'common_delete'.tr(),
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FurqanRadius.lg)),
      ),
    );

    if (confirmed == true) {
      _deleteDua(id);
    }
  }

  Widget _buildStoryIndicators(int count, Responsive responsive) {
    if (count <= 1) return const SizedBox.shrink();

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
}
