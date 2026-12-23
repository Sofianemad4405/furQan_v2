import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';

/// A reader only needs the verse identifiers for highlighting and actions.
mixin ReaderBookmarks<T extends StatefulWidget> on State<T> {
  late final _repository = context.read<BookmarkRepository>();
  int _revision = 0;
  Set<String> _ids = const {};
  Set<String>? get bookmarkedVerseIds => _ids.isEmpty ? null : _ids;

  bool isBookmarked(int surah, int verse) => _ids.contains('$surah:$verse');

  void _apply(Map<String, List<int>> entries) {
    if (!mounted) return;
    setState(() {
      _ids = {
        for (final entry in entries.entries)
          for (final verse in entry.value) '${entry.key}:$verse',
      };
    });
  }

  Future<void> loadBookmarks() async {
    final revision = _revision;
    final entries = await _repository.getLikedAyahs();
    if (revision == _revision) _apply(entries);
  }

  Future<bool> toggleBookmark(int surah, int verse) async {
    final entries = await _repository.toggleAyahLike(
      surahIndex: surah.toString(),
      verseNumber: verse,
    );
    // The serialized write returned a newer snapshot than any pending read.
    _revision++;
    _apply(entries);
    return isBookmarked(surah, verse);
  }
}
