import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/khatmah/domain/khatmah_plan.dart';
import 'package:furqan/features/khatmah/domain/khatmah_plans.dart';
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
  final KhatmahPlans _storage;

  final NotificationService _notifications;

  KhatmahCubit(this._storage, this._notifications) : super(const KhatmahInitial());

  int get completedKhatmahCount => _storage.getCompletedKhatmahCount();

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
      juzPerDay: isJuzBased ? 1 : 1, // To be configurable if needed
    );
    await _storage.savePlan(plan);
    if (isClosed) return;

    if (reminderHour != null && reminderMinute != null) {
      await _notifications.scheduleKhatmahReminder(
        reminderHour,
        reminderMinute,
      );
      if (isClosed) return;
    }

    emit(KhatmahActive(plan));
  }

  /// Create a new plan from pages per day.
  Future<void> createPlanFromPagesPerDay(
    int pagesPerDay, {
    int? reminderHour,
    int? reminderMinute,
    bool isJuzBased = false,
    int juzPerDay = 1,
  }) async {
    final plan = KhatmahPlan.fromPagesPerDay(
      pagesPerDay,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      isJuzBased: isJuzBased,
      juzPerDay: juzPerDay,
    );
    await _storage.savePlan(plan);
    if (isClosed) return;

    if (reminderHour != null && reminderMinute != null) {
      await _notifications.scheduleKhatmahReminder(
        reminderHour,
        reminderMinute,
      );
      if (isClosed) return;
    }

    emit(KhatmahActive(plan));
  }

  /// Complete today's reading.
  Future<void> completeToday() async {
    final current = state;
    if (current is KhatmahActive) {
      // Update last read date to now and clear active juzs
      final updated = current.plan.completeToday().copyWith(
        lastReadDate: DateTime.now(),
        clearActiveJuzs: true,
      );

      await _storage.savePlan(updated);
      if (isClosed) return;
      if (updated.isFinished) {
        if (!current.plan.isFinished) {
          await _storage.incrementCompletedKhatmahCount();
          if (isClosed) return;
        }
        emit(KhatmahCompleted(updated));
      } else {
        emit(KhatmahActive(updated));
      }
    }
  }

  /// Select a specific juz list to read (juz-based plans only).
  Future<void> selectJuzs(List<int> juzs) async {
    final current = state;
    if (current is KhatmahActive && current.plan.isJuzBased) {
      final updated = current.plan.copyWith(activeJuzs: juzs);
      await _storage.savePlan(updated);
      if (isClosed) return;
      emit(KhatmahActive(updated));
    }
  }

  /// Mark the currently active juzs as completed, clear selection, advance day.
  Future<void> completeCurrentJuzs() async {
    final current = state;
    if (current is KhatmahActive && current.plan.isJuzBased) {
      final plan = current.plan;
      final juzs = plan.activeJuzs;
      if (juzs.isEmpty) return;

      // Add to completed list (dedup)
      final updatedJuzs = {...plan.completedJuzs, ...juzs}.toList()..sort();

      // Advance the plan (moves currentDay forward)
      List<int> nextActiveJuzs = [];
      if (updatedJuzs.length < 30) {
        int startJuz = juzs.last + 1;
        if (startJuz > 30) startJuz = 1;

        if (startJuz + plan.juzPerDay - 1 > 30) {
          startJuz = 30 - plan.juzPerDay + 1;
        }
        if (startJuz < 1) startJuz = 1;

        for (int i = 0; i < plan.juzPerDay; i++) {
          if (startJuz + i <= 30) {
            nextActiveJuzs.add(startJuz + i);
          }
        }
      }

      var updated = plan.completeToday().copyWith(
        completedJuzs: updatedJuzs,
        activeJuzs: nextActiveJuzs,
        lastReadDate: DateTime.now(),
      );

      // If all 30 juzs done → finished
      if (updatedJuzs.length >= 30) {
        updated = updated.copyWith(completed: true);
      }

      await _storage.savePlan(updated);
      if (isClosed) return;
      if (updated.isFinished || updatedJuzs.length >= 30) {
        if (!current.plan.isFinished) {
          await _storage.incrementCompletedKhatmahCount();
          if (isClosed) return;
        }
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
    if (isClosed) return;
    await _notifications.cancelKhatmahReminder();
    if (isClosed) return;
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
      if (isClosed) return;

      if (reminderHour != null && reminderMinute != null) {
        await _notifications.scheduleKhatmahReminder(
          reminderHour,
          reminderMinute,
        );
        if (isClosed) return;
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
      if (isClosed) return;

      if (reminderHour != null && reminderMinute != null) {
        await _notifications.scheduleKhatmahReminder(
          reminderHour,
          reminderMinute,
        );
        if (isClosed) return;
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
    if (isClosed) return;

    if (reminderHour != null && reminderMinute != null) {
      await _notifications.scheduleKhatmahReminder(
        reminderHour,
        reminderMinute,
      );
      if (isClosed) return;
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
    if (isClosed) return;

    if (reminderHour != null && reminderMinute != null) {
      await _notifications.scheduleKhatmahReminder(
        reminderHour,
        reminderMinute,
      );
      if (isClosed) return;
    }

    emit(KhatmahActive(plan));
  }

  /// Dismiss completion and go back to no-plan state.
  Future<void> dismissCompletion() async {
    await _storage.deletePlan();
    if (isClosed) return;
    emit(const KhatmahNoPlan());
  }
}
