import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:furqan/core/dumb/reading/data/models/surahs/surah_text.dart';
import 'package:furqan/core/dumb/reading/data/models/surahs/surah_translation.dart';
import 'package:furqan/core/dumb/reading/data/models/surahs/verse_audio.dart';
import 'package:furqan/core/dumb/reading/data/repos/surahs/abstract/surah_repo.dart';

class SurahRepositoryImpl implements SurahRepository {
  final AssetBundle bundle;

  SurahRepositoryImpl(this.bundle);

  @override
  Future<SurahText> getSurahText(String index) async {
    final jsonStr = await bundle.loadString('assets/quran/surah/$index.json');
    return SurahText.fromJson(jsonDecode(jsonStr));
  }

  @override
  Future<SurahTranslation> getSurahTranslation(String index) async {
    final jsonStr = await bundle.loadString(
      'assets/quran/translation/$index.json',
    );
    return SurahTranslation.fromJson(jsonDecode(jsonStr));
  }

  @override
  Future<SurahAudio> getSurahAudio(String index) async {
    final jsonStr = await bundle.loadString('assets/quran/audio/$index.json');
    return SurahAudio.fromJson(jsonDecode(jsonStr));
  }
}
