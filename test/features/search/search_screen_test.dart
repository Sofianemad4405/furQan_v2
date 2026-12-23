import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'package:furqan/features/search/data/repositories/search_repository.dart';
import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/features/search/presentation/screens/search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../localized_app.dart';

class Repo extends Fake implements SearchRepository {
  final queries = <String>[];
  final responses = <Completer<SearchResponse>>[];
  @override
  Future<List<String>> getSearchHistory() async => [];
  @override
  Future<SearchResponse> search({
    required String keyword,
    bool exactSearch = false,
    int offset = 0,
    int limit = 20,
  }) {
    queries.add(keyword);
    final c = Completer<SearchResponse>();
    responses.add(c);
    return c.future;
  }
}

void main() {
  for (final lang in ['en', 'ar']) {
    testWidgets('clear, replace and leave search before completion in $lang', (
      t,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      final repo = Repo();
      final c = SearchCubit(repo);
      await t.pumpWidget(
        localizedApp(
          BlocProvider(create: (_) => c, child: const SearchScreen()),
          language: lang,
        ),
      );
      await t.pumpAndSettle();
      final field = find.byType(TextField);
      await t.enterText(field, 'بسم');
      await t.pump();
      await t.tap(find.byIcon(Icons.close_rounded));
      await t.pump(const Duration(milliseconds: 600));
      expect(repo.queries, isEmpty);
      await t.enterText(field, 'الرحمن');
      await t.pump(const Duration(milliseconds: 550));
      expect(repo.queries, ['الرحمن']);
      await t.enterText(field, 'الله');
      repo.responses.first.completeError(StateError('late'));
      await t.pump(const Duration(milliseconds: 100));
      expect(c.state, isA<SearchInitial>());
      await t.pump(const Duration(milliseconds: 500));
      expect(repo.queries, ['الرحمن', 'الله']);
      await t.pumpWidget(const SizedBox());
      expect(c.isClosed, true);
      repo.responses.last.completeError(StateError('closed'));
      await t.pump();
      expect(t.takeException(), isNull);
    });
  }
}
