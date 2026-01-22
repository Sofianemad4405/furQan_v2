import 'dart:developer';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:furqan/app/furqan.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/services/notification_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/hadith/data/services/hadith_init_service.dart';
import 'package:furqan/features/prayer_times/presentation/cubit/prayer_times_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart'
    as new_reading;
import 'package:furqan/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:furqan/features/reading/domain/entities/surah_base_entity.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(SurahBaseEntityAdapter());
  await Hive.openBox<SurahBaseEntity>('surahs');

  await dotenv.load();
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  await init();
  await setupLocator();

  // Initialize animation and decorations notifiers with stored preference values
  sl<Prefs>().initAnimationsNotifier();
  sl<Prefs>().initDecorationsNotifier();

  // Initialize Notification Service
  final notificationService = NotificationService();
  await notificationService.initialize();
  final permissionGranted = await notificationService.requestPermissions();
  log('🔔 Notification permissions granted: $permissionGranted');

  // Schedule daily challenge reminders (9am, 3pm, 9pm, 3am)
  await notificationService.scheduleDailyChallengeReminders();
  
  // Schedule reading reminders (12pm, 6pm)
  await notificationService.scheduleReadingReminders();
  
  // 🧪 TEST: Send immediate test notification to verify notifications work
  // await notificationService.showAllPrayerNotificationsNow();
  // log('🧪 TEST: Sent all prayer notifications immediately for testing');

  // Background initialization for Hadith database (will be handled by wrapper)
  // Audio Service will be initialized lazily when needed

  // Initialize audio cubit before running app for proper first-time audio handling
  final audioCubit = AudioCubit();
  await audioCubit.init();
  
  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MultiBlocProvider(
        providers: [
          // Global audio player cubit (pre-initialized)
          BlocProvider.value(value: audioCubit),
          
          // Core theme and localization cubits
          BlocProvider(create: (context) => sl<ThemeCubit>()..init()),
          BlocProvider(create: (context) => sl<LocaleCubit>()..init(context)),

          BlocProvider(create: (context) => sl<AuthCubit>()),
          BlocProvider<new_reading.ReadingCubit>(
            create: (context) => sl<new_reading.ReadingCubit>(),
          ),
          BlocProvider(create: (context) => sl<PrayerTimesCubit>()),
          BlocProvider(create: (context) => sl<HomeCubit>()..loadHome()),
          BlocProvider(create: (context) => sl<StatsCubit>()),
          BlocProvider(create: (context) => sl<SettingsCubit>()),
          BlocProvider(create: (context) => sl<UserProgressCubit>()..load()),
        ],
        child: const HadithDatabaseInitializer(
          child: Furqan(isLoggedIn: false),
        ),
      ),
    ),
  );
}

// final supabase = Supabase.instance.client;

// final globalChannel = supabase
//     .channel('public:user_progress')
//     .onPostgresChanges(
//       event: PostgresChangeEvent.all,
//       schema: 'public',
//       table: 'user_progress',
//       callback: (payload) {
//         print('GLOBAL: change in user_progress => ${payload.newRecord}');
//       },
//     )
//     .subscribe();
