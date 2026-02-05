import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_state.dart';
import 'package:furqan/features/azkar&duaas/presentation/screens/azkar_categories_screen.dart';
import 'package:furqan/features/azkar&duaas/presentation/screens/azkar_list_screen.dart';
import 'package:furqan/features/azkar&duaas/presentation/screens/zikr_counter_screen.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/azkar_theme.dart';
import 'package:furqan/features/azkar&duaas/presentation/widgets/glass_widgets.dart';

/// Main navigator for the Azkar feature
/// Handles navigation between categories, list, and counter screens
class AzkarNavigator extends StatefulWidget {
  final VoidCallback? onBack;

  const AzkarNavigator({super.key, this.onBack});

  @override
  State<AzkarNavigator> createState() => _AzkarNavigatorState();
}

class _AzkarNavigatorState extends State<AzkarNavigator> {
  AzkarCategoryEntity? selectedCategory;
  ZikrItemEntity? selectedZikr;
  int selectedCategoryIndex = 0;

  /// Returns a unique key for the current screen state
  /// Used by AnimatedSwitcher to detect screen changes
  ValueKey<String> get _currentScreenKey {
    if (selectedZikr != null && selectedCategory != null) {
      return ValueKey('counter_${selectedZikr!.id}');
    } else if (selectedCategory != null) {
      return ValueKey('list_${selectedCategory!.id}');
    }
    return const ValueKey('categories');
  }

  Widget _buildCurrentScreen() {
    // 3. Counter Page
    if (selectedZikr != null && selectedCategory != null) {
      return ZikrCounterScreen(
        key: _currentScreenKey,
        zikr: selectedZikr!,
        category: selectedCategory!,
        gradient: AzkarTheme.getGradientForIndex(selectedCategoryIndex),
        icon: AzkarTheme.getIconForIndex(selectedCategoryIndex),
        onBack: () => setState(() => selectedZikr = null),
      );
    }

    // 2. List Page
    if (selectedCategory != null) {
      return AzkarListScreen(
        key: _currentScreenKey,
        category: selectedCategory!,
        gradient: AzkarTheme.getGradientForIndex(selectedCategoryIndex),
        icon: AzkarTheme.getIconForIndex(selectedCategoryIndex),
        onBack: () => setState(() => selectedCategory = null),
        onSelect: (zikr) => setState(() => selectedZikr = zikr),
      );
    }

    // 1. Categories Page
    return Stack(
      key: _currentScreenKey,
      children: [
        // Background Pattern
        Positioned.fill(child: CustomPaint(painter: IslamicPatternPainter())),
        AzkarCategoriesScreen(
          onSelect: (category) {
            setState(() {
              selectedCategory = category;
              // Find the index of the category for styling
              final cubit = context.read<AzkarCubit>();
              final state = cubit.state;
              if (state is AzkarCategoriesLoaded) {
                selectedCategoryIndex = state.categories.indexOf(category);
              }
            });
          },
          onBack: widget.onBack,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (Widget child, Animation<double> animation) {
        // Slide + Fade transition for smooth navigation feel
        final slideAnimation = Tween<Offset>(
          begin: const Offset(0.1, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        ));
        
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slideAnimation,
            child: child,
          ),
        );
      },
      child: _buildCurrentScreen(),
    );
  }
}
