import 'package:furqan/core/dumb/reading/data/models/surahs/surah_text.dart';
import 'package:furqan/core/dumb/reading/data/models/surahs/surah_translation.dart';
import 'package:furqan/core/dumb/reading/data/models/surahs/verse_audio.dart';
import 'package:furqan/core/dumb/reading/data/repos/surahs/abstract/liked_verse_repo.dart';
import 'package:furqan/core/dumb/reading/domain/view_models/surah_view.dart';
import 'package:furqan/core/dumb/reading/domain/view_models/verse_view.dart';

class SurahViewFactory {
  static SurahView build({
    required SurahText text,
    required SurahTranslation translation,
    required SurahAudio audio,
    required LikedVerseRepository likedRepo,
  }) {
    final verses = <VerseView>[];

    text.verses.forEach((key, arabicText) {
      final verseId = '${text.index}:$key';

      verses.add(
        VerseView(
          surahIndex: text.index,
          verseKey: key,
          arabic: arabicText,
          translation: translation.verses[key] ?? '',
          audioPath: audio.verses[key]?.file,
          isLiked: likedRepo.isLiked(verseId),
        ),
      );
    });

    return SurahView(index: text.index, name: text.name, verses: verses);
  }
}
