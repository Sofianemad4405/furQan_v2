import 'package:furqan/features/azkar_duaas/domain/entities/azkar_reminder_entity.dart';

abstract class AzkarInteractionRepository {
  Future<List<int>> getFavorites();
  Future<void> toggleFavorite(int zekrId);
  Future<List<AzkarReminderEntity>> getReminders();
  Future<int> addReminder(int zekrId, String time, String title, String body);
  Future<void> deleteReminder(int id);
  Future<void> toggleReminder(int id, bool isEnabled);
}
