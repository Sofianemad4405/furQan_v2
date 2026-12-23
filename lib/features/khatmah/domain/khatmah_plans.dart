import 'khatmah_plan.dart';

abstract interface class KhatmahPlans {
  KhatmahPlan? loadPlan();
  Future<void> savePlan(KhatmahPlan plan);
  Future<void> deletePlan();
  int getCompletedKhatmahCount();
  Future<void> incrementCompletedKhatmahCount();
}
