import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/khatmah/data/models/khatmah_plan.dart';
import 'package:furqan/features/khatmah/data/local/khatmah_local_storage.dart';
import 'package:furqan/core/services/notification_service.dart';

/// States for the Khatmah cubit.
abstract class KhatmahState {
  const KhatmahState();
}

class KhatmahInitial extends KhatmahState {
  const KhatmahInitial();
}

class KhatmahNoPlan extends KhatmahState {
  const KhatmahNoPlan();
}

class KhatmahActive extends KhatmahState {
  final KhatmahPlan plan;
  const KhatmahActive(this.plan);
}

class KhatmahCompleted extends KhatmahState {
  final KhatmahPlan plan;
  const KhatmahCompleted(this.plan);
}

/// Cubit managing Khatmah plan state.
/// Completely independent from the app reading/progress system.
class KhatmahCubit extends Cubit<KhatmahState> {
  final KhatmahLocalStorage _storage;

  KhatmahCubit(this._storage) : super(const KhatmahInitial());

  /// Load the plan from local storage.
  void loadPlan() {
    final plan = _storage.loadPlan();
    if (plan == null) {
      emit(const KhatmahNoPlan());
    } else if (plan.isFinished) {
      emit(KhatmahCompleted(plan));
    } else {
      emit(KhatmahActive(plan));
    }
  }

  /// Create a new plan from number of days.
  Future<void> createPlanFromDays(
    int days, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
  }) async {
    final plan = KhatmahPlan.fromDays(
      days,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
    );
    await _storage.savePlan(plan);

    if (reminderHour != null && reminderMinute != null) {
      await NotificationService().scheduleKhatmahReminder(
        reminderHour,
        reminderMinute,
      );
    }

    emit(KhatmahActive(plan));
  }

  /// Create a new plan from pages per day.
  Future<void> createPlanFromPagesPerDay(
    int pagesPerDay, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
    int startJuz = 1,
  }) async {
    final plan = KhatmahPlan.fromPagesPerDay(
      pagesPerDay,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
      startJuz: startJuz,
    );
    await _storage.savePlan(plan);

    if (reminderHour != null && reminderMinute != null) {
      await NotificationService().scheduleKhatmahReminder(
        reminderHour,
        reminderMinute,
      );
    }

    emit(KhatmahActive(plan));
  }

  /// Complete today's reading.
  Future<void> completeToday() async {
    final current = state;
    if (current is KhatmahActive) {
      // Update last read date to now
      final updated = current.plan.completeToday().copyWith(
        lastReadDate: DateTime.now(),
      );

      await _storage.savePlan(updated);
      if (updated.isFinished) {
        emit(KhatmahCompleted(updated));
      } else {
        emit(KhatmahActive(updated));
      }
    }
  }

  // ... (edit methods can stay same for now, or add reminder update if needed)

  /// Delete plan and return to no-plan state.
  Future<void> deletePlan() async {
    await _storage.deletePlan();
    await NotificationService().cancelKhatmahReminder();
    emit(const KhatmahNoPlan());
  }

  /// Edit plan: change total days (recalculate from current position).
  Future<void> editDays(
    int newDays, {
    int? reminderHour,
    int? reminderMinute,
    bool? isJuzBased,
  }) async {
    final current = state;
    if (current is KhatmahActive) {
      var updated = current.plan.editDays(newDays);

      if (isJuzBased != null) {
        updated = updated.copyWith(isJuzBased: isJuzBased);
      }

      updated = updated.copyWith(
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
      );

      await _storage.savePlan(updated);

      if (reminderHour != null && reminderMinute != null) {
        await NotificationService().scheduleKhatmahReminder(
          reminderHour,
          reminderMinute,
        );
      } else if (reminderHour == null && reminderMinute == null) {
        // If passed as null, maybe we don't want to change it? Or do we want to clear it?
        // The dialog will pass the current value or new value.
        // If the user wants to clear it, we might need explicit null.
        // For now, let's assume we update if provided.
        // Actually, copWith will keep existing if null is passed.
        // However, if we want to update the notification, we need to know.
        // Let's assume the dialog passes the *desired* time.
      }

      // If the user *changed* the time, we schedule.
      // But here we rely on the passed values.

      emit(KhatmahActive(updated));
    }
  }

  /// Edit plan: change pages per day (recalculate from current position).
  Future<void> editPagesPerDay(
    int newPpd, {
    int? reminderHour,
    int? reminderMinute,
    bool? isJuzBased,
  }) async {
    final current = state;
    if (current is KhatmahActive) {
      var updated = current.plan.editPagesPerDay(newPpd);

      if (isJuzBased != null) {
        updated = updated.copyWith(isJuzBased: isJuzBased);
      }

      updated = updated.copyWith(
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
      );

      await _storage.savePlan(updated);

      if (reminderHour != null && reminderMinute != null) {
        await NotificationService().scheduleKhatmahReminder(
          reminderHour,
          reminderMinute,
        );
      }

      emit(KhatmahActive(updated));
    }
  }

  /// Reset plan completely with new days.
  Future<void> resetWithDays(
    int days, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
  }) async {
    final plan = KhatmahPlan.fromDays(
      days,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
    );
    await _storage.savePlan(plan);

    if (reminderHour != null && reminderMinute != null) {
      await NotificationService().scheduleKhatmahReminder(
        reminderHour,
        reminderMinute,
      );
    }

    emit(KhatmahActive(plan));
  }

  /// Reset plan completely with new pages per day.
  Future<void> resetWithPagesPerDay(
    int ppd, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
  }) async {
    final plan = KhatmahPlan.fromPagesPerDay(
      ppd,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
    );
    await _storage.savePlan(plan);

    if (reminderHour != null && reminderMinute != null) {
      await NotificationService().scheduleKhatmahReminder(
        reminderHour,
        reminderMinute,
      );
    }

    emit(KhatmahActive(plan));
  }

  /// Dismiss completion and go back to no-plan state.
  Future<void> dismissCompletion() async {
    await _storage.deletePlan();
    emit(const KhatmahNoPlan());
  }
}
