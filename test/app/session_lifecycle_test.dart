import 'dart:async';
import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/app/account_preferences.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import '../localized_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_interaction_repository.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_repository.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_interaction_cubit.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SlowAzkarInteractionRepo extends Fake
    implements AzkarInteractionRepository {
  final completer = Completer<List<int>>();
  @override
  Future<List<int>> getFavorites() => completer.future;
  @override
  Future<List<Never>> getReminders() async => [];
}

class _StubAzkarRepo extends Fake implements AzkarRepository {}

Future<void> _initMemoryDi() async {
  SharedPreferences.setMockInitialValues({});
  await init();
  await sl.unregister<AppDatabase>();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  sl.registerSingleton<AppDatabase>(db);
  await db.customSelect('SELECT 1').get();
  await setupLocator();
}

Future<void> _tearDownMemoryDi() async {
  if (sl.isRegistered<AppDatabase>()) {
    await sl<AppDatabase>().close();
  }
  await sl.reset();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Session loads finishing after disposal', () {
    setUp(_initMemoryDi);
    tearDown(_tearDownMemoryDi);

    test('HomeCubit.loadHome() ignores completion after close', () async {
      final cubit = sl<HomeCubit>();
      final f = cubit.loadHome();
      await cubit.close();
      await expectLater(f, completes);
    });

    test('UserProgressCubit.load() ignores completion after close', () async {
      final cubit = sl<UserProgressCubit>();
      final f = cubit.load();
      await cubit.close();
      await expectLater(f, completes);
    });

    test('StatsCubit.loadStats() ignores completion after close', () async {
      final cubit = sl<StatsCubit>();
      final f = cubit.loadStats();
      await cubit.close();
      await expectLater(f, completes);
    });

    test(
      'SettingsCubit.loadSettings() ignores completion after close',
      () async {
        final cubit = sl<SettingsCubit>();
        final f = cubit.loadSettings();
        await cubit.close();
        await expectLater(f, completes);
      },
    );

    test('ReadingCubit.loadSurah() ignores completion after close', () async {
      final cubit = sl<ReadingCubit>();
      final f = cubit.loadSurah('001');
      await cubit.close();
      await expectLater(f, completes);
    });

    test(
      'AzkarInteractionCubit.loadData() ignores completion after close',
      () async {
        final slowRepo = _SlowAzkarInteractionRepo();
        final cubit = AzkarInteractionCubit(
          interactionRepository: slowRepo,
          azkarRepository: _StubAzkarRepo(),
          notificationService: sl<NotificationService>(),
        );
        final f = cubit.loadData(locale: 'en');
        await cubit.close();
        slowRepo.completer.complete(const <int>[]);
        await expectLater(f, completes);
      },
    );
  });

  test('clearing preferences resets live effects', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = Prefs(await SharedPreferences.getInstance());
    await prefs.saveAnimationsEnabled(true);
    await prefs.saveDecorationsEnabled(true);
    await prefs.clear();
    expect(Prefs.animationsNotifier.value, isFalse);
    expect(Prefs.decorationsNotifier.value, isFalse);
  });

  testWidgets('deletion restores the default theme and device locale', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'theme_mode': 'light',
      'locale': 'ar',
    });
    await EasyLocalization.ensureInitialized();
    final prefs = Prefs(await SharedPreferences.getInstance());
    final theme = ThemeCubit(prefs)..init();
    final locale = LocaleCubit(prefs);
    final auth = AuthCubit(
      prefs: prefs,
      clearData: () async {},
      resetDependencies: () async {},
    );
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('ar')],
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('ar'),
        path: 'assets/translations',
        assetLoader: TestTranslations(),
        child: MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => auth),
            BlocProvider(create: (_) => theme),
            BlocProvider(create: (_) => locale),
          ],
          child: const AccountPreferences(child: SizedBox()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(theme.state, ThemeMode.light);
    expect(locale.state.languageCode, 'ar');
    await auth.deleteAccount();
    await tester.pumpAndSettle();
    expect(theme.state, ThemeMode.dark);
    expect(locale.state.languageCode, 'en');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
