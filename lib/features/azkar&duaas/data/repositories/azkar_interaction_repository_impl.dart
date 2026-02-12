import 'package:furqan/features/azkar&duaas/data/data_sources/azkar_database_helper.dart';
import 'package:furqan/features/azkar&duaas/domain/entities/azkar_reminder_entity.dart';
import 'package:furqan/features/azkar&duaas/domain/repositories/azkar_interaction_repository.dart';

class AzkarInteractionRepositoryImpl implements AzkarInteractionRepository {
  final AzkarDatabaseHelper _databaseHelper = AzkarDatabaseHelper.instance;

  @override
  Future<List<int>> getFavorites() async {
    return await _databaseHelper.getFavorites();
  }

  @override
  Future<void> toggleFavorite(int zekrId) async {
    await _databaseHelper.toggleFavorite(zekrId);
  }

  @override
  Future<List<AzkarReminderEntity>> getReminders() async {
    final result = await _databaseHelper.getReminders();
    return result.map((json) {
      return AzkarReminderEntity(
        id: json['id'] as int,
        zekrId: json['zekr_id'] as int,
        time: json['time'] as String,
        isEnabled: (json['is_enabled'] as int) == 1,
        title: json['title'] as String,
        body: json['body'] as String,
      );
    }).toList();
  }

  @override
  Future<int> addReminder(
    int zekrId,
    String time,
    String title,
    String body,
  ) async {
    return await _databaseHelper.addReminder(zekrId, time, title, body);
  }

  @override
  Future<void> deleteReminder(int id) async {
    await _databaseHelper.deleteReminder(id);
  }

  @override
  Future<void> toggleReminder(int id, bool isEnabled) async {
    await _databaseHelper.updateReminderStatus(id, isEnabled);
  }
}
