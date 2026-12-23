import 'dart:async';
import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/features/search/data/repositories/search_repository.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'package:flutter_test/flutter_test.dart';

class Delayed extends Fake implements SearchRepository {
  final pages = <(String, bool, int)>[];
  final requests = <Completer<SearchResponse>>[];
  @override
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int limit = 20,
    int offset = 0,
  }) {
    pages.add((keyword, exactSearch, offset));
    final pending = Completer<SearchResponse>();
    requests.add(pending);
    return pending.future;
  }
}

class Result extends Fake implements SearchResponse {
  @override
  final data = Data();
}

class Data extends Fake implements SearchData {
  @override
  final ayahs = <SearchAyah>[Verse()];
  @override
  final count = 30;
}

class Verse extends Fake implements SearchAyah {}

void main() {
  test('Late search completion after close is harmless', () async {
    final repo = Delayed();
    final c = SearchCubit(repo);
    final first = c.search('بسم');
    await c.close();
    repo.requests.first.complete(Result());
    await first;
  });
  test('Latest search wins', () async {
    final repo = Delayed();
    final c = SearchCubit(repo);
    addTearDown(c.close);
    final first = c.search('بسم');
    final second = c.search('الرحمن');
    repo.requests.last.complete(Result());
    await second;
    expect((c.state as SearchSuccess).keyword, 'الرحمن');
    repo.requests.first.complete(Result());
    await first;
    expect((c.state as SearchSuccess).keyword, 'الرحمن');
  });
  for (final fail in [false, true]) {
    test('clear invalidates pending search (failure: $fail)', () async {
      final repo = Delayed();
      final c = SearchCubit(repo);
      addTearDown(c.close);
      final pending = c.search('بسم');
      c.clearSearch();
      if (fail) {
        repo.requests.single.completeError(StateError('failed'));
      } else {
        repo.requests.single.complete(Result());
      }
      await pending;
      expect(c.state, isA<SearchInitial>());
    });
    test('old page cannot modify newer results (failure: $fail)', () async {
      final repo = Delayed();
      final c = SearchCubit(repo);
      addTearDown(c.close);
      final first = c.search('الله');
      repo.requests.first.complete(Result());
      await first;
      final more = c.loadMore();
      final second = c.search('الله', exactSearch: true);
      repo.requests.last.complete(Result());
      await second;
      final latest = c.state;
      if (fail) {
        repo.requests[1].completeError(StateError('failed'));
      } else {
        repo.requests[1].complete(Result());
      }
      await more;
      expect(c.state, same(latest));
      expect((c.state as SearchSuccess).results, hasLength(1));
    });
  }
  test(
    'pagination uses independent snapshots and ignores completion after close',
    () async {
      final repo = Delayed();
      final c = SearchCubit(repo);
      final first = c.search('الله');
      repo.requests.single.complete(Result());
      await first;
      final initial = c.state as SearchSuccess;
      final more = c.loadMore();
      await c.loadMore();
      expect(repo.requests, hasLength(2));
      repo.requests.last.complete(Result());
      await more;
      expect(initial.results, hasLength(1));
      expect((c.state as SearchSuccess).results, hasLength(2));
      final last = c.loadMore();
      await c.close();
      repo.requests.last.complete(Result());
      await last;
    },
  );

  test(
    'a failed next page can retry at the same offset in exact mode',
    () async {
      final repo = Delayed();
      final c = SearchCubit(repo);
      addTearDown(c.close);
      final first = c.search('الله', exactSearch: true);
      repo.requests.single.complete(Result());
      await first;
      final previous = c.state;
      final more = c.loadMore();
      repo.requests.last.completeError(StateError('failed'));
      await more;
      expect(c.state, same(previous));
      final retry = c.loadMore();
      repo.requests.last.complete(Result());
      await retry;
      expect(repo.pages, [
        ('الله', true, 0),
        ('الله', true, 1),
        ('الله', true, 1),
      ]);
      expect((c.state as SearchSuccess).results, hasLength(2));
    },
  );
  test('an unsupported query supersedes a pending search', () async {
    final repo = Delayed();
    final c = SearchCubit(repo);
    addTearDown(c.close);
    final pending = c.search('بسم');
    c.showNotSupported();
    repo.requests.single.complete(Result());
    await pending;
    expect(c.state, isA<SearchNotSupported>());
  });
}
