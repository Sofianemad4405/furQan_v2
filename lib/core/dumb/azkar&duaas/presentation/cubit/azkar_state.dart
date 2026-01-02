import 'package:equatable/equatable.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/zikr_item_entity.dart';

/// Base state for Azkar
abstract class AzkarState extends Equatable {
  const AzkarState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class AzkarInitial extends AzkarState {
  const AzkarInitial();
}

/// Loading categories
class AzkarCategoriesLoading extends AzkarState {
  const AzkarCategoriesLoading();
}

/// Categories loaded successfully
class AzkarCategoriesLoaded extends AzkarState {
  final List<AzkarCategoryEntity> categories;

  const AzkarCategoriesLoaded({required this.categories});

  @override
  List<Object?> get props => [categories];
}

/// Loading azkar items for a category
class AzkarItemsLoading extends AzkarState {
  final AzkarCategoryEntity category;

  const AzkarItemsLoading({required this.category});

  @override
  List<Object?> get props => [category];
}

/// Azkar items loaded successfully
class AzkarItemsLoaded extends AzkarState {
  final AzkarCategoryEntity category;
  final List<ZikrItemEntity> items;

  const AzkarItemsLoaded({required this.category, required this.items});

  @override
  List<Object?> get props => [category, items];
}

/// Error state
class AzkarError extends AzkarState {
  final String message;
  final AzkarState? previousState;

  const AzkarError({required this.message, this.previousState});

  @override
  List<Object?> get props => [message, previousState];
}

/// Counter state for zikr
class AzkarCounterState extends AzkarState {
  final ZikrItemEntity zikr;
  final AzkarCategoryEntity category;
  final int currentCount;
  final int targetCount;
  final int elapsedSeconds;
  final bool isCompleted;

  const AzkarCounterState({
    required this.zikr,
    required this.category,
    required this.currentCount,
    required this.targetCount,
    required this.elapsedSeconds,
    this.isCompleted = false,
  });

  double get progress => currentCount / targetCount;

  AzkarCounterState copyWith({
    int? currentCount,
    int? elapsedSeconds,
    bool? isCompleted,
  }) {
    return AzkarCounterState(
      zikr: zikr,
      category: category,
      currentCount: currentCount ?? this.currentCount,
      targetCount: targetCount,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
    zikr,
    category,
    currentCount,
    targetCount,
    elapsedSeconds,
    isCompleted,
  ];
}
