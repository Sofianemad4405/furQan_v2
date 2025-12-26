import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/dumb/stats/presentation/widgets/section_header.dart';
import 'package:furqan/core/dumb/stats/presentation/widgets/stat_card.dart';
import 'package:furqan/core/dumb/stats/presentation/widgets/completion_item.dart';
import 'package:furqan/core/dumb/stats/presentation/widgets/chart_bar.dart';
import 'package:furqan/core/dumb/stats/presentation/widgets/achievements_grid.dart';
import 'package:furqan/core/dumb/stats/presentation/widgets/summary_card.dart';
import 'package:furqan/core/dumb/stats/presentation/widgets/info_dialog.dart';
import 'package:furqan/core/dumb/stats/presentation/cubit/stats_cubit.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  bool _hasLoadedStats = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Load stats only once when the page is first created
    if (!_hasLoadedStats) {
      context.read<StatsCubit>().loadStats();
      _hasLoadedStats = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const _StatsView();
  }
}

class _StatsView extends StatelessWidget {
  const _StatsView();

  void _showInfoDialog(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => InfoDialog(
        title: title,
        subtitle: subtitle,
        icon: icon,
        iconColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().isDarkMood();

    return BlocBuilder<StatsCubit, StatsState>(
      builder: (context, state) {
        final monthlyStats = state.monthlyStats;

        if (state.isLoading && monthlyStats == null) {
          return const Center(child: CircularProgressIndicator());
        }

        // Normalize data for charts
        List<Map<String, dynamic>> chartData = [];
        if (state.period == StatsPeriod.last7Days &&
            state.last7Days.isNotEmpty) {
          final maxValue = state.last7Days
              .map((e) => e.hassanat)
              .reduce((a, b) => a > b ? a : b)
              .toDouble();
          chartData = state.last7Days.map((point) {
            return {
              'label': _getDayLabel(point.date),
              'val': maxValue > 0 ? point.hassanat / maxValue : 0.0,
              'active': _isToday(point.date),
            };
          }).toList();
        } else if (state.period == StatsPeriod.weekly &&
            state.weeklyStats.isNotEmpty) {
          final maxValue = state.weeklyStats
              .map((e) => e.hassanat)
              .reduce((a, b) => a > b ? a : b)
              .toDouble();
          chartData = state.weeklyStats.map((point) {
            return {
              'label': point.label,
              'val': maxValue > 0 ? point.hassanat / maxValue : 0.0,
              'active': _isCurrentWeek(point.weekStart),
            };
          }).toList();
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Your Progress',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              Text(
                'Track your spiritual journey',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),

              // 1. Overview Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossAxisCount = constraints.maxWidth > 400 ? 3 : 2;

                  return GridView.count(
                    crossAxisCount: crossAxisCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      StatCard(
                        title: '${monthlyStats?.totalHassanat ?? 0}',
                        subtitle: 'Total Hassanat',
                        icon: Icons.star_rounded,
                        gradientColors: const [
                          Color(0xFF059669),
                          Color(0xFF115E59),
                        ],
                        onTap: () => _showInfoDialog(
                          context,
                          'Total Hassanat',
                          'Total estimated rewards collected from Zikr and Quran.',
                          Icons.star_rounded,
                          Colors.blue,
                        ),
                      ),
                      StatCard(
                        title: monthlyStats?.formattedReadingTime ?? '0h',
                        subtitle: 'Time Reading',
                        icon: Icons.access_time_rounded,
                        gradientColors: const [
                          Color(0xFF2563EB),
                          Color(0xFF3730A3),
                        ],
                        onTap: () => _showInfoDialog(
                          context,
                          'Time Reading',
                          'Total time spent actively reading Quran or performing Zikr.',
                          Icons.access_time_rounded,
                          Colors.blueAccent,
                        ),
                      ),
                      StatCard(
                        title: '${monthlyStats?.surahsCompleted ?? 0}',
                        subtitle: 'Surahs Read',
                        icon: Icons.menu_book_rounded,
                        gradientColors: const [
                          Color(0xFF9333EA),
                          Color(0xFF86198F),
                        ],
                        onTap: () => _showInfoDialog(
                          context,
                          'Surahs Read',
                          'Number of unique Surahs completed.',
                          Icons.menu_book_rounded,
                          Colors.purpleAccent,
                        ),
                      ),
                      StatCard(
                        title: '${monthlyStats?.currentStreak ?? 0}',
                        subtitle: 'Day Streak',
                        icon: Icons.local_fire_department_rounded,
                        gradientColors: const [
                          Color(0xFFF97316),
                          Color(0xFFB91C1C),
                        ],
                        onTap: () => _showInfoDialog(
                          context,
                          'Day Streak',
                          'Consecutive days performing activity.',
                          Icons.local_fire_department_rounded,
                          Colors.orangeAccent,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),

              // 2. Completion Section
              const SectionHeader(
                title: 'Completion',
                icon: Icons.check_circle_outline,
                color: Colors.blue,
              ),
              const SizedBox(height: 16),
              Column(
                children: [
                  CompletionItem(
                    label: 'Quran Completion',
                    value: '${monthlyStats?.quranProgress ?? 0}%',
                    percent: (monthlyStats?.quranProgress ?? 0) / 100,
                    color: Colors.blue,
                    displayValue: '${monthlyStats?.quranProgress ?? 0}%',
                    isDark: isDark,
                  ),
                  CompletionItem(
                    label: 'Surahs Completed',
                    value: '${monthlyStats?.surahsCompleted ?? 0}/114',
                    percent: (monthlyStats?.surahsCompleted ?? 0) / 114,
                    color: Colors.blue,
                    displayValue: '${monthlyStats?.surahsCompleted ?? 0}/114',
                    isDark: isDark,
                  ),
                  CompletionItem(
                    label: 'Daily Challenges',
                    value:
                        '${monthlyStats?.dailyChallengesCompleted ?? 0}/${monthlyStats?.totalDailyChallenges ?? 0}',
                    percent: (monthlyStats?.totalDailyChallenges ?? 0) > 0
                        ? (monthlyStats!.dailyChallengesCompleted /
                              monthlyStats.totalDailyChallenges)
                        : 0.0,
                    color: Colors.orange,
                    displayValue:
                        '${monthlyStats?.dailyChallengesCompleted ?? 0}/${monthlyStats?.totalDailyChallenges ?? 0}',
                    isDark: isDark,
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // 3. Activity Chart
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SectionHeader(
                    title: 'Activity',
                    icon: Icons.trending_up_rounded,
                    color: Colors.blue,
                  ),
                  // Chart Toggles + Date Picker
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      children: [
                        _buildPeriodToggle(
                          context,
                          'Week',
                          StatsPeriod.last7Days,
                          state.period,
                        ),
                        _buildPeriodToggle(
                          context,
                          'Month',
                          StatsPeriod.weekly,
                          state.period,
                        ),
                        GestureDetector(
                          onTap: () async {
                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: state.selectedDate ?? DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now(),
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: ColorScheme.dark(
                                      primary: const Color(0xFF059669),
                                      onPrimary: Colors.white,
                                      surface: const Color(0xFF1E293B),
                                      onSurface: Colors.white,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              context.read<StatsCubit>().loadStatsByDate(
                                picked,
                              );
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: state.period == StatsPeriod.specificDate
                                  ? const Color(0xFF475569)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Icon(
                              Icons.calendar_today,
                              size: 14,
                              color: state.period == StatsPeriod.specificDate
                                  ? Colors.white
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                height: state.period == StatsPeriod.specificDate ? null : 200,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF1E293B).withOpacity(0.6),
                            const Color(0xFF0F172A).withOpacity(0.4),
                          ],
                        )
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withOpacity(0.8),
                            Colors.grey.shade100.withOpacity(0.6),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark
                        ? Colors.white.withOpacity(0.05)
                        : Colors.grey.shade300,
                  ),
                ),
                child: state.period == StatsPeriod.specificDate
                    ? _buildDateStatsView(context, state, isDark)
                    : chartData.isEmpty
                    ? Center(
                        child: Text(
                          'No data available',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: chartData.map((data) {
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => _showInfoDialog(
                                context,
                                'Activity Data',
                                'Value for ${data['label']}: ${(data['val'] * 100).toInt()}%',
                                Icons.bar_chart_rounded,
                                Colors.blueAccent,
                              ),
                              child: ChartBar(
                                heightFactor: data['val'],
                                label: data['label'],
                                isActive: data['active'] ?? false,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
              ),
              const SizedBox(height: 32),

              // 4. Achievements Grid
              const SectionHeader(
                title: 'Achievements',
                icon: Icons.emoji_events_outlined,
                color: Colors.amber,
              ),
              const SizedBox(height: 16),
              AchievementsGrid(
                isDark: isDark,
                onAchievementTap: _showInfoDialog,
              ),
              const SizedBox(height: 32),

              // 5. Summary Cards
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      title: '${monthlyStats?.duasRecited ?? 0}',
                      subtitle: 'Duas Recited',
                      icon: Icons.volunteer_activism_rounded,
                      color: Colors.indigo,
                      isDark: isDark,
                      onTap: () => _showInfoDialog(
                        context,
                        'Duas Recited',
                        'You have completed ${monthlyStats?.duasRecited ?? 0} duas.',
                        Icons.volunteer_activism_rounded,
                        Colors.indigo,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SummaryCard(
                      title: '${monthlyStats?.azkarDone ?? 0}',
                      subtitle: 'Azkar Done',
                      icon: Icons.wb_sunny_rounded,
                      color: Colors.teal,
                      isDark: isDark,
                      onTap: () => _showInfoDialog(
                        context,
                        'Azkar Done',
                        'You have completed ${monthlyStats?.azkarDone ?? 0} azkar.',
                        Icons.wb_sunny_rounded,
                        Colors.teal,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPeriodToggle(
    BuildContext context,
    String label,
    StatsPeriod period,
    StatsPeriod currentPeriod,
  ) {
    final isActive = currentPeriod == period;
    return GestureDetector(
      onTap: () => context.read<StatsCubit>().changePeriod(period),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF475569) : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  String _getDayLabel(DateTime date) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[date.weekday - 1];
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  bool _isCurrentWeek(DateTime weekStart) {
    final now = DateTime.now();
    final weekEnd = weekStart.add(const Duration(days: 6));
    return now.isAfter(weekStart.subtract(const Duration(days: 1))) &&
        now.isBefore(weekEnd.add(const Duration(days: 1)));
  }

  Widget _buildDateStatsView(
    BuildContext context,
    StatsState state,
    bool isDark,
  ) {
    if (state.dateStats == null) {
      return Center(
        child: Text(
          'Loading stats...',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final dateStats = state.dateStats!;
    final selectedDate = state.selectedDate ?? DateTime.now();
    final formattedDate =
        '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.calendar_today,
              size: 16,
              color: Color(0xFF059669),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Stats for $formattedDate',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildDateStatRow(
          context,
          'Hassanat Earned',
          '${dateStats.hassanat}',
          Icons.star,
          Colors.amber,
        ),
        _buildDateStatRow(
          context,
          'Reading Time',
          '${dateStats.readingTimeMinutes.toInt()} min',
          Icons.access_time,
          Colors.blue,
        ),
        _buildDateStatRow(
          context,
          'Listening Time',
          '${dateStats.listeningMinutes} min',
          Icons.headphones,
          Colors.purple,
        ),
        _buildDateStatRow(
          context,
          'Surahs Completed',
          '${dateStats.surahsCompleted}',
          Icons.menu_book,
          Colors.green,
        ),
        _buildDateStatRow(
          context,
          'Challenges Done',
          '${dateStats.dailyChallengesCompleted}',
          Icons.check_circle,
          Colors.orange,
        ),
      ],
    );
  }

  Widget _buildDateStatRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
