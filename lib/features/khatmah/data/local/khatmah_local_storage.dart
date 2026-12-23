import 'package:furqan/features/khatmah/domain/khatmah_plans.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/features/khatmah/domain/khatmah_plan.dart';

/// Local storage for Khatmah plan using SharedPreferences.
/// Completely independent from the app reading progress system.
class KhatmahLocalStorage implements KhatmahPlans {
  static const String _khatmahPlanKey = 'khatmah_plan';

  final SharedPreferences _prefs;

  KhatmahLocalStorage(this._prefs);

  /// Save the current Khatmah plan.
  @override
  Future<void> savePlan(KhatmahPlan plan) async {
    await _prefs.setString(_khatmahPlanKey, plan.encode());
  }

  /// Load the saved Khatmah plan, or null if none exists.
  @override
  KhatmahPlan? loadPlan() {
    final data = _prefs.getString(_khatmahPlanKey);
    return KhatmahPlan.decode(data);
  }

  /// Delete the saved plan.
  @override
  Future<void> deletePlan() async {
    await _prefs.remove(_khatmahPlanKey);
  }

  /// Check if a plan exists.
  bool hasPlan() {
    return _prefs.containsKey(_khatmahPlanKey);
  }

  static const String _khatmahCountKey = 'khatmah_finished_count';

  @override
  int getCompletedKhatmahCount() {
    return _prefs.getInt(_khatmahCountKey) ?? 0;
  }

  @override
  Future<void> incrementCompletedKhatmahCount() async {
    final count = getCompletedKhatmahCount();
    await _prefs.setInt(_khatmahCountKey, count + 1);
  }
}
