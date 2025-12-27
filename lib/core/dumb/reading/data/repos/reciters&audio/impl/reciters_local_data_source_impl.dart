import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:furqan/core/dumb/reading/data/models/reciters&audio/reciter_model.dart';
import 'package:furqan/core/dumb/reading/data/repos/reciters&audio/abstract/reciters_local_data_source.dart';

class RecitersLocalDataSourceImpl implements RecitersLocalDataSource {
  @override
  Future<List<ReciterModel>> getReciters({required String languageCode}) async {
    final String path = _getJsonPath(languageCode);

    final String jsonString = await rootBundle.loadString(path);
    final List decoded = json.decode(jsonString);

    return decoded.map((e) => ReciterModel.fromJson(e)).toList();
  }

  String _getJsonPath(String languageCode) {
    if (languageCode == 'ar') {
      return 'assets/quran/reciters_ar.json';
    }
    return 'assets/quran/reciters_en.json';
  }
}
