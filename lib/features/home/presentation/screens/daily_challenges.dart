import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/home/presentation/cubit/cubit/home_state.dart';
import 'package:furqan/features/home/presentation/widgets/daily_challenge_card.dart';
import 'package:furqan/features/home/presentation/widgets/daily_header.dart';
import 'package:furqan/features/home/presentation/widgets/progress_card.dart';
import 'package:furqan/features/home/presentation/widgets/tips.dart';

/// --------------------------------------------------------------------------
/// 2. DAILY CHALLENGES SCREEN
/// --------------------------------------------------------------------------

class DailyChallengesScreen extends StatefulWidget {
  final VoidCallback onBack;

  const DailyChallengesScreen({super.key, required this.onBack});

  @override
  State<DailyChallengesScreen> createState() => _DailyChallengesScreenState();
}

class _DailyChallengesScreenState extends State<DailyChallengesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    context.read<HomeCubit>().loadHome(silent: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Color> _getChallengeGradientColors(int index) {
    switch (index) {
      case 0:
        return [const Color(0xFF667eea), const Color(0xFF764ba2)]; // Purple
      case 1:
        return [const Color(0xFF11998e), const Color(0xFF38ef7d)]; // Green
      case 2:
        return [const Color(0xFFf093fb), const Color(0xFFf5576c)]; // Pink
      default:
        return [const Color(0xFF4facfe), const Color(0xFF00f2fe)]; // Blue
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          const AnimatedBackground(),
          // Content - Header and ScrollView are always visible
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight:
                      MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom -
                      168, // padding (24 + 24 + 120)
                ),
                child: Column(
                  children: [
                    // Header - Always visible
                    DailyHeader(
                      isDark: isDark,
                      onBack: () {
                        widget.onBack();
                      },
                    ),
                    const SizedBox(height: FurqanSpace.xxl),

                    // Only the dynamic content is wrapped in BlocBuilder
                    BlocBuilder<HomeCubit, HomeState>(
                      builder: (context, state) {
                        // Show loading or error states
                        if (state.isLoading) {
                          // Calculate remaining height for loading indicator
                          final screenHeight = MediaQuery.of(
                            context,
                          ).size.height;
                          final topPadding = MediaQuery.of(context).padding.top;
                          const headerHeight =
                              80.0; // approximate header height
                          final remainingHeight =
                              screenHeight - topPadding - headerHeight - 200;

                          return SizedBox(
                            height: remainingHeight > 200
                                ? remainingHeight
                                : 200,
                            child: Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  isDark
                                      ? FurqanColors.emeraldBright
                                      : FurqanColors.emeraldInk,
                                ),
                              ),
                            ),
                          );
                        }

                        if (state.error != null) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Text(
                                state.error!,
                                style: const TextStyle(color: Colors.red),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          );
                        }

                        // Calculate challenge statistics
                        final challenges = state.dailyChallenges;
                        final completedCount = challenges
                            .where((c) => c.progress.isCompleted)
                            .length;
                        final totalCount = challenges.length;
                        final progress = totalCount > 0
                            ? completedCount / totalCount
                            : 0.0;
                        final isAllCompleted =
                            completedCount == totalCount && totalCount > 0;

                        // Show the actual content
                        return Column(
                          children: [
                            // Progress Card (Target/Bullseye)
                            ProgressCard(
                              isAllCompleted: isAllCompleted,
                              completedCount: completedCount,
                              totalCount: totalCount,
                              progress: progress,
                              isDark: isDark,
                              scaleAnimation: _scaleAnimation,
                            ),
                            const SizedBox(height: FurqanSpace.xxl),

                            // Challenges List
                            ...challenges.asMap().entries.map((entry) {
                              // Get gradient colors based on index
                              final gradientColors =
                                  _getChallengeGradientColors(entry.key);
                              final challenge = entry.value;
                              final isCompleted =
                                  entry.value.progress.isCompleted;
                              return DailyChallengeCard(
                                isCompleted: isCompleted,
                                isDark: isDark,
                                gradientColors: gradientColors,
                                challenge: challenge,
                                onAddOne: () {
                                  context
                                      .read<HomeCubit>()
                                      .updateDailyChallengeProgress(
                                        challengeId: challenge.meta.id,
                                        newProgress:
                                            challenge.progress.progress + 1,
                                      );
                                },
                                onComplete: () {
                                  context
                                      .read<HomeCubit>()
                                      .updateDailyChallengeProgress(
                                        challengeId: challenge.meta.id,
                                        newProgress: challenge.progress.target,
                                      );
                                },
                              );
                            }),

                            const SizedBox(height: FurqanSpace.xl),

                            // Tips
                            Tips(isDark: isDark),
                          ],
                        );
                      },
                    ),
                  ], // children of Column
                ), // Column
              ), // ConstrainedBox
            ), // SingleChildScrollView
          ), // SafeArea
        ], // children of Stack
      ), // Stack's body parameter
    ); // Scaffold
  }
}
