import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/widgets/resume_journey_scope.dart';
import 'package:furqan/features/resume_journey/presentation/screens/resume_journey_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

class _Surahs extends Fake implements GetAllSurahMetaUseCase {
  @override
  Future<List<SurahMeta>> call() async => [];
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('resume heading fits a narrow phone in $language', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      final service = ResumeJourneyService(
        await SharedPreferences.getInstance(),
      );
      addTearDown(service.dispose);
      await service.saveQcfProgress(2, 1, pageNumber: 2);
      tester.view.physicalSize = const Size(320, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        localizedApp(
          ResumeJourneyScope(
            service: service,
            child: RepositoryProvider<GetAllSurahMetaUseCase>.value(
              value: _Surahs(),
              child: const ResumeJourneyScreen(),
            ),
          ),
          language: language,
          scale: 1.5,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('resume_your_journey'.tr()), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
