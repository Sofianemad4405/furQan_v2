import 'dart:async';
import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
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
import 'package:furqan/features/reading/domain/entities/surah_base_entity.dart';
import 'package:furqan/features/reading/data/data_source/local/quran_db_data_source.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import 'package:furqan/features/home_widget/services/home_widget_service.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:furqan/features/hadith/data/services/hadith_init_service.dart';
import 'package:home_widget/home_widget.dart';
import 'package:furqan/features/azkar&duaas/presentation/cubit/azkar_interaction_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(SurahBaseEntityAdapter());
  await Hive.openBox<SurahBaseEntity>('surahs');

  // Initialize main app services (DI)
  await init();
  await setupLocator();

  // Initialize Quran Database (copy from assets if needed)
  // This is non-blocking - DB will be ready when reading features are used
  sl<QuranDbDataSource>()
      .init()
      .then((_) {
        log('✅ Quran Database initialized successfully');
      })
      .catchError((e) {
        log('❌ Quran Database initialization failed: $e');
        return null;
      });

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

    notificationService.requestPermissions().then((granted) {
      log('🔔 Notification permissions granted: $granted');
      // notificationService.scheduleDailyChallengeReminders(isArabic: isArabic)
      notificationService.scheduleKhatmahReminders(isArabic: isArabic);

      // Trigger instant adhan on startup for testing/user request
      // notificationService.triggerInstantAdhan();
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

  // Initialize Home Screen Widget (prayer times)
  try {
    await HomeWidgetService.initialize();

    // RED FLAG: registerBackgroundCallback must be a top-level function or static method.
    // Register both Prayer and Azkar widget background callbacks
    // ignore: deprecated_member_use
    await HomeWidget.registerBackgroundCallback(
      HomeWidgetService.backgroundCallback,
    );
    // await HomeWidget.registerBackgroundCallback(
    //   AzkarWidgetService.backgroundCallback,
    // );

    // Fire-and-forget first render
    HomeWidgetService.updateHomeScreenWidget()
        .then((_) {
          log('✅ Home screen prayer widget rendered');
        })
        .catchError((e) {
          log('❌ Home screen widget render failed: $e');
          return null;
        });

    // AzkarWidgetService.updateWidget()
    //     .then((_) {
    //       log('✅ Azkar widget rendered');
    //     })
    //     .catchError((e) {
    //       log('❌ Azkar widget render failed: $e');
    //     });
  } catch (e) {
    /// i want to die as i ofnt want to continue in this life fuck it i wanna die, why the fuck wlad el metnaka bto3 google msh 3ayzeen y2blo l7d enharda
    log('❌ Home Widget Service initialization failed: $e');
  }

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
  if (kDebugMode) {
    debugPrintRebuildDirtyWidgets = true;
  }

  // Catch ALL uncaught errors and log full stack trace to find the bool cast crash
  FlutterError.onError = (FlutterErrorDetails details) {
    log('🔴 FLUTTER ERROR: ${details.exception}');
    log('🔴 STACK TRACE:\n${details.stack}');
    FlutterError.presentError(details);
  };

  runZonedGuarded(
    () {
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
              BlocProvider(
                create: (context) => sl<LocaleCubit>()..init(context),
              ),

              BlocProvider(create: (context) => sl<AuthCubit>()),
              BlocProvider<new_reading.ReadingCubit>(
                create: (context) => sl<new_reading.ReadingCubit>(),
              ),
              BlocProvider(create: (context) => sl<PrayerTimesCubit>()),
              BlocProvider(create: (context) => sl<HomeCubit>()..loadHome()),
              BlocProvider(create: (context) => sl<StatsCubit>()),
              BlocProvider(create: (context) => sl<SettingsCubit>()),
              BlocProvider(
                create: (context) => sl<UserProgressCubit>()..load(),
              ),
              BlocProvider(create: (context) => sl<KhatmahCubit>()..loadPlan()),
              BlocProvider(
                create: (context) =>
                    sl<AzkarInteractionCubit>()
                      ..loadData(locale: sl<Prefs>().locale ?? 'en'),
              ),
            ],
            // Removed HadithDatabaseInitializer - now handled in FirstTimeSetupScreen
            child: const Furqan(),
          ),
        ),
      );
    },
    (error, stack) {
      log('🔴 UNCAUGHT ZONE ERROR: $error');
      log('🔴 STACK TRACE:\n$stack');
    },
  );
}
