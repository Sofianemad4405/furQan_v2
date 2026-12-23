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
import 'package:furqan/features/reading/data/data_source/cashing/reading_cashe_data_source_abstract.dart';
import 'package:furqan/features/reading/data/data_source/local/tajweed_local_data_source.dart';
import 'package:furqan/features/azkar_duaas/domain/repositories/azkar_interaction_repository.dart';

/// Expose the app's existing singleton instances to routes. Providers resolve
/// lazily, and a subtree can supply a different instance for a widget test.
class AppRepositories extends StatelessWidget {
  const AppRepositories({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider(create: (_) => sl<SharedPreferences>()),
      RepositoryProvider(create: (_) => sl<Prefs>()),
      RepositoryProvider(create: (_) => sl<GetAllSurahMetaUseCase>()),
      RepositoryProvider(create: (_) => sl<GetSurahUseCase>()),
      RepositoryProvider(create: (_) => sl<ReadingRepository>()),
      RepositoryProvider(create: (_) => sl<VerseResources>()),
      RepositoryProvider(create: (_) => sl<BookmarkRepository>()),
      RepositoryProvider(create: (_) => sl<TafsirRepository>()),
      RepositoryProvider(create: (_) => sl<RecitersDataSource>()),
      RepositoryProvider(create: (_) => sl<PlaceSearchService>()),
      RepositoryProvider(create: (_) => sl<NotificationService>()),
      RepositoryProvider(create: (_) => sl<UpdateService>()),
      RepositoryProvider(create: (_) => sl<AchievementEngine>()),
      RepositoryProvider(create: (_) => sl<RecitationLocalDataSource>()),
      RepositoryProvider(create: (_) => sl<LocalTafsirDataSource>()),
      RepositoryProvider(create: (_) => sl<KhatmahLocalStorage>()),
      RepositoryProvider(create: (_) => sl<MushafTextRepository>()),
      RepositoryProvider(create: (_) => sl<ReadingCacheDataSource>()),
      RepositoryProvider(create: (_) => sl<TajweedLocalDataSource>()),
      RepositoryProvider(create: (_) => sl<AzkarInteractionRepository>()),
    ],
    child: child,
  );
}
