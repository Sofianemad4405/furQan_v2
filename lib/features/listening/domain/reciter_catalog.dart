import 'entities/reciter.dart';

abstract interface class ReciterCatalog {
  Future<List<Reciter>> loadReciters();
  Future<Reciter?> getReciterById(int id);
}
