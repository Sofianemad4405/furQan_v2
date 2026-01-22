import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/verse_audio.dart';

class SurahViewModel {
  final Surah surah;
  final List<VerseAudio> surahAudios;
  SurahViewModel({required this.surah, required this.surahAudios});
}
