part of 'khatmah_reading_screen.dart';

extension _KhatmahProgress on _KhatmahReadingBodyState {
  Widget _buildProgressRing(
    BuildContext context,
    bool isDark,
    Color textColor,
    Color subColor, {
    double size = 180,
  }) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: widget.plan.progress),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return CircularProgressIndicator(
                    value: value,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.grey.withValues(alpha: 0.15),
                    valueColor: const AlwaysStoppedAnimation(
                      EmeraldColors.emerald500,
                    ),
                  );
                },
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${localizeNumber((widget.plan.progress * 100).toInt(), context)}%',
                  style: TextStyle(
                    fontSize: size * 0.18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                Text(
                  'khatmah_completed'.tr(),
                  style: TextStyle(fontSize: size * 0.07, color: subColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayInfo(
    BuildContext context,
    bool isDark,
    Color textColor,
    Color subColor,
  ) {
    final khatmahCount = context.read<KhatmahCubit>().completedKhatmahCount;

    return Column(
      children: [
        Text(
          'khatmah_day_of'.tr(
            namedArgs: {
              'current': localizeNumber(widget.plan.currentDay, context),
              'total': localizeNumber(widget.plan.totalDays, context),
            },
          ),
          style: TextStyle(
            fontSize: FurqanType.stat,
            fontWeight: FontWeight.bold,
            color: textColor,
            fontFamily: context.locale.languageCode == 'ar'
                ? FurqanType.arabicFamily
                : null,
          ),
        ),
        if (khatmahCount > 0) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: EmeraldColors.emerald500.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(FurqanRadius.md),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.stars_rounded,
                  size: 16,
                  color: EmeraldColors.emerald500,
                ),
                const SizedBox(width: FurqanSpace.xs),
                Text(
                  context.locale.languageCode == 'ar'
                      ? 'الختمات المكتملة: ${localizeNumber(khatmahCount, context)}'
                      : 'Completed Khatmahs: ${localizeNumber(khatmahCount, context)}',
                  style: const TextStyle(
                    color: EmeraldColors.emerald600,
                    fontWeight: FontWeight.bold,
                    fontSize: FurqanType.label,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTodayRangeCard(
    BuildContext context,
    bool isDark,
    Color textColor,
    Color subColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E3A5F), FurqanColors.night]
              : [EmeraldColors.emerald50, Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: EmeraldColors.emerald500.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            FlutterIslamicIcons.quran2, // Updated
            color: EmeraldColors.emerald500,
            size: 32,
          ),
          const SizedBox(height: FurqanSpace.sm),
          Text(
            'khatmah_today_range'.tr(),
            style: TextStyle(
              fontSize: 14,
              color: subColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: FurqanSpace.xs),
          Text(
            widget.plan.isJuzBased
                ? (KhatmahPlan.getJuzFromPage(widget.plan.todayStartPage) ==
                          KhatmahPlan.getJuzFromPage(widget.plan.todayEndPage))
                      ? context.locale.languageCode == 'ar'
                            ? 'الجزء: ${localizeNumber(KhatmahPlan.getJuzFromPage(widget.plan.todayStartPage), context)}'
                            : 'Juz: ${localizeNumber(KhatmahPlan.getJuzFromPage(widget.plan.todayStartPage), context)}'
                      : context.locale.languageCode == 'ar'
                      ? 'الأجزاء: ${localizeNumber(KhatmahPlan.getJuzFromPage(widget.plan.todayStartPage), context)} - ${localizeNumber(KhatmahPlan.getJuzFromPage(widget.plan.todayEndPage), context)}'
                      : 'Juz: ${localizeNumber(KhatmahPlan.getJuzFromPage(widget.plan.todayStartPage), context)} - ${localizeNumber(KhatmahPlan.getJuzFromPage(widget.plan.todayEndPage), context)}'
                : 'khatmah_pages_range'.tr(
                    namedArgs: {
                      'start': localizeNumber(
                        widget.plan.todayStartPage,
                        context,
                      ),
                      'end': localizeNumber(widget.plan.todayEndPage, context),
                    },
                  ),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: EmeraldColors.emerald600,
            ),
          ),
          const SizedBox(height: FurqanSpace.xs),
          Text(
            widget.plan.isJuzBased
                ? context.locale.languageCode == 'ar'
                      ? '${localizeNumber(KhatmahPlan.getJuzFromPage(widget.plan.todayEndPage) - KhatmahPlan.getJuzFromPage(widget.plan.todayStartPage) + 1, context)} جزء'
                      : '${localizeNumber(KhatmahPlan.getJuzFromPage(widget.plan.todayEndPage) - KhatmahPlan.getJuzFromPage(widget.plan.todayStartPage) + 1, context)} Juz'
                : 'khatmah_pages_count'.tr(
                    namedArgs: {
                      'count': localizeNumber(widget.plan.pagesPerDay, context),
                    },
                  ),
            style: TextStyle(fontSize: FurqanType.label, color: subColor),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(
    BuildContext context,
    bool isDark,
    Color textColor,
    Color subColor,
  ) {
    final plan = widget.plan;
    // Update the page count as the user swipes inside KhatmahPageViewer.
    final livePagesRead = _livePagesRead();
    final liveRemaining = (KhatmahPlan.totalQuranPages - livePagesRead).clamp(
      0,
      KhatmahPlan.totalQuranPages,
    );
    final pagesRemVal = localizeNumber(liveRemaining, context);
    final juzRemVal = localizeNumber(
      (30 - KhatmahPlan.getJuzFromPage(plan.currentPage) + 1).clamp(0, 30),
      context,
    );

    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: FlutterIslamicIcons.quran,
            value: localizeNumber(livePagesRead, context),
            label: 'khatmah_pages_read'.tr(),
            color: EmeraldColors.emerald500,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: FurqanSpace.md),
        Expanded(
          child: _StatTile(
            icon: FlutterIslamicIcons.quran2,
            value: plan.isJuzBased ? juzRemVal : pagesRemVal,
            label: plan.isJuzBased
                ? (context.locale.languageCode == 'ar'
                      ? 'أجزاء متبقية'
                      : 'Juz Left')
                : 'khatmah_pages_left'.tr(),
            color: Colors.orange,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: FurqanSpace.md),
        Expanded(
          child: _StatTile(
            icon: FlutterIslamicIcons.calendar,
            value: localizeNumber(plan.daysRemaining, context),
            label: 'khatmah_days_left'.tr(),
            color: Colors.blueAccent,
            isDark: isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildMotivationalVerse(bool isDark, Color textColor, Color subColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(FurqanRadius.lg),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          const Icon(
            FlutterIslamicIcons.quran,
            color: Colors.amber,
            size: 24,
          ), // Updated
          const SizedBox(height: FurqanSpace.sm),
          Text(
            _getMotivationalVerse(),
            textAlign: TextAlign.center,
            textDirection: ui.TextDirection.rtl,
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Amiri',
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.amber[200] : Colors.amber[800],
              height: 1.8,
            ),
          ),
          const SizedBox(height: FurqanSpace.sm),
          Text(
            _getVerseRefKey().tr(),
            style: TextStyle(
              fontSize: FurqanType.label,
              color: subColor,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimatedCompletion(
    BuildContext context,
    bool isDark,
    Color textColor,
    Color subColor,
  ) {
    // Estimated completion date = startDate + totalDays
    final completionDate = widget.plan.startDate.add(
      Duration(days: widget.plan.totalDays),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: [
        Icon(
          Icons.flag_rounded,
          size: 16,
          color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[600],
        ),
        Text(
          '${'khatmah_estimated_completion'.tr()}: ',
          style: TextStyle(
            fontSize: FurqanType.label,
            color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[600],
          ),
        ),
        Text(
          DateFormat.yMMMd(context.locale.toString()).format(completionDate),
          style: TextStyle(
            fontSize: FurqanType.label,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ],
    );
  }
}
