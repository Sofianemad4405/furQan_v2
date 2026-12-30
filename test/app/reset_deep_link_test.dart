import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/app/app_repositories.dart';
import 'package:furqan/app/furqan.dart';
import 'package:furqan/app/user_blocs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/deep_link_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../localized_app.dart';

void main() {
  testWidgets(
    'a verse link received during reset waits for the new navigator',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      await init();
      await sl.unregister<AppDatabase>();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      sl.registerSingleton<AppDatabase>(db);
      await setupLocator();
      await sl<Prefs>().saveLandingShown(true);
      final messenger = tester.binding.defaultBinaryMessenger;
      const events = 'com.llfbandit.app_links/events';
      messenger.setMockMethodCallHandler(
        const MethodChannel(events),
        (_) async => null,
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('com.llfbandit.app_links/messages'),
        (_) async => null,
      );
      addTearDown(() async {
        DeepLinkService().dispose();
        await db.close();
        await sl.reset();
      });
      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('ar')],
          startLocale: const Locale('en'),
          saveLocale: false,
          path: 'assets/translations',
          assetLoader: TestTranslations(),
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => sl<ThemeCubit>()..init()),
              BlocProvider(create: (_) => sl<LocaleCubit>()),
            ],
            child: const AppRepositories(child: UserBlocs(child: Furqan())),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      DeepLinkService().init();
      await tester.pump();
      final previous = appNavigatorKey.currentState!;
      await resetUserDependencies();
      expect(appNavigatorKey.currentState, isNull);
      await messenger.handlePlatformMessage(
        events,
        const StandardMethodCodec().encodeSuccessEnvelope(
          'https://alfurrqan.me/ayah/2/255',
        ),
        (_) {},
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(previous.mounted, isFalse);
      final page = tester.widget<ModeSelectionScreen>(
        find.byType(ModeSelectionScreen),
      );
      expect((page.surahNumber, page.initialAyahNumber), (2, 255));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 4));
    },
  );
}
