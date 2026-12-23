import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/models/main_models/user_progress.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/user_progress/data/user_progress_repo.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';
import 'package:furqan/features/reading/data/data_source/local/reading_local_data_source.dart';
import 'package:furqan/features/reading/data/models/surah_meta_model.dart';
import 'package:furqan/features/reading/data/models/surah_model.dart';
import 'package:furqan/features/settings/data/repos/preferences_settings_repo.dart';
import 'package:furqan/features/settings/data/repos/profile_settings_repo.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/settings/presentation/screens/settings.dart';
import 'package:furqan/features/settings/presentation/widgets/islamic_ayah_card.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../localized_app.dart';

class _Progress extends Fake
    implements UserProgressRepository, LikedAyahsDataSource {
  final changes = StreamController<UserProgress>();
  Map<String, List<int>> bookmarks = {};
  @override
  Stream<UserProgress> watchUserProgress() => changes.stream;
  @override
  Future<Map<String, List<int>>> getLikedAyahs() async => bookmarks;
  void publish(List<int> verses) {
    bookmarks = {'004': verses};
    changes.add(UserProgress.mock()..likedAyahs.addAll(bookmarks));
  }
}

class _Reading extends Fake implements ReadingLocalDataSource {
  Completer<void>? delay;
  int loads = 0;
  @override
  Future<SurahModel> getSurah(String surahIndex) async {
    loads++;
    await delay?.future;
    return SurahModel.fromJson(
      {
        'index': surahIndex,
        'name': 'An-Nisa',
        'count': 2,
        'verse': {'verse_1': 'first', 'verse_2': 'second'},
      },
      likedAyahs: [],
      translationJson: {
        'verse': {'verse_1': 'translation'},
      },
    );
  }

  @override
  Future<List<SurahMetaModel>> getAllSurahMeta() async => [
    SurahMetaModel(
      place: '',
      type: '',
      count: 2,
      title: 'An-Nisa',
      titleAr: 'النساء',
      titleEn: 'An-Nisa',
      index: '004',
    ),
  ];
}

class _Profile extends Fake implements ProfileSettingsRepository {}

class _Preferences extends Fake implements SettingsLocalRepository {}

void main() {
  testWidgets(
    'open Bookmarks follows reader edits, including removal during a load',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      final prefs = Prefs(await SharedPreferences.getInstance());
      final progress = _Progress();
      final reading = _Reading();
      sl.registerSingleton(prefs);
      sl.registerSingleton<LikedAyahsDataSource>(progress);
      sl.registerSingleton<ReadingLocalDataSource>(reading);
      addTearDown(sl.reset);
      addTearDown(progress.changes.close);
      tester.view.physicalSize = const Size(390, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        localizedApp(
          MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => UserProgressCubit(progress)),
              BlocProvider(create: (_) => ThemeCubit(prefs)),
              BlocProvider(
                create: (_) => SettingsCubit(_Profile(), _Preferences()),
              ),
            ],
            child: SettingsScreen(
              toggleTheme: () {},
              fontSize: 'medium',
              onFontSizeChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bookmarks'));
      await tester.pumpAndSettle();
      expect(find.text('No Bookmarks Yet'), findsOneWidget);
      progress.publish([1]);
      await tester.pumpAndSettle();
      final card = find.byType(IslamicAyahCard);
      expect(
        tester.widget<IslamicAyahCard>(card).ayah.translation,
        'translation',
      );
      progress.publish([1]);
      await tester.pumpAndSettle();
      expect(reading.loads, 1);
      reading.delay = Completer<void>();
      progress.publish([1, 2]);
      await tester.pump();
      await tester.pump();
      expect(reading.loads, 2);
      progress.publish([]);
      await tester.pump();
      reading.delay!.complete();
      await tester.pumpAndSettle();
      expect(card, findsNothing);
      expect(find.text('No Bookmarks Yet'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
