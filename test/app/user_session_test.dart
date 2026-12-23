import 'package:drift/native.dart';
import 'package:furqan/app/furqan.dart';
import 'package:furqan/app/user_blocs.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/app/app_repositories.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:furqan/features/listening/domain/reciter_catalog.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_surah_use_case.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/features/settings/domain/saved_verses.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await init();
    await sl.unregister<AppDatabase>();
    sl.registerSingleton<AppDatabase>(
      AppDatabase.forTesting(NativeDatabase.memory()),
    );
    await setupLocator();
  });
  tearDown(() async {
    await sl<AppDatabase>().close();
    await sl.reset();
  });

  testWidgets('mounted routes refresh user services even on same-ID reset', (
    tester,
  ) async {
    await tester.pumpWidget(const AppRepositories(child: SizedBox()));
    BuildContext getRoute() => tester.element(find.byType(SizedBox));
    for (final change in [
      () => setupUserDependencies('other'),
      resetUserDependencies,
      resetUserDependencies,
    ]) {
      final bookmarks = getRoute().read<BookmarkRepository>();
      final saved = getRoute().read<SavedVerses>();
      final catalog = getRoute().read<ReciterCatalog>();
      await change();
      await tester.pump();
      expect(
        getRoute().read<BookmarkRepository>(),
        same(sl<BookmarkRepository>()),
      );
      expect(getRoute().read<BookmarkRepository>(), isNot(same(bookmarks)));
      expect(getRoute().read<SavedVerses>(), isNot(same(saved)));
      expect(getRoute().read<ReciterCatalog>(), same(catalog));
    }
    await tester.pumpWidget(const SizedBox());
  });

  test('reading use cases cannot retain the previous bookmark store', () async {
    final reading = sl<ReadingRepository>();
    final resources = sl<VerseResources>();
    final surah = sl<GetSurahUseCase>();
    await setupUserDependencies('reader-b');
    expect(sl<ReadingRepository>(), isNot(same(reading)));
    expect(sl<VerseResources>(), isNot(same(resources)));
    expect(sl<GetSurahUseCase>(), isNot(same(surah)));
    expect(sl<GetSurahUseCase>().repository, same(sl<ReadingRepository>()));
  });

  test(
    'account changes isolate bookmark writes and deletion clears local data',
    () async {
      final local = sl<BookmarkRepository>();
      await local.toggleAyahLike(surahIndex: '4', verseNumber: 1);
      await setupUserDependencies('other');
      final other = sl<BookmarkRepository>();
      expect(await other.getLikedAyahs(), isEmpty);
      await other.toggleAyahLike(surahIndex: '4', verseNumber: 2);
      await resetUserDependencies();
      expect(await sl<BookmarkRepository>().getLikedAyahs(), {
        '4': [1],
      });
      expect(await other.getLikedAyahs(), {
        '4': [2],
      });
      final auth = sl<AuthCubit>();
      addTearDown(auth.close);
      await auth.deleteAccount();
      expect(auth.state, isA<DeleteAccountSuccess>());
      expect(await sl<BookmarkRepository>().getLikedAyahs(), isEmpty);
      expect(await other.getLikedAyahs(), isEmpty);
    },
  );

  testWidgets(
    'switching account drops pushed routes and closes old controllers',
    (tester) async {
      await tester.pumpWidget(
        AppRepositories(
          child: UserBlocs(
            child: Builder(
              builder: (_) => MaterialApp(
                navigatorKey: appNavigatorKey,
                home: const Scaffold(body: Text('home')),
              ),
            ),
          ),
        ),
      );
      final home = tester.element(find.text('home'));
      final reading = home.read<ReadingCubit>();
      final settings = home.read<SettingsCubit>();
      final stats = home.read<StatsCubit>();
      appNavigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('old reader')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('old reader'), findsOneWidget);
      await setupUserDependencies('next');
      await tester.pumpAndSettle();
      expect(find.text('old reader'), findsNothing);
      expect(appNavigatorKey.currentState!.canPop(), isFalse);
      expect(reading.isClosed, isTrue);
      expect(settings.isClosed, isTrue);
      expect(stats.isClosed, isTrue);
      final next = tester.element(find.text('home'));
      expect(next.read<SettingsCubit>().isClosed, isFalse);
      expect(
        next.read<ReadingCubit>().toggleVerseLikeUseCase.repository,
        same(next.read<BookmarkRepository>()),
      );
      expect(next.read<StatsCubit>().isClosed, isFalse);
      await tester.pumpWidget(const SizedBox());
    },
  );
  test('rapid reader swaps retire all earlier GetIt scopes', () async {
    final old = <String>[];
    final instances = <BookmarkRepository>{};
    for (var batch = 0; batch < 10; batch++) {
      final work = <Future<void>>[];
      for (var i = 0; i < 10; i++) {
        old.add(sl.currentScopeName!);
        work.add(setupUserDependencies('reader-$batch-$i'));
        instances.add(sl<BookmarkRepository>());
      }
      await Future.wait(work);
    }
    expect(instances, hasLength(100));
    expect(old.where(sl.hasScope), isEmpty);
    expect(sl<BookmarkRepository>(), same(instances.last));
  });
}
