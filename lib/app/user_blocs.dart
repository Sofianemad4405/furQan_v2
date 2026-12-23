import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/settings/presentation/cubit/cubit/user_settings_cubit.dart';
import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart'
    as new_reading;
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import 'package:furqan/features/azkar_duaas/presentation/cubit/azkar_interaction_cubit.dart';

/// BlocProvider closes these controllers when the account scope is replaced.
class UserBlocs extends StatelessWidget {
  const UserBlocs({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<new_reading.ReadingCubit>(
        create: (context) => sl<new_reading.ReadingCubit>(),
      ),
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
    child: child,
  );
}
