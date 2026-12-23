import 'dart:ui' show PlatformDispatcher;
import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/app/furqan.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/services/prayer_notification_service.dart';

import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/services/storage_manager.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart'
    as new_reading;
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import 'package:furqan/features/home_widget/services/home_widget_service.dart';
import 'package:furqan/features/hadith/data/services/hadith_init_service.dart';
import 'package:home_widget/home_widget.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_interaction_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Initialize main app services (DI)
  await init();
  await setupLocator();

  // Overlap independent asset reads and plugin setup. Synchronous verse
  // lookups still need the full cache before the first widget builds.
  final quranReady = _warmQuranCache();
  final widgetReady = _initializeHomeWidget();

  // Initialize Hadith Database (check version and import if needed)
  // This ensures upgrades happen even for existing users who skip onboarding
  try {
    // We don't await this to keep startup fast, but it handles its own locking
    // HadithInitService uses the new version-aware check so it only runs if needed
    HadithInitService.instance
        .initialize()
        .then((_) => log('✅ Hadith Database check/init started'))
        .catchError((e) => log('❌ Hadith Database init failed: $e'));
  } catch (e) {
    log('❌ Failed to start Hadith init: $e');
  }

  // Initialize animation and decorations notifiers with stored preference values
  sl<Prefs>().initAnimationsNotifier();
  sl<Prefs>().initDecorationsNotifier();

  // Initialize Notification Service
  try {
    final notificationService = sl<NotificationService>();
    await notificationService.initialize();
    // Non-blocking permission request
    // Get stored locale to schedule notifications in correct language
    final prefs = sl<Prefs>();
    final isArabic = prefs.locale == 'ar';

    final permission = prefs.shouldPromptForNotifications
        ? prefs.markNotificationPromptShown().then(
            (_) => notificationService.requestPermissions(),
          )
        : notificationService.hasNotificationPermission();
    permission
        .then((granted) async {
          log('🔔 Notification permissions granted: $granted');
          await Future.wait([
            if (granted) ...[
              notificationService.scheduleMultiDayPrayerNotifications(
                isArabic: isArabic,
              ),
              if (prefs.notificationsChallenges)
                notificationService.scheduleDailyChallengeReminders(
                  isArabic: isArabic,
                ),
              notificationService.scheduleDailyAzkarReminders(
                isArabic: isArabic,
              ),
            ],
            notificationService.scheduleKhatmahReminders(isArabic: isArabic),
          ]);
        })
        .catchError((Object error, StackTrace stack) {
          log(
            'Could not refresh notifications at startup',
            error: error,
            stackTrace: stack,
          );
        });
  } catch (e) {
    log('❌ Notification Service initialization failed: $e');
  }

  // Initialize Persistent Prayer Notification
  try {
    final prayerNotificationService = PrayerNotificationService();
    await prayerNotificationService.initialize();
    prayerNotificationService.start();
  } catch (e) {
    log('❌ Prayer Notification Service initialization failed: $e');
  }

  await Future.wait([quranReady, widgetReady]);

  // Initialize audio cubit (Singleton) - NON-BLOCKING to prevent ANR
  // Audio will initialize in background and be ready when needed
  final audioCubit = sl<AudioCubit>();
  // Fire-and-forget initialization - don't block app startup
  audioCubit
      .init()
      .then((_) {
        log('✅ Audio Cubit initialized successfully');
      })
      .catchError((e, stack) {
        // Don't crash the app if audio init fails - it can retry later
        log('❌ Audio Cubit initialization failed: $e');
        log('Stack trace: $stack');
        return null; // Audio will try to reinitialize when first used
      });

  // Automatic storage cleanup - runs in background
  StorageManager.cleanAudioCacheIfNeeded()
      .then((bytesFreed) {
        if (bytesFreed > 0) {
          log(
            '🧹 Storage cleanup: freed ${(bytesFreed / 1024 / 1024).toStringAsFixed(1)} MB',
          );
        }
      })
      .catchError((e) {
        log('❌ Storage cleanup failed: $e');
        return null; // Return FutureOr<Null>
      });

  FlutterError.onError = (FlutterErrorDetails details) {
    log('🔴 FLUTTER ERROR: ${details.exception}');
    log('🔴 STACK TRACE:\n${details.stack}');
    FlutterError.presentError(details);
  };

  // Keep runApp in the same zone as WidgetsFlutterBinding initialization.
  PlatformDispatcher.instance.onError = (error, stack) {
    log('Uncaught application error', error: error, stackTrace: stack);
    return true;
  };

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MultiBlocProvider(
        providers: [
          // Global audio player cubit (Singleton from DI)
          BlocProvider.value(value: audioCubit),

          // Core theme and localization cubits
          BlocProvider(create: (context) => sl<ThemeCubit>()..init()),
          BlocProvider(create: (context) => sl<LocaleCubit>()),

          BlocProvider(create: (context) => sl<AuthCubit>()),
          BlocProvider<new_reading.ReadingCubit>(
            create: (context) => sl<new_reading.ReadingCubit>(),
          ),
          BlocProvider(create: (context) => sl<PrayerTimesCubit>()),
          BlocProvider(create: (context) => sl<HomeCubit>()..loadHome()),
          BlocProvider(create: (context) => sl<StatsCubit>()),
          BlocProvider(create: (context) => sl<SettingsCubit>()),
          BlocProvider(create: (context) => sl<UserProgressCubit>()..load()),
          BlocProvider(create: (context) => sl<KhatmahCubit>()..loadPlan()),
          BlocProvider(
            create: (context) =>
                sl<AzkarInteractionCubit>()
                  ..loadData(locale: sl<Prefs>().locale ?? 'en'),
          ),
        ],
        child: const Furqan(),
      ),
    ),
  );
}

Future<void> _warmQuranCache() async {
  try {
    await sl<QuranDbDataSource>().init();
    log('✅ Quran Database initialized successfully');
  } catch (e) {
    log('❌ Quran Database initialization failed: $e');
  }
}

Future<void> _initializeHomeWidget() async {
  try {
    await HomeWidgetService.initialize();

    // ignore: deprecated_member_use
    await HomeWidget.registerBackgroundCallback(
      HomeWidgetService.backgroundCallback,
    );
    // Fire-and-forget first render
    HomeWidgetService.updateHomeScreenWidget()
        .then((_) {
          log('✅ Home screen prayer widget rendered');
        })
        .catchError((e) {
          log('❌ Home screen widget render failed: $e');
          return null;
        });
  } catch (e) {
    log('❌ Home Widget Service initialization failed: $e');
  }
}
