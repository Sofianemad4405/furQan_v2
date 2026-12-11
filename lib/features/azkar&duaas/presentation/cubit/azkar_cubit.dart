import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_category_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/repositories/azkar_repository.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_state.dart';

/// Cubit for managing Azkar state
class AzkarCubit extends Cubit<AzkarState> {
  final AzkarRepository repository;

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

  /// Clear the cache and reload
  Future<void> clearCacheAndReload({required String locale}) async {
    await repository.clearCache();
    await loadCategories(locale: locale);
  }
}
