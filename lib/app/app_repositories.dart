import 'package:furqan/features/settings/data/verse_library.dart';
import 'package:furqan/features/settings/domain/saved_verses.dart';
import 'package:furqan/features/hadith/domain/hadith_reading.dart';
import 'package:furqan/features/home/data/daily_worship_store.dart';
import 'package:furqan/features/home/domain/daily_worship.dart';
import 'package:furqan/features/reading/domain/tajweed_words.dart';
import 'package:furqan/features/qibla/domain/qibla_direction.dart';
import 'package:furqan/features/reading/domain/reciter_downloads.dart';
import 'package:furqan/features/reading/domain/tafsir_downloads.dart';
import 'package:furqan/features/khatmah/domain/khatmah_plans.dart';
import 'package:furqan/features/reading/domain/mushaf_text.dart';
import 'package:furqan/features/listening/domain/reciter_catalog.dart';
import 'package:furqan/features/reading/presentation/verse_playback.dart';
import 'package:furqan/features/reading/presentation/cubit/tajweed_cubit.dart';
import 'package:furqan/features/tafsir/presentation/cubit/tafsir_cubit.dart';
import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/mosque_finder/presentation/cubit/mosque_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/matching_ayah_cubit.dart';
import 'package:furqan/features/discover/presentation/cubit/discover_cubit.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/ramadan_admonition/data/datasources/admonition_local_data_source.dart';
import 'package:furqan/features/ramadan_admonition/presentation/cubit/admonition_cubit.dart';
import 'package:furqan/features/ramadan/data/datasources/ramadan_local_data_source.dart';
import 'package:furqan/features/ramadan/presentation/cubit/ramadan_cubit.dart';
import 'package:furqan/core/services/hadith_download_service.dart';
import 'package:furqan/features/hadith/data/repositories/hadith_repository.dart';
import 'package:furqan/features/hadith/presentation/cubit/ahadith_cubit.dart';
import 'package:furqan/features/hadith/data/services/hadith_explanation_service.dart';
import 'package:furqan/core/services/adhan_service.dart';
import 'package:furqan/core/services/prayer_notification_service.dart';
import 'package:furqan/features/qibla/data/qibla_service.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_surah_use_case.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import 'package:furqan/features/tafsir_books/domain/repositories/tafsir_repository.dart';
import 'package:furqan/features/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/core/services/place_search_service.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/services/update_service.dart';
import 'package:furqan/core/services/achievement_engine.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/data/data_source/data/local_tafsir_data_source.dart';
import 'package:furqan/features/khatmah/data/local/khatmah_local_storage.dart';
import 'package:furqan/features/reading/data/repos/mushaf_text_repository.dart';
import 'package:furqan/features/reading/domain/repo/reading_cache_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_interaction_repository.dart';

/// Rebuild the provider tree and its routes when the reader changes.
/// The app-wide services resolved by the new providers retain their identity.
class AppRepositories extends StatelessWidget {
  const AppRepositories({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: userSession,
    builder: (_, generation, _) => _providers(generation),
  );

  Widget _providers(int generation) => MultiRepositoryProvider(
    key: ValueKey(generation),
    providers: [
      RepositoryProvider<SavedVerses>(create: (_) => sl<VerseLibrary>()),
      RepositoryProvider(create: (_) => sl<SharedPreferences>()),
      RepositoryProvider<WorshipTasks>(
        create: (context) =>
            DailyWorshipStore(context.read<SharedPreferences>()),
      ),
      RepositoryProvider(create: (_) => sl<LocationService>()),
      RepositoryProvider<QiblaDirection>(
        create: (context) => QiblaService(context.read<SharedPreferences>()),
      ),
      RepositoryProvider(create: (_) => PrayerNotificationService()),
      RepositoryProvider(create: (_) => AdhanService()),
      RepositoryProvider<HadithReading>(
        create: (_) => HadithExplanationService(),
      ),
      // Provide factories so BlocProvider and reader routes own disposal.
      RepositoryProvider<AhadithCubit Function()>(
        create: (_) =>
            () => AhadithCubit(
              repository: HadithRepository(),
              downloadService: HadithDownloadService.instance,
            ),
      ),
      RepositoryProvider<RamadanCubit Function()>(
        create: (_) =>
            () => RamadanCubit(RamadanLocalDataSource().loadAllCategories),
      ),
      RepositoryProvider<AdmonitionCubit Function()>(
        create: (_) =>
            () =>
                AdmonitionCubit(AdmonitionLocalDataSource().loadAllAdmonitions),
      ),
      RepositoryProvider<AzkarCubit Function()>(
        create: (_) =>
            () => sl<AzkarCubit>(),
      ),
      RepositoryProvider<DiscoverCubit Function()>(
        create: (_) =>
            () => sl<DiscoverCubit>(),
      ),
      RepositoryProvider<MatchingAyahCubit Function()>(
        create: (_) =>
            () => sl<MatchingAyahCubit>(),
      ),
      RepositoryProvider<MosqueCubit Function()>(
        create: (_) =>
            () => sl<MosqueCubit>(),
      ),
      RepositoryProvider<MushafTextCubit Function()>(
        create: (_) =>
            () => sl<MushafTextCubit>(),
      ),
      RepositoryProvider<SearchCubit Function()>(
        create: (_) =>
            () => sl<SearchCubit>(),
      ),
      RepositoryProvider<TafsirCubit Function()>(
        create: (_) =>
            () => sl<TafsirCubit>(),
      ),
      RepositoryProvider<TajweedCubit Function()>(
        create: (_) =>
            () => sl<TajweedCubit>(),
      ),
      RepositoryProvider<VersePlayback Function()>(
        create: (_) =>
            () => sl<VersePlayback>(),
      ),

      RepositoryProvider(create: (_) => sl<Prefs>()),
      RepositoryProvider(create: (_) => sl<GetAllSurahMetaUseCase>()),
      RepositoryProvider(create: (_) => sl<GetSurahUseCase>()),
      RepositoryProvider(create: (_) => sl<ReadingRepository>()),
      RepositoryProvider(create: (_) => sl<VerseResources>()),
      RepositoryProvider(create: (_) => sl<BookmarkRepository>()),
      RepositoryProvider(create: (_) => sl<TafsirRepository>()),
      RepositoryProvider<ReciterCatalog>(
        create: (_) => sl<RecitersDataSource>(),
      ),
      RepositoryProvider(create: (_) => sl<PlaceSearchService>()),
      RepositoryProvider(create: (_) => sl<NotificationService>()),
      RepositoryProvider(create: (_) => sl<UpdateService>()),
      RepositoryProvider(create: (_) => sl<AchievementEngine>()),
      RepositoryProvider<ReciterDownloads>(
        create: (_) => sl<RecitationLocalDataSource>(),
      ),
      RepositoryProvider<TafsirDownloads>(
        create: (_) => sl<LocalTafsirDataSource>(),
      ),
      RepositoryProvider<KhatmahPlans>(
        create: (_) => sl<KhatmahLocalStorage>(),
      ),
      RepositoryProvider<MushafText>(create: (_) => sl<MushafTextRepository>()),
      RepositoryProvider(create: (_) => sl<ReadingCacheDataSource>()),
      RepositoryProvider<TajweedWords>(
        create: (_) => sl<TajweedLocalDataSource>(),
      ),
      RepositoryProvider(create: (_) => sl<AzkarInteractionRepository>()),
    ],
    child: child,
  );
}
