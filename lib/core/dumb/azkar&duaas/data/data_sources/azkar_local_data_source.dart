import 'package:furqan/core/dumb/azkar&duaas/data/models/azkar_category_model.dart';

/// Abstract class for local data source (loading from assets)
abstract class AzkarLocalDataSource {
  /// Get all azkar categories based on locale
  Future<List<AzkarCategoryModel>> getAzkarCategories({required String locale});
}
