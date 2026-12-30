import 'package:flutter/services.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/features/home/presentation/home_prayer_clock.dart';
import 'package:furqan/features/home/presentation/widgets/next_prayer_card.dart';
import 'package:furqan/features/home/presentation/widgets/quick_access_grid.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

void main() {
  testWidgets(
    'card and shortcut share city, rollover, resume and unavailable state',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      SharedPreferences.setMockInitialValues({
        'next_prayer_hours': 99,
        'custom_time_prayer_fajr': '05:15',
      });
      await EasyLocalization.ensureInitialized();
      for (final name in ['geolocator', 'geolocator_android']) {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          MethodChannel('flutter.baseflow.com/$name'),
          (call) async => 0,
        );
      }
      final repository = UnifiedPrayerTimesRepository(
        await SharedPreferences.getInstance(),
      );
      final times = PrayerTimesCubit();
      final clock = HomePrayerClock(repository);
      addTearDown(clock.dispose);
      addTearDown(times.close);
      tester.view.physicalSize = const Size(390, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        localizedApp(
          BlocProvider.value(
            value: times,
            child: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    NextPrayerCard(isDark: true, clock: clock),
                    QuickAccessGrid(isDark: true, clock: clock),
                  ],
                ),
              ),
            ),
          ),
          scale: 1.5,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Check prayer times'), findsOneWidget);
      final context = tester.element(find.byType(NextPrayerCard));
      final cairo = await repository.getPrayerTimes(
        latitude: 30.04,
        longitude: 31.24,
        countryCode: 'EG',
      );
      final loaded = PrayerTimesLoaded(prayerResponseEntity: cairo);
      clock.update(context, loaded);
      clock.tick(DateTime(2026, 12, 23, 21, 2, 29));
      await tester.pump();
      expect(find.textContaining('8 h 12 m 31 s'), findsNWidgets(2));
      expect(find.text('Fajr'), findsOneWidget);
      final benefit = tester.widget<Text>(
        find.text('prayer_fajr_benefit'.tr()),
      );
      expect(benefit.maxLines, isNull);
      expect(benefit.overflow, isNot(TextOverflow.ellipsis));
      clock.tick(DateTime(2026, 12, 24, 5, 15));
      await tester.pump();
      expect(find.textContaining('Fajr'), findsNothing);
      expect(find.textContaining('Dhuhr'), findsNWidgets(2));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(clock.value!.targetTime.isAfter(DateTime.now()), isTrue);
      clock.update(context, const PrayerTimesError(error: 'unavailable'));
      await tester.pump();
      expect(find.text('Check prayer times'), findsOneWidget);
      expect(clock.value, isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
