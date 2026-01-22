import 'dart:io';

import 'package:furqan/dumb/home/data/data_sources/daily_challenges_cache.dart';
import 'package:furqan/dumb/home/data/repo/home_repo_abstract.dart';
import 'package:furqan/dumb/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/dumb/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';
import 'package:furqan/dumb/reading/data/data_source/cashing/reading_cashe_data_source_impl.dart';
import 'package:furqan/dumb/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/dumb/reading/data/data_source/local/reading_local_data_source_impl.dart';
import 'package:furqan/dumb/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/dumb/reading/data/data_source/remote/liked_ayahs_remote_data_source.dart';
import 'package:furqan/dumb/reading/data/data_source/remote/liked_ayahs_remote_data_source_impl.dart';
import 'package:furqan/dumb/reading/data/data_source/remote/reading_remote_data_source_abstract.dart';
import 'package:furqan/dumb/reading/data/data_source/remote/reading_remote_data_sourcec_impl.dart';
import 'package:furqan/dumb/reading/data/repos/reading_repo_impl.dart';
import 'package:furqan/dumb/reading/domain/repo/reading_repo.dart';
import 'package:furqan/dumb/reading/data/data_source/local/liked_ayahs_local_data_source_impl.dart';
import 'package:furqan/dumb/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/dumb/reading/domain/repo/use_cases/get_surah_use_case.dart';
import 'package:furqan/dumb/reading/domain/repo/use_cases/get_verse_audio_usecase.dart';
import 'package:furqan/dumb/reading/domain/repo/use_cases/toggle_verse_like_usecase.dart';
import 'package:furqan/features/tafsir/data/datasources/tafsir_local_data_source.dart';
import 'package:furqan/features/tafsir/data/repositories/tafsir_repository_impl.dart';
import 'package:furqan/features/tafsir/domain/repositories/tafsir_repository.dart';
import 'package:furqan/features/tafsir/presentation/cubit/tafsir_cubit.dart';
import 'package:furqan/dumb/reading/presentation/cubit/reading_cubit.dart'
    as new_reading;
import 'package:furqan/core/network/adhkar_client.dart';
import 'package:furqan/core/network/dio_factory.dart';
import 'package:furqan/core/network/prayer_times_client.dart';
import 'package:furqan/core/network/retrofit_client.dart';
import 'package:furqan/core/network/tafsir_client.dart';
import 'package:furqan/core/services/location_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/chat/data/repo/data_chat_repo_abstract.dart';
import 'package:furqan/features/chat/data/repo/data_chat_repo_impl.dart';
import 'package:furqan/features/chat/domain/repo/domain_chat_repo_abstract.dart';
import 'package:furqan/features/chat/domain/repo/domain_chat_repo_impl.dart';
import 'package:furqan/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:furqan/features/home/data/abstract_remote_data_source.dart';
import 'package:furqan/features/home/data/remote_data_source_impl.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/data/prayer_times_abstract.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/data/prayer_times_impl.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/domain/prayer_times_repo_abstract.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/domain/prayer_times_repo_impl.dart';
import 'package:furqan/features/home/presentation/screens/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/settings/data/repositories/settings_repository.dart';
import 'package:furqan/dumb/settings/data/repos/preferences_repo_impl.dart';
import 'package:furqan/dumb/settings/data/repos/preferences_settings_repo.dart';
import 'package:furqan/dumb/settings/data/repos/profile_settings_repo.dart';
import 'package:furqan/dumb/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/dumb/settings/data/repos/local_profile_settings_repo_impl.dart';
import 'package:furqan/dumb/stats/domain/repo/stats_repo.dart';
import 'package:furqan/dumb/stats/presentation/cubit/stats_cubit.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';

import 'package:furqan/features/reading/data/reading_data_source.dart';
import 'package:furqan/features/reading/domain/reading_repo.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

// Achievement Engine import
import 'package:furqan/core/services/achievement_engine.dart';

// Local Database imports
import 'package:furqan/data/local/databases/app_data_base.dart';
import 'package:furqan/data/local/databases/daos/user_progress_dao.dart';
import 'package:furqan/data/local/databases/daos/user_daily_progress_dao.dart';
import 'package:furqan/data/local/databases/daos/user_daily_challenges_dao.dart';
import 'package:furqan/data/local/repos/local_user_progress_repo.dart';
import 'package:furqan/data/local/repos/local_home_repo.dart';
import 'package:furqan/data/local/repos/local_stats_repo.dart';

// Azkar feature imports
import 'package:furqan/dumb/azkar&duaas/data/data_sources/azkar_local_data_source.dart';
import 'package:furqan/dumb/azkar&duaas/data/data_sources/azkar_local_data_source_impl.dart';
import 'package:furqan/dumb/azkar&duaas/data/data_sources/azkar_remote_data_source.dart';
import 'package:furqan/dumb/azkar&duaas/data/data_sources/azkar_remote_data_source_impl.dart';
import 'package:furqan/dumb/azkar&duaas/data/data_sources/azkar_cache_data_source.dart';
import 'package:furqan/dumb/azkar&duaas/data/data_sources/azkar_cache_data_source_impl.dart';
import 'package:furqan/dumb/azkar&duaas/domain/repositories/azkar_repository.dart';
import 'package:furqan/dumb/azkar&duaas/data/repositories/azkar_repository_impl.dart';
import 'package:furqan/dumb/azkar&duaas/presentation/cubit/azkar_cubit.dart';

// Mushaf Text View feature imports
import 'package:furqan/dumb/reading/data/repos/mushaf_text_repository.dart';
import 'package:furqan/dumb/reading/presentation/cubit/mushaf_text_cubit.dart';

// Search feature imports
import 'package:furqan/dumb/search/data/data_source/local_search_data_source.dart';
import 'package:furqan/dumb/search/data/repositories/search_repository.dart';
import 'package:furqan/dumb/search/presentation/cubit/search_cubit.dart';

// Local Tafsir feature imports
import 'package:furqan/dumb/tafsir/data/local_tafsir_data_source.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core Services
  sl.registerLazySingleton<DioFactory>(() => DioFactory());
  sl.registerLazySingleton(() => sl<DioFactory>().getDio());
  sl.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);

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
  sl.registerLazySingleton<PrayerTimesClient>(
    () => PrayerTimesClient(sl<DioFactory>().getDio()),
  );
  
  // Local Search Data Source (offline Quran search)
  sl.registerLazySingleton<LocalSearchDataSource>(
    () => LocalSearchDataSource(sl<AppDatabase>()),
  );

  // Local Tafsir Data Source (offline tafsir)
  sl.registerLazySingleton<LocalTafsirDataSource>(
    () => LocalTafsirDataSource(),
  );

  // Data Sources
  sl.registerLazySingleton<ReadingDataSource>(
    () => ReadingDataSourceImpl(sl<ApiService>(), sl<LocalTafsirDataSource>()),
  );
  sl.registerLazySingleton<RemoteDataSource>(
    () => RemoteDataSourceImpl(sl<AdhkarClient>()),
  );
  sl.registerLazySingleton<PrayerTimesDataAbstract>(
    () => PrayerTimesImpl(sl<PrayerTimesClient>()),
  );

  // Repositories (non-user-specific)
  sl.registerLazySingleton<ReadingRepo>(
    () => ReadingRepoImpl(sl<ReadingDataSource>()),
  );
  sl.registerLazySingleton<PrayerTimesRepoAbstract>(
    () => PrayerTimesRepoImpl(sl<PrayerTimesDataAbstract>()),
  );

  sl.registerLazySingleton<SearchRepository>(
    () => SearchRepository(sl<LocalSearchDataSource>()),
  );
  sl.registerLazySingleton<Box<bool>>(() => sl<Box<bool>>());
  sl.registerLazySingleton<ReadingLocalDataSource>(
    () => ReadingLocalDataSourceImpl(),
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

  sl.registerLazySingleton<LikedAyahsRemoteDataSource>(
    () => LikedAyahsRemoteDataSourceImpl(sl<SupabaseClient>()),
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

  sl.registerLazySingleton<ToggleVerseLikeUseCase>(
    () => ToggleVerseLikeUseCase(sl<LikedAyahsRemoteDataSource>()),
  );

  // Mushaf Text View feature
  sl.registerLazySingleton<MushafTextRepository>(
    () => MushafTextRepository(),
  );
  sl.registerFactory<MushafTextCubit>(
    () => MushafTextCubit(repository: sl<MushafTextRepository>()),
  );

  // Chat repositories
  sl.registerLazySingleton<DataChatRepoAbstract>(() => DataChatRepoImpl());
  sl.registerLazySingleton<DomainChatRepoAbstract>(
    () => ChatRepoImpl(dataChatRepoAbstract: sl<DataChatRepoAbstract>()),
  );

  // Settings repositories
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepository(sl<SupabaseClient>()),
  );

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
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit());

  // Chat cubit - factory to get fresh instances
  sl.registerFactory<ChatCubit>(() => ChatCubit(sl<DomainChatRepoAbstract>()));

  sl.registerLazySingleton<PrayerTimesCubit>(() => PrayerTimesCubit());
  sl.registerFactory<SearchCubit>(() => SearchCubit(sl<SearchRepository>()));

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
  if (sl.isRegistered<LikedAyahsRemoteDataSource>()) {
    sl.unregister<LikedAyahsRemoteDataSource>();
  }
  if (sl.isRegistered<ToggleVerseLikeUseCase>()) {
    sl.unregister<ToggleVerseLikeUseCase>();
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
    () => LocalHomeRepository(dailyProgressDao, challengesDao, userId),
  );

  // Stats Repository (LOCAL)
  sl.registerLazySingleton<StatsRepository>(
    () => LocalStatsRepository(userProgressDao, dailyProgressDao, userId),
  );

  // User-specific Cubits
  sl.registerFactory<UserProgressCubit>(
    () => UserProgressCubit(sl<UserProgressRepository>()),
  );

  sl.registerFactory<HomeCubit>(
    () => HomeCubit(sl<HomeRepository>(), sl<UserProgressRepository>()),
  );

  sl.registerLazySingleton<StatsCubit>(
    () => StatsCubit(sl<StatsRepository>(), sl<AchievementEngine>()),
  );

  // Liked Ayahs Local Data Source
  sl.registerLazySingleton<LikedAyahsRemoteDataSource>(
    () => LikedAyahsLocalDataSourceImpl(userProgressDao, userId),
  );

  sl.registerLazySingleton<ToggleVerseLikeUseCase>(
    () => ToggleVerseLikeUseCase(sl<LikedAyahsRemoteDataSource>()),
  );
}

Future<void> setupLocator() async {
  final prefs = await SharedPreferences.getInstance();

  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  sl.registerLazySingleton<LocationService>(
    () => LocationService(sl<SharedPreferences>()),
  );

  // Daily Challenges Cache (still useful for caching)
  sl.registerLazySingleton<DailyChallengesCache>(
    () => DailyChallengesCacheImpl(sl<SharedPreferences>()),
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
    ),
  );

  // Azkar feature - Data Sources
  sl.registerLazySingleton<http.Client>(() => http.Client());

  sl.registerLazySingleton<AzkarLocalDataSource>(
    () => AzkarLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<AzkarRemoteDataSource>(
    () => AzkarRemoteDataSourceImpl(client: sl<http.Client>()),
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

  // Setup user dependencies for fully local mode
  await setupUserDependencies('local_user');
}
