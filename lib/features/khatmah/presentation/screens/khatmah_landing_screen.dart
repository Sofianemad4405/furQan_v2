import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import 'package:furqan/features/khatmah/presentation/screens/khatmah_setup_screen.dart';
import 'package:furqan/features/khatmah/presentation/screens/khatmah_reading_screen.dart';
import 'package:furqan/features/khatmah/presentation/screens/khatmah_completion_screen.dart';

/// Landing screen for Khatmah feature.
/// Routes to setup, reading, or completion screen based on cubit state.
class KhatmahLandingScreen extends StatefulWidget {
  const KhatmahLandingScreen({super.key});

  @override
  State<KhatmahLandingScreen> createState() => _KhatmahLandingScreenState();
}

class _KhatmahLandingScreenState extends State<KhatmahLandingScreen> {
  @override
  void initState() {
    super.initState();
    // Allow all orientations in the Khatmah viewer
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void dispose() {
    // Reset to all orientations when leaving the feature
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KhatmahCubit, KhatmahState>(
      builder: (context, state) {
        if (state is KhatmahNoPlan) {
          return const KhatmahSetupScreen();
        }
        if (state is KhatmahCompleted) {
          return const KhatmahCompletionScreen();
        }
        if (state is KhatmahActive) {
          return const KhatmahReadingScreen();
        }
        // Initial state — trigger load
        WidgetsBinding.instance.addPostFrameCallback((_) {
          context.read<KhatmahCubit>().loadPlan();
        });
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
