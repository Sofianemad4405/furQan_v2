import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/widgets/adaptive_navigation.dart';
import 'package:furqan/features/home/presentation/widgets/week_row.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/screens/reading_landing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

class _Surahs extends Fake implements GetAllSurahMetaUseCase {
  final result = Completer<List<SurahMeta>>();
  int calls = 0;

  @override
  Future<List<SurahMeta>> call() {
    calls++;
    return result.future;
  }
}

void main() {
  for (final language in ['ar', 'en']) {
    testWidgets(
      'dates, navigation and reading actions fit at 150% in $language',
      (tester) async {
        SharedPreferences.setMockInitialValues({'locale': language});
        await EasyLocalization.ensureInitialized();
        final prefs = await SharedPreferences.getInstance();
        final resume = ResumeJourneyService(prefs);
        sl.registerSingleton(resume);
        final surahs = _Surahs();
        sl.registerSingleton<GetAllSurahMetaUseCase>(surahs);
        addTearDown(sl.reset);
        tester.view.physicalSize = const Size(360, 740);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          localizedApp(
            BlocProvider(
              create: (_) => LocaleCubit(Prefs(prefs)),
              child: AdaptiveNavigation(
                currentIndex: 0,
                onTabChanged: (_) {},
                content: Column(
                  children: [
                    WeekRow(
                      isDark: true,
                      days: List.filled(7, ''),
                      currentWeekday: DateTime.now().weekday,
                      textColor: Colors.white,
                      subColor: Colors.grey,
                    ),
                    const Expanded(child: ReadingLandingScreen()),
                  ],
                ),
              ),
            ),
            language: language,
            scale: 1.5,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        for (final tab in navTabs) {
          final label = find.text(tab.labelKey.tr());
          expect(
            tester.widget<Text>(label).overflow,
            isNot(TextOverflow.ellipsis),
          );
          expect(label.hitTestable(), findsOneWidget);
        }
        final dates = find.descendant(
          of: find.byType(WeekRow),
          matching: find.textContaining('·'),
        );
        expect(tester.widget<Text>(dates).maxLines, isNull);
        expect(
          tester.widget<Text>(find.text('reading_journey_desc'.tr())).maxLines,
          isNull,
        );
        for (final hasProgress in [false, true]) {
          if (hasProgress) await resume.saveQcfProgress(4, 1, pageNumber: 77);
          await tester.pumpAndSettle();
          final choose = find.text('reading_choose_surah_btn'.tr());
          await tester.scrollUntilVisible(
            choose,
            100,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.drag(
            find.byType(ReadingLandingScreen),
            const Offset(0, -600),
          );
          await tester.pumpAndSettle();
          expect(choose.hitTestable(), findsOneWidget);
          final button = find.ancestor(
            of: choose,
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          );
          expect(tester.getSize(button).height, greaterThanOrEqualTo(48));
          expect(
            tester.getSize(choose).height,
            lessThanOrEqualTo(tester.getSize(button).height),
          );
        }

        expect(surahs.calls, 0);
        final choose = find.text('reading_choose_surah_btn'.tr());
        await tester.tap(choose);
        await tester.tap(choose);
        expect(surahs.calls, 1);
        await tester.pumpWidget(const SizedBox.shrink());
        surahs.result.complete([
          SurahMeta(
            index: '004',
            count: 176,
            place: 'Medina',
            type: 'Madaniyah',
            title: "An-Nisaa'",
            titleAr: 'النساء',
            titleEn: 'The Women',
          ),
        ]);
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
