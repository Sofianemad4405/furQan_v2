import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:furqan/core/dumb/reading/data/models/surahs/surah_meta.dart';
import 'package:furqan/core/dumb/reading/data/repos/surahs/abstract/surah_meta_repo.dart';

class SurahMetaRepoImpl implements SurahMetaRepo {
  List<SurahMeta>? _cache;

  @override
  Future<List<SurahMeta>> getAllSurahs() async {
    if (_cache != null) return _cache!;

    final jsonStr = await rootBundle.loadString('assets/quran/surah.json');

    final List data = json.decode(jsonStr);
    _cache = data.map((e) => SurahMeta.fromJson(e)).toList();

    return _cache!;
  }

  @override
  Future<SurahMeta> getSurah(int index) async {
    final surahs = await getAllSurahs();
    return surahs.firstWhere((s) => s.index == index);
  }
}
