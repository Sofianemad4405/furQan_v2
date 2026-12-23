import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import 'package:furqan/features/reading/presentation/reader_bookmarks.dart';
import 'package:flutter_test/flutter_test.dart';

class Marks extends Fake implements BookmarkRepository {
  final initial = Completer<Map<String, List<int>>>();
  @override
  Future<Map<String, List<int>>> getLikedAyahs() => initial.future;
  @override
  Future<Map<String, List<int>>> toggleAyahLike({
    required String surahIndex,
    required int verseNumber,
  }) async => {
    surahIndex: [verseNumber],
  };
}

class Reader extends StatefulWidget {
  const Reader({super.key});
  @override
  State<Reader> createState() => ReaderState();
}

class ReaderState extends State<Reader> with ReaderBookmarks<Reader> {
  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  testWidgets('Late bookmark load cannot overwrite a newer toggle', (t) async {
    final repo = Marks();
    final key = GlobalKey<ReaderState>();
    await t.pumpWidget(
      RepositoryProvider<BookmarkRepository>.value(
        value: repo,
        child: Reader(key: key),
      ),
    );
    final state = key.currentState!;
    final loading = state.loadBookmarks();
    expect(await state.toggleBookmark(2, 255), true);
    repo.initial.complete({});
    await loading;
    expect(state.isBookmarked(2, 255), true);
  });
}
