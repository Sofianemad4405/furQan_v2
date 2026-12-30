import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/features/azkar_duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_interaction_repository.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_repository.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_interaction_state.dart';

class AzkarInteractionCubit extends Cubit<AzkarInteractionState> {
  final AzkarInteractionRepository interactionRepository;
  final AzkarRepository azkarRepository;
  final NotificationService notificationService;

  AzkarInteractionCubit({
    required this.interactionRepository,
    required this.azkarRepository,
    required this.notificationService,
  }) : super(const AzkarInteractionState());

  Future<void> loadData({required String locale}) async {
    if (isClosed) return;
    emit(state.copyWith(status: AzkarInteractionStatus.loading));
    try {
      final favorites = await interactionRepository.getFavorites();
      if (isClosed) return;
      final reminders = await interactionRepository.getReminders();
      if (isClosed) return;

      // Load favorite items if any
      List<ZikrItemEntity> favoriteItems = [];
      if (favorites.isNotEmpty) {
        favoriteItems = await azkarRepository.getFavoriteAzkar(
          ids: favorites,
          locale: locale,
        );
        if (isClosed) return;
      }

      emit(
        state.copyWith(
          status: AzkarInteractionStatus.success,
          favorites: favorites,
          favoriteItems: favoriteItems,
          reminders: reminders,
        ),
      );
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AzkarInteractionStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> toggleFavorite(ZikrItemEntity item) async {
    try {
      // Optimistic update
      final isFav = state.favorites.contains(item.id);
      final newFavorites = List<int>.from(state.favorites);
      final newItems = List<ZikrItemEntity>.from(state.favoriteItems);

      if (isFav) {
        newFavorites.remove(item.id);
        newItems.removeWhere((i) => i.id == item.id);
      } else {
        newFavorites.add(item.id);
        newItems.add(item);
      }

      emit(state.copyWith(favorites: newFavorites, favoriteItems: newItems));

      // Persist
      await interactionRepository.toggleFavorite(item.id);
    } catch (e) {
      if (isClosed) return;
      // Revert on error? For now just log
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> addReminder({
    required int zekrId,
    required DateTime time,
    required String title,
    required String body,
  }) async {
    try {
      // Format time as HH:mm
      final timeString =
          "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";

      final id = await interactionRepository.addReminder(
        zekrId,
        timeString,
        title,
        body,
      );
      if (isClosed) return;

      // Schedule notification (ID: 50000 offset to avoid collision)
      final notificationId = 50000 + id;

      await notificationService.scheduleAzkarReminder(
        id: notificationId,
        hour: time.hour,
        minute: time.minute,
        title: title,
        body: body,
        payload: 'azkar_reminder_$zekrId',
      );
      if (isClosed) return;

      final reminders = await interactionRepository.getReminders();
      if (isClosed) return;
      emit(state.copyWith(reminders: reminders));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> cancelReminder(int id) async {
    try {
      await interactionRepository.deleteReminder(id);
      if (isClosed) return;

      await notificationService.cancelAzkarReminder(id + 50000);
      if (isClosed) return;

      final reminders = await interactionRepository.getReminders();
      if (isClosed) return;
      emit(state.copyWith(reminders: reminders));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }
}
