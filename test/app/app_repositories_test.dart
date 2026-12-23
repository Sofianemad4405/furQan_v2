import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/features/khatmah/domain/khatmah_plans.dart';
import 'package:furqan/features/reading/domain/mushaf_text.dart';
import 'package:furqan/features/reading/domain/tajweed_words.dart';
import 'package:furqan/features/reading/domain/tafsir_downloads.dart';
import 'package:furqan/features/reading/domain/reciter_downloads.dart';
import 'package:furqan/features/listening/domain/reciter_catalog.dart';
import 'package:furqan/features/qibla/domain/qibla_direction.dart';
import 'package:furqan/features/home/domain/daily_worship.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/app/app_repositories.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/widgets/resume_journey_scope.dart';
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_interaction_repository.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/features/reading/presentation/cubit/matching_ayah_cubit.dart';
import 'package:furqan/features/settings/data/verse_library.dart';
import 'package:furqan/features/tafsir_books/domain/repositories/tafsir_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'routes share repositories and only resume observers rebuild on save',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await init();
      await setupLocator();
      final resume = sl<ResumeJourneyService>();
      addTearDown(() async {
        await sl<AppDatabase>().close();
        await sl.reset();
      });
      var readerBuilds = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: ResumeJourneyScope(
            service: resume,
            child: AppRepositories(
              child: Column(
                children: [
                  Builder(
                    builder: (context) {
                      readerBuilds++;
                      expect(ResumeJourneyScope.read(context), same(resume));
                      expect(
                        context.read<ReadingRepository>(),
                        same(sl<ReadingRepository>()),
                      );
                      expect(
                        context.read<VerseResources>(),
                        same(sl<VerseResources>()),
                      );
                      expect(
                        context.read<BookmarkRepository>(),
                        same(sl<BookmarkRepository>()),
                      );
                      expect(
                        context.read<TafsirRepository>(),
                        same(sl<TafsirRepository>()),
                      );
                      expect(
                        context.read<AzkarInteractionRepository>(),
                        same(sl<AzkarInteractionRepository>()),
                      );
                      return const SizedBox.shrink();
                    },
                  ),
                  Builder(
                    builder: (context) => Text(
                      '${ResumeJourneyScope.watch(context).qcfLastPage}',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final route = tester.element(find.byType(Column).first);
      expect(route.read<WorshipTasks>(), isA<WorshipTasks>());
      expect(route.read<QiblaDirection>(), isA<QiblaDirection>());
      expect(route.read<ReciterCatalog>(), same(route.read<ReciterCatalog>()));
      expect(route.read<ReciterDownloads>(), isA<ReciterDownloads>());
      expect(route.read<TafsirDownloads>(), isA<TafsirDownloads>());
      expect(route.read<MushafText>(), isA<MushafText>());
      expect(route.read<TajweedWords>(), isA<TajweedWords>());
      expect(route.read<KhatmahPlans>(), isA<KhatmahPlans>());
      final newSearch = route.read<SearchCubit Function()>();
      final first = newSearch();
      final second = newSearch();
      await first.close();
      expect(second.isClosed, isFalse);
      await second.close();
      await resume.saveQcfProgress(4, 1, pageNumber: 77);
      await tester.pump();
      expect(find.text('77'), findsOneWidget);
      expect(readerBuilds, 1);
      expect(sl<VerseLibrary>(), isA<VerseLibrary>());
      await sl<AuthCubit>().close();
      await sl<MatchingAyahCubit>().close();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
