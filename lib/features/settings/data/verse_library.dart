import 'package:furqan/features/settings/domain/saved_verses.dart';
import 'dart:developer';

import 'package:furqan/features/reading/domain/repo/reading_cache_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import '../domain/liked_ayah_display.dart';

typedef _Entry = ({String surahIndex, int verseNumber, String? reciterId});

/// Resolves both lists using one metadata read and one read per distinct surah.
class VerseLibrary implements SavedVerses {
  VerseLibrary(this._reading, this._bookmarks, this._cache);

  final ReadingLocalDataSource _reading;
  final BookmarkRepository _bookmarks;
  final ReadingCacheDataSource _cache;

  @override
  Future<List<LikedAyahDisplay>> bookmarks() async {
    final saved = await _bookmarks.getLikedAyahs();
    return _resolve([
      for (final entry in saved.entries)
        for (final verse in entry.value)
          (surahIndex: entry.key, verseNumber: verse, reciterId: null),
    ]);
  }

  @override
  Future<List<LikedAyahDisplay>> downloads() async =>
      _resolve(await _cache.listCachedVerses());

  @override
  Future<void> remove(Iterable<LikedAyahDisplay> items) => _bookmarks
      .removeBookmarks(items.map((a) => (a.surahIndex, a.verseNumber)));

  Future<List<LikedAyahDisplay>> _resolve(List<_Entry> entries) async {
    if (entries.isEmpty) return [];
    final metadata = {
      for (final meta in await _reading.getAllSurahMeta())
        int.parse(meta.index): meta,
    };
    final grouped = <int, List<_Entry>>{};
    for (final entry in entries) {
      final index = int.tryParse(entry.surahIndex);
      if (index != null) (grouped[index] ??= []).add(entry);
    }
    final result = <LikedAyahDisplay>[];
    for (final number in grouped.keys.toList()..sort()) {
      final meta = metadata[number];
      if (meta == null) continue;
      try {
        final surah = await _reading.getSurah(number.toString());
        final verses = {for (final v in surah.verses) v.verseNumber: v};
        final items = grouped[number]!
          ..sort((a, b) => a.verseNumber.compareTo(b.verseNumber));
        for (final item in items) {
          final verse = verses[item.verseNumber];
          if (verse == null) continue;
          result.add(
            LikedAyahDisplay(
              surahIndex: item.surahIndex,
              surahName: meta.titleEn,
              surahNameAr: meta.titleAr,
              verseNumber: verse.verseNumber,
              text: verse.text,
              translation: verse.translation,
              reciterId: item.reciterId,
            ),
          );
        }
      } catch (error) {
        log('Could not load saved verses in surah $number', error: error);
      }
    }
    return result;
  }
}
