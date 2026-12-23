import 'package:furqan/app/app_repositories.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/app/furqan.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/features/landing/presentation/landing.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_page_controls.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../localized_app.dart';

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'new $language installation resolves direction and restores system bars after reading',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = Prefs(await SharedPreferences.getInstance());
        sl.registerSingleton(prefs);
        sl.registerSingleton(
          ResumeJourneyService(await SharedPreferences.getInstance()),
        );
        sl.registerSingleton(RecitersDataSource());
        addTearDown(sl.reset);
        await EasyLocalization.ensureInitialized();
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.reset);
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('com.llfbandit.app_links/events'),
          (call) async => null,
        );
        await tester.pumpWidget(
          EasyLocalization(
            supportedLocales: const [Locale('en'), Locale('ar')],
            startLocale: Locale(language),
            saveLocale: false,
            path: 'assets/translations',
            assetLoader: TestTranslations(),
            child: MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => ThemeCubit(prefs)..init()),
                BlocProvider(create: (_) => LocaleCubit(prefs)),
              ],
              child: const AppRepositories(child: Furqan()),
            ),
          ),
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
        final context = tester.element(find.byType(LandingPage));
        expect(context.locale.languageCode, language);
        expect(
          Directionality.of(context),
          language == 'en' ? TextDirection.ltr : TextDirection.rtl,
        );
        expect(context.read<LocaleCubit>().state.languageCode, language);
        Brightness? icons() =>
            SystemChrome.latestStyle?.statusBarIconBrightness;
        expect(icons(), Brightness.light);
        appNavigatorKey.currentState!.push(
          MaterialPageRoute<void>(
            builder: (_) => const MushafSystemBars(
              background: Colors.white,
              child: ColoredBox(color: Colors.white),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(icons(), Brightness.dark);
        appNavigatorKey.currentState!.pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump();
        expect(icons(), Brightness.light);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
