import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_state.dart';
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_page_controls.dart';
import 'package:furqan/features/reading/data/data_source/local/liked_ayahs_data_source.dart';
import 'package:furqan/features/reading/presentation/screens/qcf_lite_mushaf_screen.dart';
import 'package:furqan/features/reading/presentation/widgets/verse_audio_highlight.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import '../../localized_app.dart';

class _Wake extends WakelockPlusPlatformInterface {
  @override
  Future<void> toggle({required bool enable}) async {}
}

class _Progress extends Fake implements UserProgressCubit {
  @override
  Stream<UserProgressState> get stream => const Stream.empty();
}

class _Likes extends Fake implements LikedAyahsDataSource {
  @override
  Future<Map<String, List<int>>> getLikedAyahs() async => {};
}

void main() {
  test('standalone pause signs stay with the preceding spoken word', () {
    expect(verseDisplayWords('وَاتَّقُوا ۚ اللَّهَ ۖ'), [
      'وَاتَّقُوا\u202fۚ',
      'اللَّهَ\u202fۖ',
    ]);
  });
  for (final language in ['en', 'ar']) {
    testWidgets('Mushaf controls at 150% text and fast $language swipes', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      final oldWake = wakelockPlusPlatformInstance;
      wakelockPlusPlatformInstance = _Wake();
      addTearDown(() => wakelockPlusPlatformInstance = oldWake);
      SharedPreferences.setMockInitialValues({
        'mushaf_reading_mode_enabled': false,
      });
      final prefs = await SharedPreferences.getInstance();
      sl.registerSingleton(Prefs(prefs));
      sl.registerSingleton(ResumeJourneyService(prefs));
      sl.registerSingleton<LikedAyahsDataSource>(_Likes());
      addTearDown(sl.reset);
      await EasyLocalization.ensureInitialized();
      await tester.runAsync(() async {
        await (FontLoader('IBM Plex Sans Arabic')
              ..addFont(
                rootBundle.load('assets/fonts/IBMPlexSansArabic-Regular.ttf'),
              )
              ..addFont(
                rootBundle.load('assets/fonts/IBMPlexSansArabic-Bold.ttf'),
              ))
            .load();
        await (FontLoader(
          'Ubuntu',
        )..addFont(rootBundle.load('assets/fonts/Ubuntu-Bold.ttf'))).load();
      });
      await tester.pumpWidget(
        localizedApp(
          BlocProvider<UserProgressCubit>.value(
            value: _Progress(),
            child: const QcfLiteMushafScreen(
              initialSurahNumber: 4,
              initialPage: 77,
            ),
          ),
          language: language,
          scale: 1.5,
        ),
      );
      await tester.pumpAndSettle();
      final arabic = language == 'ar';
      final pages = find.byType(PageView);
      final controls = find.byType(MushafPageControls);
      final controller = tester.widget<PageView>(pages).controller!;
      final theme = find.byTooltip(arabic ? 'لون الصفحة' : 'Page Theme');
      final bars = find.descendant(
        of: find.byType(MushafSystemBars),
        matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
      );
      Brightness? icons() => tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(bars.first)
          .value
          .statusBarIconBrightness;
      expect(icons(), Brightness.dark);
      expect(
        tester.getBottomLeft(pages).dy,
        lessThanOrEqualTo(tester.getTopLeft(controls).dy),
      );
      await tester.tap(theme);
      await tester.pumpAndSettle();
      await tester.tap(find.text(arabic ? 'ليلي' : 'Night'));
      await tester.pumpAndSettle();
      expect(icons(), Brightness.light);
      await tester.tapAt(tester.getCenter(pages));
      await tester.pumpAndSettle();
      expect(controls, findsNothing);
      expect(theme, findsNothing);
      final center = tester.getCenter(pages);
      final delta = Offset(arabic ? 270 : -270, 0);
      final gesture = await tester.startGesture(center - delta / 2);
      await gesture.moveBy(delta, timeStamp: const Duration(milliseconds: 30));
      await gesture.up(timeStamp: const Duration(milliseconds: 40));
      await tester.pumpAndSettle();
      expect(controller.page, 77);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
