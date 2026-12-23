import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:furqan/features/home/domain/daily_worship.dart';
class DailyWorshipStore implements WorshipTasks {
  static const _storageKey = 'daily_worship_tasks_v1';
  final SharedPreferences prefs;
  DailyWorshipStore(this.prefs);

  @override
  Future<List<DailyWorshipTask>> load() async {
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return List<DailyWorshipTask>.from(DailyWorship.defaultTasks);
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => DailyWorshipTask.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return List<DailyWorshipTask>.from(DailyWorship.defaultTasks);
    }
  }

  @override
  Future<void> save(List<DailyWorshipTask> tasks) async {
    await prefs.setString(
      _storageKey,
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

}
