import 'dart:convert';
import 'package:flutter/services.dart';
import '../../domain/models/tafsir_models.dart';

abstract class TafsirLocalDataSource {
  Future<List<TafsirCollection>> getTafsirCollections();
}

class TafsirLocalDataSourceImpl implements TafsirLocalDataSource {
  @override
  Future<List<TafsirCollection>> getTafsirCollections() async {
    final String response = await rootBundle.loadString(
      'assets/quran/tafseer.json',
    );
    final Map<String, dynamic> data = json.decode(response);

    // Based on the structure provided by user:
    // { "tafasir": { "name": "...", "soar": [...] } }
    // It seems there's only one "tafasir" object in the provided JSON, or it might be a list.
    // In the snippet, it's a single object under "tafasir".

    final List<TafsirCollection> collections = [];

    if (data.containsKey('tafasir')) {
      final tafasir = data['tafasir'];
      if (tafasir is List) {
        for (var item in tafasir) {
          collections.add(TafsirCollection.fromJson(item));
        }
      } else {
        collections.add(TafsirCollection.fromJson(tafasir));
      }
    }

    return collections;
  }
}
