import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/bgs/bgs.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_interaction_cubit.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_interaction_state.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/zikr_card.dart';

class FavoritesAzkarScreen extends StatefulWidget {
  final VoidCallback onBack;

  const FavoritesAzkarScreen({super.key, required this.onBack});

  @override
  State<FavoritesAzkarScreen> createState() => _FavoritesAzkarScreenState();
}

class _FavoritesAzkarScreenState extends State<FavoritesAzkarScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _moveToNext(int totalCount) {
    if (_currentIndex < totalCount - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onBack();
    }
  }

  Future<void> _showTimePicker(BuildContext context) async {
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
        zekrId: 0,
        time: dt,
        title: "azkar_reminder_title".tr(),
        body: "azkar_favorites_reminder_body".tr(),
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

    // Default gradient for favorites
    const gradient = [
      Color(0xFF10B981), // Emerald
      Color(0xFF059669),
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
                  child:
                      BlocBuilder<AzkarInteractionCubit, AzkarInteractionState>(
                        builder: (context, state) {
                          if (state.status == AzkarInteractionStatus.loading) {
                            return const Center(
                              child: CircularProgressIndicator(
                                color: AzkarTheme.emerald,
                              ),
                            );
                          }

                          if (state.favoriteItems.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.favorite_border,
                                    size: responsive.iconSize(48),
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.black45,
                                  ),
                                  SizedBox(height: responsive.sp(16)),
                                  Text(
                                    'azkar_no_favorites'.tr(),
                                    style: TextStyle(
                                      fontSize: responsive.fontSize(16),
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black87,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return Column(
                            children: [
                              _buildStoryIndicators(
                                state.favoriteItems.length,
                                responsive,
                              ),
                              SizedBox(height: responsive.sp(12)),
                              Expanded(
                                child: PageView.builder(
                                  controller: _pageController,
                                  itemCount: state.favoriteItems.length,
                                  onPageChanged: (index) {
                                    setState(() => _currentIndex = index);
                                  },
                                  itemBuilder: (context, index) {
                                    final item = state.favoriteItems[index];

                                    return Center(
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: responsive.sp(16),
                                        ),
                                        child: ZikrCard(
                                          key: ValueKey(item.id),
                                          zikr: item,
                                          audioUrl: item.audioUrl,
                                          gradient: gradient,
                                          onTap: () {},
                                          responsive: responsive,
                                          onCompleted: () => _moveToNext(
                                            state.favoriteItems.length,
                                          ),
                                          isFavorite: true,
                                          onFavoriteToggle: (_) => context
                                              .read<AzkarInteractionCubit>()
                                              .toggleFavorite(item),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    bool isDark,
    Responsive responsive,
  ) {
    final backButtonSize = responsive.isLandscape ? 32.0 : responsive.sp(40);
    final iconSize = responsive.isLandscape ? 16.0 : responsive.iconSize(20);
    final borderRadius = responsive.isLandscape ? 8.0 : responsive.radius(12);

    return Padding(
      padding: EdgeInsets.all(responsive.sp(16)),
      child: Row(
        children: [
          AppBackButton(
            contained: true,
            onPressed: widget.onBack,
            size: iconSize,
            containerSize: backButtonSize,
            containerBorderRadius: borderRadius,
          ),
          SizedBox(width: responsive.sp(16)),
          Text(
            'azkar_favorites'.tr(),
            style: AzkarTheme.mainFont.copyWith(
              fontSize: responsive.fontSize(18),
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () => _showTimePicker(context),
            icon: Icon(
              Icons.alarm,
              color: isDark ? Colors.white : Colors.black87,
              size: responsive.iconSize(24),
            ),
          ),
        ],
      ),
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
}
