part of 'stats.dart';

extension _StatsFiltersAndDates on _StatsView {
  Widget _buildPeriodToggle(
    BuildContext context,
    String label,
    StatsPeriod period,
    StatsPeriod currentPeriod,
    Responsive responsive,
  ) {
    final isActive = currentPeriod == period;
    final isArabic = context.locale.languageCode == 'ar';
    final isLandscape = responsive.isLandscape;

    // Fixed smaller values in landscape
    final paddingH = isLandscape ? 8.0 : responsive.sp(12);
    final paddingV = isLandscape ? 3.0 : responsive.sp(4);
    final borderRadius = isLandscape ? 8.0 : responsive.radius(12);
    final fontSize = isLandscape ? 9.0 : responsive.fontSize(10);

    return GestureDetector(
      onTap: () => context.read<StatsCubit>().changePeriod(period),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: paddingH, vertical: paddingV),
        decoration: BoxDecoration(
          color: isActive ? FurqanColors.inkMuted : Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey,
            fontSize: fontSize,
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildMetricToggle(
    BuildContext context,
    ChartMetric metric,
    IconData icon,
    ChartMetric currentMetric,
    Responsive responsive,
  ) {
    final isActive = currentMetric == metric;
    final isLandscape = responsive.isLandscape;

    // Fixed smaller values in landscape
    final paddingH = isLandscape ? 12.0 : responsive.sp(10);
    final paddingV = isLandscape ? 8.0 : responsive.sp(4);
    final borderRadius = isLandscape ? 12.0 : responsive.radius(12);
    final iconSize = isLandscape ? 20.0 : responsive.sp(16);

    String label = '';
    switch (metric) {
      case ChartMetric.ayahsRead:
        label = 'stats_metric_ayahs_read'.tr();
        break;
      case ChartMetric.surahsCompleted:
        label = 'stats_metric_surahs_completed'.tr();
        break;
      case ChartMetric.readingMinutes:
        label = 'stats_metric_reading_minutes'.tr();
        break;
      case ChartMetric.listeningMinutes:
        label = 'stats_metric_listening_minutes'.tr();
        break;
    }

    return Tooltip(
      message: label,
      child: GestureDetector(
        onTap: () => context.read<StatsCubit>().changeChartMetric(metric),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: paddingH,
            vertical: paddingV,
          ),
          decoration: BoxDecoration(
            color: isActive ? FurqanColors.inkMuted : Colors.transparent,
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Icon(
            icon,
            size: iconSize,
            color: isActive ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }

  String _getDayLabel(BuildContext context, DateTime date) {
    final days = [
      'home_day_mon'.tr(),
      'home_day_tue'.tr(),
      'home_day_wed'.tr(),
      'home_day_thu'.tr(),
      'home_day_fri'.tr(),
      'home_day_sat'.tr(),
      'home_day_sun'.tr(),
    ];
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
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);
    if (state.dateStats == null) {
      return Center(
        child: Text(
          'stats_loading'.tr(),
          style: TextStyle(
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final dateStats = state.dateStats!;
    final selectedDate = state.selectedDate ?? DateTime.now();
    final formattedDate =
        '${localizeNumber(selectedDate.day, context)}/${localizeNumber(selectedDate.month, context)}/${localizeNumber(selectedDate.year, context)}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.calendar_today,
              size: responsive.iconSize(16),
              color: FurqanColors.emerald,
            ),
            SizedBox(width: responsive.sp(8)),
            Flexible(
              child: Text(
                'stats_for_date'.tr(namedArgs: {'date': formattedDate}),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: responsive.fontSize(16),
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: responsive.sp(16)),
        _buildDateStatRow(
          context,
          'stats_reading_time'.tr(),
          formatReadingTime(dateStats.readingTimeMinutes, context),
          Icons.access_time,
          Colors.blue,
        ),
        _buildDateStatRow(
          context,
          'stats_listening_time'.tr(),
          '${localizeNumber(dateStats.listeningMinutes, context)} ${'common_m'.tr()}',
          Icons.headphones_outlined,
          Colors.purple,
        ),
        _buildDateStatRow(
          context,
          'stats_ayahs_read'.tr(),
          localizeNumber(dateStats.ayahsCompleted, context),
          Icons.menu_book,
          Colors.green,
          // onTap: () => _dialogs.showSurahDetails(
          //   context,
          //   [],
          //   ayahsRead: dateStats.ayahsReadDetails,
          // ),
        ),
        _buildDateStatRow(
          context,
          'stats_challenges_done'.tr(),
          localizeNumber(dateStats.dailyChallengesCompleted, context),
          Icons.check_circle,
          Colors.orange,
          onTap: () => _dialogs.showChallengeDetails(
            context,
            dateStats.challengesCompletedIds,
          ),
        ),
      ],
    );
  }

  Widget _buildDateStatRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(responsive.radius(12)),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: responsive.sp(4)),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(responsive.sp(8)),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(responsive.radius(8)),
              ),
              child: Icon(icon, size: responsive.iconSize(16), color: color),
            ),
            SizedBox(width: responsive.sp(12)),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  fontSize: responsive.fontSize(13),
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
                fontSize: responsive.fontSize(14),
                fontWeight: FontWeight.bold,
              ),
            ),
            if (onTap != null) ...[
              SizedBox(width: responsive.sp(8)),
              Icon(
                isArabic ? Icons.chevron_left : Icons.chevron_right,
                size: responsive.iconSize(16),
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
