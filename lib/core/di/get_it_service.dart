import 'package:furqan/features/reading/presentation/cubit/matching_ayah_cubit.dart';
import 'package:furqan/features/tafsir_books/domain/repositories/tafsir_repository.dart'
    as books;
import 'package:furqan/features/tafsir_books/data/data_sources/tafsir_local_data_source.dart'
    as books;
import 'package:furqan/features/tafsir_books/data/data_sources/tafsir_remote_data_source.dart'
    as books;
import 'package:furqan/features/tafsir_books/data/repositories/tafsir_repository_impl.dart'
    as books;
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/features/reading/presentation/verse_playback.dart';
import 'package:furqan/core/quran/surah_catalog.dart' show getVerseCount;
import 'dart:io';

import 'package:furqan/features/home/data/data_sources/daily_challenges_cache.dart';
import 'package:furqan/features/home/domain/home_repository.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/features/reading/domain/repo/reading_cache_data_source.dart';
import 'package:furqan/features/reading/data/data_source/cashing/reading_cashe_data_source_impl.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source_impl.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/transliteration_local_data_source.dart';
import 'package:furqan/features/reading/domain/repo/bookmark_repository.dart';
import 'package:furqan/features/reading/data/data_source/remote/reading_remote_data_source_abstract.dart';
import 'package:furqan/features/reading/data/data_source/remote/reading_remote_data_sourcec_impl.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/features/reading/data/repos/reading_repo_impl.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_local_data_source_impl.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_surah_use_case.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_verse_audio_usecase.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/toggle_verse_like_usecase.dart';
import 'package:furqan/features/tafsir/data/datasources/tafsir_local_data_source.dart';
import 'package:furqan/features/tafsir/data/repositories/tafsir_repository_impl.dart';
import 'package:furqan/features/tafsir/domain/repositories/tafsir_repository.dart';
import 'package:furqan/features/tafsir/presentation/cubit/tafsir_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart'
    as new_reading;
import 'package:furqan/core/network/adhkar_client.dart';
import 'package:furqan/core/network/dio_factory.dart';
import 'package:furqan/core/network/retrofit_client.dart';
import 'package:furqan/core/network/tafsir_client.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/core/services/place_search_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/settings/data/repos/preferences_repo_impl.dart';
import 'package:furqan/features/settings/domain/preferences_settings_repo.dart';
import 'package:furqan/features/settings/domain/profile_settings_repo.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/settings/data/repos/local_profile_settings_repo_impl.dart';
import 'package:furqan/features/stats/domain/repo/stats_repo.dart';
import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';

import 'package:furqan/features/reading/data/data_source/data/reading_data_source.dart';
import 'package:furqan/features/reading/data/repos/local_verse_resources.dart';
import 'package:furqan/core/user_progress/domain/user_progress_repo.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:furqan/core/services/resume_journey_service.dart';

// Achievement Engine import
import 'package:furqan/core/services/achievement_engine.dart';
import 'package:furqan/core/services/update_service.dart';

// Local Database imports
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:furqan/data/local/databases/daos/user_progress_dao.dart';
import 'package:furqan/data/local/databases/daos/user_daily_progress_dao.dart';
import 'package:furqan/data/local/databases/daos/user_daily_challenges_dao.dart';
import 'package:furqan/data/local/repos/local_user_progress_repo.dart';
import 'package:furqan/data/local/repos/local_home_repo.dart';
import 'package:furqan/data/local/repos/local_stats_repo.dart';

// Azkar feature imports
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_local_data_source.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_local_data_source_impl.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_remote_data_source.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_remote_data_source_impl.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_cache_data_source.dart';
import 'package:furqan/features/azkar_duaas/data/data_sources/azkar_cache_data_source_impl.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_repository.dart';
import 'package:furqan/features/azkar_duaas/data/repositories/azkar_repository_impl.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_cubit.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_interaction_repository.dart';
import 'package:furqan/features/azkar_duaas/data/repositories/azkar_interaction_repository_impl.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_interaction_cubit.dart';
import 'package:furqan/core/services/notification_service.dart';

// Mushaf Text View feature imports
import 'package:furqan/features/reading/data/repos/mushaf_text_repository.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';

// Tajweed Reading feature imports
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/reading/data/repos/tajweed_repository.dart';
import 'package:furqan/features/reading/presentation/cubit/tajweed_cubit.dart';

// Search feature imports
import 'package:furqan/features/search/data/data_source/normalized_search_data_source.dart';
import 'package:furqan/features/search/data/repositories/search_repository.dart';
import 'package:furqan/features/search/presentation/cubit/search_cubit.dart';

// Mosque Finder imports
import 'package:furqan/features/mosque_finder/data/datasources/mosque_remote_data_source.dart';
import 'package:furqan/features/mosque_finder/data/repositories/mosque_repository.dart';
import 'package:furqan/features/mosque_finder/presentation/cubit/mosque_cubit.dart';

// Khatmah feature imports
import 'package:furqan/features/khatmah/data/local/khatmah_local_storage.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';

// Local Tafsir feature imports
import 'package:furqan/features/reading/data/data_source/data/local_tafsir_data_source.dart';

// Discover feature imports
import 'package:furqan/features/discover/data/data_sources/discover_local_data_source.dart';
import 'package:furqan/features/discover/data/repositories/topic_repository_impl.dart';
import 'package:furqan/features/discover/domain/repositories/topic_repository.dart';
import 'package:furqan/features/discover/presentation/cubit/discover_cubit.dart';
import 'package:furqan/features/reading/data/data_source/local/matching_ayah_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/reading/domain/repo/matching_repo.dart';
import 'package:furqan/features/reading/data/repos/matching_repo_impl.dart';

import 'package:furqan/features/settings/data/verse_library.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core Services
  sl.registerLazySingleton<DioFactory>(() => DioFactory());
  sl.registerLazySingleton(() => sl<DioFactory>().getDio());

  // Singleton Audio Controller (Global)
  sl.registerLazySingleton<AudioCubit>(() => AudioCubit());

  sl.registerFactory(() {
    final recitations = sl<RecitationLocalDataSource>();
    return VersePlayback(
      player: AudioPlayer(),
      stopBackgroundAudio: sl<AudioCubit>().stop,
      verseCount: getVerseCount,
      resolve: (verse) async => (await recitations.getVerseAudioInfo(
        reciterId: verse.reciter.id,
        surahNumber: verse.surah,
        ayahNumber: verse.ayah,
      ))?.audioUrl,
    );
  });

  // Update Service
  sl.registerLazySingleton<UpdateService>(() => UpdateService());

  // Notification Service
  sl.registerLazySingleton<NotificationService>(() => NotificationService());

  // ========================================
  // LOCAL DATABASE (SQLite with Drift)
  // ========================================
  sl.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // Achievement Engine
  sl.registerLazySingleton<AchievementEngine>(
    () => AchievementEngine(sl<AppDatabase>()),
  );

  // API Clients
  sl.registerLazySingleton<ApiService>(
    () => ApiService(sl<DioFactory>().getDio()),
  );
  sl.registerLazySingleton<TafsirClient>(
    () => TafsirClient(sl<DioFactory>().getDio()),
  );
  sl.registerLazySingleton<AdhkarClient>(
    () => AdhkarClient(sl<DioFactory>().getDio()),
  );

  // Normalized Search Data Source (offline Quran search backed by Quraan.db)
  sl.registerLazySingleton<NormalizedSearchDataSource>(
    () => NormalizedSearchDataSource(quranDb: sl<QuranDbDataSource>()),
  );

  // Local Tafsir Data Source (offline tafsir)
  sl.registerLazySingleton<LocalTafsirDataSource>(
    () => LocalTafsirDataSource(),
  );

  // Transliteration Data Source
  sl.registerLazySingleton<TransliterationLocalDataSource>(
    () => TransliterationLocalDataSource(),
  );

  // Discover Data Source
  sl.registerLazySingleton<DiscoverLocalDataSource>(
    () => DiscoverLocalDataSource(),
  );

  // Data Sources
  sl.registerLazySingleton<ReadingDataSource>(
    () => ReadingDataSourceImpl(
      sl<ApiService>(),
      sl<LocalTafsirDataSource>(),
      sl<TransliterationLocalDataSource>(),
      sl<ReadingLocalDataSource>(),
    ),
  );

  // Repositories (non-user-specific)
  sl.registerLazySingleton<VerseResources>(
    () => LocalVerseResources(sl<ReadingDataSource>()),
  );

  sl.registerLazySingleton<SearchRepository>(
    () => SearchRepository(sl<NormalizedSearchDataSource>()),
  );

  // Discover Repository
  sl.registerLazySingleton<TopicRepository>(
    () => TopicRepositoryImpl(sl<DiscoverLocalDataSource>()),
  );

  // Quran Database Data Source (main Quran text from SQLite)
  sl.registerLazySingleton<QuranDbDataSource>(() => QuranDbDataSource());

  // Reading Local Data Source (uses QuranDbDataSource)
  sl.registerFactory(
    () => VerseLibrary(
      sl<ReadingLocalDataSource>(),
      sl<BookmarkRepository>(),
      sl<ReadingCacheDataSource>(),
    ),
  );
  sl.registerLazySingleton<ReadingLocalDataSource>(
    () => ReadingLocalDataSourceImpl(
      sl<QuranDbDataSource>(),
      sl<BookmarkRepository>(),
    ),
  );

  // Recitation Local Data Source (offline verse audio URLs from SQLite)
  sl.registerLazySingleton<RecitationLocalDataSource>(
    () => RecitationLocalDataSource(),
  );

  sl.registerLazySingleton<ReadingRemoteDataSource>(
    () => ReadingRemoteDataSourceImpl(sl<RecitationLocalDataSource>()),
  );
  sl.registerLazySingleton<Directory>(
    () => Directory("/storage/emulated/0/Download"),
  );
  sl.registerLazySingleton<ReadingCacheDataSource>(
    () => ReadingCacheDataSourceImpl(sl<Directory>()),
  );

  sl.registerLazySingleton<ReadingRepository>(
    () => ReadingRepositoryImpl(
      localDataSource: sl<ReadingLocalDataSource>(),
      remoteDataSource: sl<ReadingRemoteDataSource>(),
      cacheDataSource: sl<ReadingCacheDataSource>(),
    ),
  );

  // Reading Use Cases
  sl.registerLazySingleton<GetSurahUseCase>(
    () => GetSurahUseCase(sl<ReadingRepository>()),
  );

  sl.registerLazySingleton<GetVerseAudioUseCase>(
    () => GetVerseAudioUseCase(sl<ReadingRepository>()),
  );

  sl.registerLazySingleton<GetAllSurahMetaUseCase>(
    () => GetAllSurahMetaUseCase(sl<ReadingRepository>()),
  );

  // Matching Ayah Feature
  sl.registerLazySingleton<MatchingAyahLocalDataSource>(
    () => MatchingAyahLocalDataSource(),
  );
  sl.registerLazySingleton<MatchingRepository>(
    () => MatchingRepositoryImpl(sl<MatchingAyahLocalDataSource>()),
  );

  // Mushaf Text View feature
  sl.registerLazySingleton<MushafTextRepository>(
    () => MushafTextRepository(quranDb: sl<QuranDbDataSource>()),
  );
  sl.registerFactory<MushafTextCubit>(
    () => MushafTextCubit(repository: sl<MushafTextRepository>()),
  );

  // Tajweed Reading feature
  sl.registerLazySingleton<TajweedLocalDataSource>(
    () => TajweedLocalDataSource(),
  );
  sl.registerLazySingleton<TajweedRepository>(
    () => TajweedRepository(sl<TajweedLocalDataSource>()),
  );
  sl.registerFactory<TajweedCubit>(
    () => TajweedCubit(load: sl<TajweedRepository>().loadSurah),
  );

  // Mosque Finder
  sl.registerLazySingleton<MosqueRemoteDataSource>(
    () => MosqueRemoteDataSource(),
  );
  sl.registerLazySingleton<MosqueRepository>(
    () => MosqueRepository(sl<MosqueRemoteDataSource>()),
  );
  sl.registerFactory<MosqueCubit>(() => MosqueCubit(sl<MosqueRepository>().getNearestMosques));

  // Settings profile repository (LOCAL for fully local app)
  sl.registerLazySingleton<ProfileSettingsRepository>(
    () => LocalProfileSettingsRepositoryImpl(sl<SharedPreferences>()),
  );

  // Cubits (that don't depend on Prefs or SharedPreferences)

  // New Reading Cubit with clean architecture
  sl.registerFactory<new_reading.ReadingCubit>(
    () => new_reading.ReadingCubit(
      getSurahUseCase: sl<GetSurahUseCase>(),
      getVerseAudioUseCase: sl<GetVerseAudioUseCase>(),
      toggleVerseLikeUseCase: sl<ToggleVerseLikeUseCase>(),
    ),
  );
  sl.registerFactory<AuthCubit>(
    () => AuthCubit(
      prefs: sl<Prefs>(),
      clearData: sl<AppDatabase>().clearAllUserData,
      resetDependencies: resetUserDependencies,
    ),
  );
  sl.registerFactory(
    () => MatchingAyahCubit(
      matchingRepo: sl<MatchingRepository>(),
      reading: sl<ReadingRepository>(),
    ),
  );
  sl.registerLazySingleton<books.TafsirRepository>(
    () => books.TafsirRepositoryImpl(
      books.TafsirRemoteDataSource(),
      books.TafsirLocalDataSource(sl<SharedPreferences>()),
    ),
  );

  sl.registerLazySingleton<PrayerTimesCubit>(() => PrayerTimesCubit());
  sl.registerFactory<SearchCubit>(() => SearchCubit(sl<SearchRepository>()));

  // Discover Cubit
  sl.registerFactory<DiscoverCubit>(() => DiscoverCubit(sl<TopicRepository>()));

  // Tafsir Feature
  sl.registerLazySingleton<TafsirLocalDataSource>(
    () => TafsirLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<TafsirRepository>(
    () => TafsirRepositoryImpl(
      localDataSource: sl<TafsirLocalDataSource>(),
      readingLocalDataSource: sl<ReadingLocalDataSource>(),
    ),
  );
  sl.registerFactory<TafsirCubit>(
    () => TafsirCubit(repository: sl<TafsirRepository>()),
  );
}

/// Reset user dependencies for logout - clears all user-specific services
/// and re-initializes with 'local_user' for a fresh start
Future<void> resetUserDependencies() async {
  await setupUserDependencies('local_user');
}

/// Setup user-specific dependencies after login
/// This should be called after the user logs in to set up user-specific repositories
Future<void> setupUserDependencies(String userId) async {
  // Unregister previous user-specific dependencies if they exist
  if (sl.isRegistered<UserProgressRepository>()) {
    sl.unregister<UserProgressRepository>();
  }
  if (sl.isRegistered<HomeRepository>()) {
    sl.unregister<HomeRepository>();
  }
  if (sl.isRegistered<StatsRepository>()) {
    sl.unregister<StatsRepository>();
  }
  if (sl.isRegistered<UserProgressCubit>()) {
    sl.unregister<UserProgressCubit>();
  }
  if (sl.isRegistered<HomeCubit>()) {
    sl.unregister<HomeCubit>();
  }
  if (sl.isRegistered<StatsCubit>()) {
    sl.unregister<StatsCubit>();
  }
  if (sl.isRegistered<BookmarkRepository>()) {
    sl.unregister<BookmarkRepository>();
  }
  if (sl.isRegistered<ToggleVerseLikeUseCase>()) {
    sl.unregister<ToggleVerseLikeUseCase>();
  }
  if (sl.isRegistered<RecitersDataSource>()) {
    sl.unregister<RecitersDataSource>();
  }

  // ========================================
  // LOCAL REPOSITORIES (using SQLite)
  // ========================================
  final db = sl<AppDatabase>();

  // Register DAOs (or just pass them)
  final userProgressDao = UserProgressDao(db);
  final dailyProgressDao = UserDailyProgressDao(db);
  final challengesDao = UserDailyChallengesDao(db);

  // User Progress Repository (LOCAL)
  sl.registerLazySingleton<UserProgressRepository>(
    () => LocalUserProgressRepository(
      userProgressDao,
      dailyProgressDao,
      challengesDao,
      sl<AchievementEngine>(),
      userId,
    ),
  );

  // Home Repository (LOCAL)
  sl.registerLazySingleton<HomeRepository>(
    () => LocalHomeRepository(
      userProgressDao,
      dailyProgressDao,
      challengesDao,
      userId,
    ),
  );

  // Stats Repository (LOCAL)
  sl.registerLazySingleton<StatsRepository>(
    () => LocalStatsRepository(userProgressDao, dailyProgressDao, userId),
  );

  // User-specific Cubits
  sl.registerFactory<UserProgressCubit>(
    () => UserProgressCubit(sl<UserProgressRepository>()),
  );

  sl.registerFactory<HomeCubit>(() => HomeCubit(sl<HomeRepository>()));

  sl.registerLazySingleton<StatsCubit>(
    () => StatsCubit(sl<StatsRepository>(), sl<AchievementEngine>()),
  );

  // Liked Ayahs Local Data Source
  sl.registerLazySingleton<BookmarkRepository>(
    () => LikedAyahsLocalDataSourceImpl(userProgressDao, userId),
  );

  sl.registerLazySingleton<ToggleVerseLikeUseCase>(
    () => ToggleVerseLikeUseCase(sl<BookmarkRepository>()),
  );
  //register reciter datasource
  // RecitersDataSource
  sl.registerLazySingleton<RecitersDataSource>(() => RecitersDataSource());
}

Future<void> setupLocator() async {
  final prefs = await SharedPreferences.getInstance();

  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  sl.registerLazySingleton<LocationService>(
    () => LocationService(sl<SharedPreferences>()),
  );

  sl.registerLazySingleton<PlaceSearchService>(() => PlaceSearchService());

  // Daily Challenges Cache (still useful for caching)
  sl.registerLazySingleton<DailyChallengesCache>(
    () => DailyChallengesCacheImpl(sl<SharedPreferences>()),
  );

  sl.registerLazySingleton<ResumeJourneyService>(
    () => ResumeJourneyService(sl<SharedPreferences>()),
  );

  sl.registerLazySingleton(() => Prefs(prefs));

  // Cubits that depend on Prefs
  sl.registerLazySingleton<ThemeCubit>(() => ThemeCubit(sl<Prefs>()));
  sl.registerLazySingleton<LocaleCubit>(() => LocaleCubit(sl<Prefs>()));

  // Settings local repository (depends on SharedPreferences)
  sl.registerLazySingleton<SettingsLocalRepository>(
    () => SettingsLocalRepositoryImpl(sl<SharedPreferences>()),
  );

  // Settings cubit (depends on ProfileSettingsRepository, SettingsLocalRepository)
  sl.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(
      sl<ProfileSettingsRepository>(),
      sl<SettingsLocalRepository>(),
      sl<NotificationService>(),
    ),
  );

  // Azkar feature - Data Sources
  sl.registerLazySingleton<AzkarLocalDataSource>(
    () => AzkarLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<AzkarRemoteDataSource>(
    () => AzkarRemoteDataSourceImpl(dio: sl<DioFactory>().getDio()),
  );

  sl.registerLazySingleton<AzkarCacheDataSource>(
    () => AzkarCacheDataSourceImpl(sharedPreferences: sl<SharedPreferences>()),
  );

  // Azkar feature - Repository
  sl.registerLazySingleton<AzkarRepository>(
    () => AzkarRepositoryImpl(
      localDataSource: sl<AzkarLocalDataSource>(),
      remoteDataSource: sl<AzkarRemoteDataSource>(),
      cacheDataSource: sl<AzkarCacheDataSource>(),
    ),
  );

  // Azkar feature - Cubit
  sl.registerFactory<AzkarCubit>(
    () => AzkarCubit(repository: sl<AzkarRepository>()),
  );

  // Azkar Interaction
  sl.registerLazySingleton<AzkarInteractionRepository>(
    () => AzkarInteractionRepositoryImpl(),
  );

  sl.registerFactory<AzkarInteractionCubit>(
    () => AzkarInteractionCubit(
      interactionRepository: sl<AzkarInteractionRepository>(),
      azkarRepository: sl<AzkarRepository>(),
      notificationService: sl<NotificationService>(),
    ),
  );

  // Khatmah feature (independent from reading progress)
  sl.registerLazySingleton<KhatmahLocalStorage>(
    () => KhatmahLocalStorage(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<KhatmahCubit>(
    () => KhatmahCubit(sl<KhatmahLocalStorage>(), sl<NotificationService>()),
  );

  // Setup user dependencies for fully local mode
  await setupUserDependencies('local_user');
}
