import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_surah.dart';
import 'package:furqan/features/reading/domain/entities/similar_ayah_model.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/tajweed_surah.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';
import 'package:furqan/features/reading/domain/mushaf_text.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import 'package:furqan/features/reading/domain/repo/matching_repo.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_surah_use_case.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_verse_audio_usecase.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/toggle_verse_like_usecase.dart';
import 'package:furqan/features/reading/presentation/cubit/matching_ayah_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/tajweed_cubit.dart';

class _Reading extends Fake implements ReadingRepository {
  final first = Completer<Surah>();
  @override
  Future<Surah> getSurah(String surahIndex) async =>
      surahIndex == '001' ? first.future : _surah(surahIndex);
}

Surah _surah(String index) => Surah(
  index: index,
  name: index,
  count: 3,
  verses: List.generate(
    3,
    (i) => Verse(verseNumber: i + 1, text: '', translation: '', isLiked: false),
  ),
);

class _Bookmarks extends Fake implements BookmarkRepository {}

ReadingCubit _reader(_Reading repo) => ReadingCubit(
  getSurahUseCase: GetSurahUseCase(repo),
  getVerseAudioUseCase: GetVerseAudioUseCase(repo),
  toggleVerseLikeUseCase: ToggleVerseLikeUseCase(_Bookmarks()),
);

class _Text extends Fake implements MushafText {
  final pending = Completer<List<MushafTextSurah>>();
  @override
  Future<List<MushafTextSurah>> loadAllSurahs() => pending.future;
}

class _Matches extends Fake implements MatchingRepository {
  final pending = Completer<List<SimilarAyahModel>>();
  @override
  Future<List<SimilarAyahModel>> getSimilarAyahs(int surahNo, int ayahNo) =>
      pending.future;
}

void main() {
  test('late surah cannot replace a newer choice', () async {
    final repo = _Reading();
    final cubit = _reader(repo);
    addTearDown(cubit.close);
    final first = cubit.loadSurah('001');
    await cubit.loadSurah('002');
    repo.first.complete(_surah('001'));
    await first;
    expect(cubit.state.surah?.index, '002');
  });

  test(
    'initial ayah applies once and switching surahs starts at verse one',
    () async {
      final cubit = _reader(_Reading());
      addTearDown(cubit.close);
      await cubit.loadSurah('002', initialAyahNumber: 3);
      expect(cubit.state.currentVerse?.verseNumber, 3);
      cubit.goToVerse(0);
      expect(cubit.state.currentVerse?.verseNumber, 1);
      await cubit.loadSurah('003');
      expect(cubit.state.currentVerse?.verseNumber, 1);
    },
  );

  test('changing surah keeps selected reciter', () async {
    final cubit = _reader(_Reading())..setReciter('chosen');
    addTearDown(cubit.close);
    await cubit.loadSurah('002');
    expect(cubit.state.currentReciterId, 'chosen');
  });

  test('closing text reader during load ignores late failure', () async {
    final repo = _Text();
    final cubit = MushafTextCubit(repository: repo);
    final result = cubit.loadSurah(surahNumber: 1);
    await cubit.close();
    repo.pending.completeError(StateError('offline'));
    await result;
  });

  test('closing tajweed reader during load ignores late response', () async {
    final pending = Completer<TajweedSurah?>();
    final cubit = TajweedCubit(load: (_) => pending.future);
    final result = cubit.loadSurah(surahNumber: 1);
    await cubit.close();
    pending.complete(null);
    await result;
  });

  test('closing matching sheet during load ignores late response', () async {
    final repo = _Matches();
    final cubit = MatchingAyahCubit(matchingRepo: repo, reading: _Reading());
    final result = cubit.loadSimilarAyahs(1, 1);
    await cubit.close();
    repo.pending.complete([]);
    await result;
  });
}
