import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/verse_audio.dart';

class SurahViewModel {
  final Surah surah;
  final List<VerseAudio> surahAudios;
  SurahViewModel({required this.surah, required this.surahAudios});
}
