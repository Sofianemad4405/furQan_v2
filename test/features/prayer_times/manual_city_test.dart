import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/entities/prayer_response_entity.dart';
import 'package:furqan/core/services/place_search_service.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/services/unified_prayer_times_repository.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/prayer_times/presentation/screens/prayer_times_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../localized_app.dart';

class _DeniedAlerts extends Fake implements NotificationService {}

class _Places extends Fake implements PlaceSearchService {
  @override
  Future<List<PlaceResult>> searchPlace(String query) async => [
    PlaceResult.fromJson({
      'display_name': 'Cairo, Egypt',
      'lat': '30.04',
      'lon': '31.24',
      'address': {'country_code': 'eg'},
    }),
    PlaceResult(
      displayName: 'Cairo, Randolph County, Missouri, United States',
      lat: 39.51,
      lon: -92.44,
    ),
  ];
}

class _Times extends PrayerTimesCubit {
  Position? selected;
  String? selectedCountry;
  @override
  Future<PrayerResponseEntity> getPrayerResponseEntity(
    Position? userPosition, {
    String? countryCode,
  }) async {
    selectedCountry = countryCode;
    selected = userPosition;
    final response =
        await UnifiedPrayerTimesRepository(
          await SharedPreferences.getInstance(),
        ).getPrayerTimes(
          latitude: userPosition!.latitude,
          longitude: userPosition.longitude,
          countryCode: countryCode,
        );
    emit(PrayerTimesLoaded(prayerResponseEntity: response));
    return response;
  }
}

void main() {
  testWidgets(
    'city search works without GPS and does not silently pin a default',
    (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      SharedPreferences.setMockInitialValues({});
      await EasyLocalization.ensureInitialized();
      for (final name in ['geolocator', 'geolocator_android']) {
        final channel = MethodChannel('flutter.baseflow.com/$name');
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          (call) async => switch (call.method) {
            'isLocationServiceEnabled' => true,
            'checkPermission' || 'requestPermission' => 0,
            _ => false,
          },
        );
      }
      final times = _Times();
      sl.registerSingleton<NotificationService>(_DeniedAlerts());
      sl.registerSingleton<PlaceSearchService>(_Places());
      addTearDown(() async {
        await sl.reset();
        await times.close();
      });
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        localizedApp(
          BlocProvider<PrayerTimesCubit>.value(
            value: times,
            child: const PrayerTimesScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Location Required'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.search_rounded));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Cairo');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.textContaining('Randolph County'), findsOneWidget);
      await tester.tap(find.text('Cairo, Egypt'));
      await tester.pumpAndSettle();
      expect(times.selectedCountry, 'EG');
      expect(times.selected?.latitude, 30.04);
      expect(times.selected?.longitude, 31.24);
      expect(find.text('Location Required'), findsNothing);
      expect(find.textContaining('Cairo'), findsOneWidget);
      final countdown = find.textContaining(RegExp(r'^In [0-9]'));
      expect(tester.widget<Text>(countdown).maxLines, isNull);
      expect(tester.widget<Text>(countdown).data, endsWith(' s'));
      expect(
        find.text('The best time for Tahajjud and Dua.', skipOffstage: false),
        findsOneWidget,
      );
      expect(
        (await SharedPreferences.getInstance()).getBool('use_default_location'),
        isNot(true),
      );
      await tester.tap(find.byIcon(Icons.push_pin));
      await tester.pumpAndSettle();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('use_default_location'), isTrue);
      expect(find.text('Location Required'), findsNothing);
      expect(find.textContaining('Cairo'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.my_location_rounded));
      await tester.pumpAndSettle();
      expect(prefs.getBool('use_default_location'), isTrue);
      expect(find.text('Location Required'), findsNothing);
      expect(find.textContaining('Cairo'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
