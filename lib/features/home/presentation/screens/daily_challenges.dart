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
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: Stack(
        children: [
          const AnimatedBackground(),
          SafeArea(
            child: isLandscape
                ? _buildLandscapeLayout(context, isDark)
                : _buildPortraitLayout(context, isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left column - Header, Progress, Tips
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DailyHeader(
                  isDark: isDark,
                  onBack: widget.onBack,
                  compact: true,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: BlocBuilder<HomeCubit, HomeState>(
                      // Only rebuild when loading or challenges change
                      buildWhen: (previous, current) =>
                          previous.isLoading != current.isLoading ||
                          previous.dailyChallenges.length != current.dailyChallenges.length ||
                          previous.dailyChallenges.any((p) {
                            final c = current.dailyChallenges.firstWhere(
                              (c) => c.meta.id == p.meta.id,
                              orElse: () => p,
                            );
                            return p.progress.isCompleted != c.progress.isCompleted;
                          }),
                      builder: (context, state) {
                        if (state.isLoading) {
                          return Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                isDark
                                    ? const Color(0xFF10B981)
                                    : const Color(0xFF047857),
                              ),
                            ),
                          );
                        }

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

                        return Column(
                          children: [
                            ProgressCard(
                              isAllCompleted: isAllCompleted,
                              completedCount: completedCount,
                              totalCount: totalCount,
                              progress: progress,
                              isDark: isDark,
                              scaleAnimation: _scaleAnimation,
                            ),
                            const SizedBox(height: 12),
                            Tips(isDark: isDark),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          // Right column - Challenges list
          Expanded(
            flex: 6,
            child: BlocBuilder<HomeCubit, HomeState>(
              // Only rebuild when challenges data changes
              buildWhen: (previous, current) =>
                  previous.isLoading != current.isLoading ||
                  previous.error != current.error ||
                  previous.dailyChallenges.length != current.dailyChallenges.length,
              builder: (context, state) {
                if (state.isLoading || state.error != null) {
                  return const SizedBox.shrink();
                }

                final challenges = state.dailyChallenges;
                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: challenges.length,
                  itemBuilder: (context, index) {
                    final challenge = challenges[index];
                    final gradientColors = _getChallengeGradientColors(index);
                    return DailyChallengeCard(
                      isCompleted: challenge.progress.isCompleted,
                      isDark: isDark,
                      gradientColors: gradientColors,
                      challenge: challenge,
                      onAddOne: () {
                        context.read<HomeCubit>().updateDailyChallengeProgress(
                          challengeId: challenge.meta.id,
                          newProgress: challenge.progress.progress + 1,
                        );
                      },
                      onComplete: () {
                        context.read<HomeCubit>().updateDailyChallengeProgress(
                          challengeId: challenge.meta.id,
                          newProgress: challenge.progress.target,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout(BuildContext context, bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight:
              MediaQuery.of(context).size.height -
              MediaQuery.of(context).padding.top -
              MediaQuery.of(context).padding.bottom -
              168,
        ),
        child: Column(
          children: [
            DailyHeader(isDark: isDark, onBack: widget.onBack),
            const SizedBox(height: 32),
            BlocBuilder<HomeCubit, HomeState>(
              // Only rebuild when loading, error, or challenges change
              buildWhen: (previous, current) =>
                  previous.isLoading != current.isLoading ||
                  previous.error != current.error ||
                  previous.dailyChallenges.length != current.dailyChallenges.length,
              builder: (context, state) {
                if (state.isLoading) {
                  final screenHeight = MediaQuery.of(context).size.height;
                  final topPadding = MediaQuery.of(context).padding.top;
                  const headerHeight = 80.0;
                  final remainingHeight =
                      screenHeight - topPadding - headerHeight - 200;

                  return SizedBox(
                    height: remainingHeight > 200 ? remainingHeight : 200,
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDark
                              ? const Color(0xFF10B981)
                              : const Color(0xFF047857),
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

                return Column(
                  children: [
                    ProgressCard(
                      isAllCompleted: isAllCompleted,
                      completedCount: completedCount,
                      totalCount: totalCount,
                      progress: progress,
                      isDark: isDark,
                      scaleAnimation: _scaleAnimation,
                    ),
                    const SizedBox(height: 32),
                    ...challenges.asMap().entries.map((entry) {
                      final gradientColors = _getChallengeGradientColors(
                        entry.key,
                      );
                      final challenge = entry.value;
                      return DailyChallengeCard(
                        isCompleted: challenge.progress.isCompleted,
                        isDark: isDark,
                        gradientColors: gradientColors,
                        challenge: challenge,
                        onAddOne: () {
                          context
                              .read<HomeCubit>()
                              .updateDailyChallengeProgress(
                                challengeId: challenge.meta.id,
                                newProgress: challenge.progress.progress + 1,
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
                    const SizedBox(height: 24),
                    Tips(isDark: isDark),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
