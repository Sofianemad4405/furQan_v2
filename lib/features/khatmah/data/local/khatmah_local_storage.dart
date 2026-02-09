import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/features/khatmah/data/models/khatmah_plan.dart';

/// Local storage for Khatmah plan using SharedPreferences.
/// Completely independent from the app reading progress system.
class KhatmahLocalStorage {
  static const String _khatmahPlanKey = 'khatmah_plan';

  final SharedPreferences _prefs;

  KhatmahLocalStorage(this._prefs);

  /// Save the current Khatmah plan.
  Future<void> savePlan(KhatmahPlan plan) async {
    await _prefs.setString(_khatmahPlanKey, plan.encode());
  }

  /// Load the saved Khatmah plan, or null if none exists.
  KhatmahPlan? loadPlan() {
    final data = _prefs.getString(_khatmahPlanKey);
    return KhatmahPlan.decode(data);
  }

  /// Delete the saved plan.
  Future<void> deletePlan() async {
    await _prefs.remove(_khatmahPlanKey);
  }

  /// Check if a plan exists.
  bool hasPlan() {
    return _prefs.containsKey(_khatmahPlanKey);
  }
}
