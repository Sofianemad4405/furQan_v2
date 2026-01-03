import 'dart:developer';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/core/dumb/azkar&duaas/domain/repositories/azkar_repository.dart';
import 'package:furqan/core/dumb/azkar&duaas/presentation/cubit/azkar_state.dart';

/// Cubit for managing Azkar state
class AzkarCubit extends Cubit<AzkarState> {
  final AzkarRepository repository;
  Timer? _timer;

  AzkarCubit({required this.repository}) : super(const AzkarInitial());

  /// Load azkar categories
  Future<void> loadCategories({required String locale}) async {
    emit(const AzkarCategoriesLoading());

    try {
      final categories = await repository.getCategories(locale: locale);
      emit(AzkarCategoriesLoaded(categories: categories));
    } catch (e) {
      log('🔴 Error loading azkar categories: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(AzkarError(message: errorMessage));
    }
  }

  /// Load azkar items for a specific category
  Future<void> loadAzkarItems({
    required AzkarCategoryEntity category,
    required String locale,
    bool forceRefresh = false,
  }) async {
    emit(AzkarItemsLoading(category: category));

    try {
      final items = await repository.getAzkarItems(
        categoryId: category.id,
        locale: locale,
        forceRefresh: forceRefresh,
      );
      emit(AzkarItemsLoaded(category: category, items: items));
    } catch (e) {
      log('🔴 Error loading azkar items: $e');
      String errorMessage = 'errors_general';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(
        AzkarError(
          message: errorMessage,
          previousState: AzkarCategoriesLoaded(
            categories: await repository.getCategories(locale: locale),
          ),
        ),
      );
    }
  }

  /// Start the zikr counter
  void startCounter({
    required ZikrItemEntity zikr,
    required AzkarCategoryEntity category,
  }) {
    _timer?.cancel();

    emit(
      AzkarCounterState(
        zikr: zikr,
        category: category,
        currentCount: 0,
        targetCount: zikr.repeatCount,
        elapsedSeconds: 0,
      ),
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final currentState = state;
      if (currentState is AzkarCounterState) {
        emit(
          currentState.copyWith(
            elapsedSeconds: currentState.elapsedSeconds + 1,
          ),
        );
      }
    });
  }

  /// Increment the counter
  void incrementCounter() {
    final currentState = state;
    if (currentState is AzkarCounterState) {
      if (currentState.currentCount < currentState.targetCount) {
        final newCount = currentState.currentCount + 1;
        emit(
          currentState.copyWith(
            currentCount: newCount,
            isCompleted: newCount >= currentState.targetCount,
          ),
        );
      }
    }
  }

  /// Reset the counter
  void resetCounter() {
    final currentState = state;
    if (currentState is AzkarCounterState) {
      emit(
        currentState.copyWith(
          currentCount: 0,
          elapsedSeconds: 0,
          isCompleted: false,
        ),
      );
    }
  }

  /// Stop the counter and return to items list
  void stopCounter() {
    _timer?.cancel();
    _timer = null;
  }

  /// Go back to categories
  void goToCategories() {
    stopCounter();
    emit(const AzkarInitial());
  }

  /// Clear the cache and reload
  Future<void> clearCacheAndReload({required String locale}) async {
    await repository.clearCache();
    await loadCategories(locale: locale);
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
