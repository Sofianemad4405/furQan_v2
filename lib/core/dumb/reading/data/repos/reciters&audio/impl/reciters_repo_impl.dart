import 'package:furqan/core/dumb/reading/data/models/reciters&audio/reciter_model.dart';
import 'package:furqan/core/dumb/reading/data/repos/reciters&audio/abstract/reciters_local_data_source.dart';
import 'package:furqan/core/dumb/reading/data/repos/reciters&audio/abstract/reciters_repo.dart';

class RecitersRepositoryImpl implements RecitersRepository {
  final RecitersLocalDataSource localDataSource;
  final String languageCode;

  List<ReciterModel>? _cache;

  RecitersRepositoryImpl({
    required this.localDataSource,
    required this.languageCode,
  });

  @override
  Future<List<ReciterModel>> getAllReciters() async {
    _cache ??= await localDataSource.getReciters(languageCode: languageCode);
    return _cache!;
  }

  @override
  Future<List<ReciterModel>> searchReciters(String query) async {
    final reciters = await getAllReciters();

    return reciters.where((reciter) {
      return reciter.name.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  @override
  bool isReciterAvailableForSurah({
    required ReciterModel reciter,
    required int surahNumber,
  }) {
    return reciter.hasSurah(surahNumber);
  }

  @override
  Future<void> setDefaultReciter(ReciterModel reciter) async {
    // هنا هيتخزن في SharedPreferences / SecureStorage
    // Implementation في Layer تانية
  }

  @override
  Future<ReciterModel?> getDefaultReciter() async {
    // هترجع الشيخ المخزن
    return null;
  }
}
