import 'package:furqan/core/widgets/resume_journey_scope.dart';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/features/khatmah/domain/khatmah_plan.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import 'package:furqan/features/khatmah/presentation/screens/khatmah_setup_screen.dart';
import 'package:furqan/features/khatmah/presentation/screens/khatmah_completion_screen.dart';
import 'package:furqan/features/khatmah/presentation/widgets/khatmah_edit_dialog.dart';
import 'package:furqan/features/khatmah/presentation/widgets/khatmah_page_viewer.dart';

/// Daily reading screen for the Khatmah journey.
/// Shows today's page range, progress, motivational verse, and completion button.
class KhatmahReadingScreen extends StatefulWidget {
  const KhatmahReadingScreen({super.key});

  @override
  State<KhatmahReadingScreen> createState() => _KhatmahReadingScreenState();
}

class _KhatmahReadingScreenState extends State<KhatmahReadingScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const AnimatedBackground(),
        BlocConsumer<KhatmahCubit, KhatmahState>(
          listener: (context, state) {
            if (state is KhatmahCompleted) {
              Navigator.of(context, rootNavigator: true).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<KhatmahCubit>(),
                    child: const KhatmahCompletionScreen(),
                  ),
                ),
              );
            }
            if (state is KhatmahNoPlan) {
              Navigator.of(context, rootNavigator: true).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<KhatmahCubit>(),
                    child: const KhatmahSetupScreen(),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is! KhatmahActive) {
              return const Scaffold(
                backgroundColor: Colors.transparent,
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final plan = state.plan;
            return _KhatmahReadingBody(
              key: ValueKey(plan.currentDay),
              plan: plan,
            );
          },
        ),
      ],
    );
  }
}

class _KhatmahReadingBody extends StatefulWidget {
  final KhatmahPlan plan;
  const _KhatmahReadingBody({super.key, required this.plan});

  @override
  State<_KhatmahReadingBody> createState() => _KhatmahReadingBodyState();
}

class _KhatmahReadingBodyState extends State<_KhatmahReadingBody> {
  late final ResumeJourneyService _resumeService;

  @override
  void initState() {
    super.initState();
    _resumeService = ResumeJourneyScope.read(context);
    _resumeService.addListener(_onResumeUpdate);
  }

  @override
  void dispose() {
    _resumeService.removeListener(_onResumeUpdate);
    super.dispose();
  }

  void _onResumeUpdate() {
    if (mounted) setState(() {});
  }

  /// Compute live pages-read by using the resume service's saved page when
  /// it belongs to today's wird range. Falls back to widget.plan.pagesRead otherwise.
  int _livePagesRead() {
    final savedPage = _resumeService.khatmahCurrentPage;
    final savedStart = _resumeService.khatmahStartPage;
    final savedEnd = _resumeService.khatmahEndPage;

    final matchesToday =
        savedPage != null &&
        savedStart == widget.plan.todayStartPage &&
        savedEnd == widget.plan.todayEndPage;

    if (matchesToday) {
      // Pages read = pages already done before today + pages done today so far
      final basePages = widget.plan.pagesRead; // pages before today
      final todayDone = (savedPage - widget.plan.todayStartPage).clamp(
        0,
        widget.plan.pagesPerDay,
      );
      return basePages + todayDone;
    }
    return widget.plan.pagesRead;
  }

  static const List<String> _motivationalVerses = [
    'وَلَقَدْ يَسَّرْنَا الْقُرْآنَ لِلذِّكْرِ فَهَلْ مِن مُّدَّكِرٍ',
    'إِنَّ هَٰذَا الْقُرْآنَ يَهْدِي لِلَّتِي هِيَ أَقْوَمُ',
    'وَنُنَزِّلُ مِنَ الْقُرْآنِ مَا هُوَ شِفَاءٌ وَرَحْمَةٌ لِّلْمُؤْمِنِينَ',
    'شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ هُدًى لِّلنَّاسِ',
    'اقْرَأْ بِاسْمِ رَبِّكَ الَّذِي خَلَقَ',
    'كِتَابٌ أَنزَلْنَاهُ إِلَيْكَ مُبَارَكٌ لِّيَدَّبَّرُوا آيَاتِهِ',
  ];

  static const List<String> _verseRefKeys = [
    'khatmah_verse_ref_1',
    'khatmah_verse_ref_2',
    'khatmah_verse_ref_3',
    'khatmah_verse_ref_4',
    'khatmah_verse_ref_5',
    'khatmah_verse_ref_6',
  ];

  int _getVerseIndex() {
    return (widget.plan.currentDay - 1) % _motivationalVerses.length;
  }

  String _getMotivationalVerse() {
    return _motivationalVerses[_getVerseIndex()];
  }

  String _getVerseRefKey() {
    return _verseRefKeys[_getVerseIndex()];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subColor = isDark ? Colors.blueGrey[300]! : Colors.blueGrey[600]!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: textColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'khatmah_title'.tr(),
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontFamily: context.locale.languageCode == 'ar'
                ? 'IBM Plex Sans Arabic'
                : null,
          ),
        ),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: textColor),
            onSelected: (value) {
              if (value == 'edit') {
                showDialog(
                  context: context,
                  builder: (_) => BlocProvider.value(
                    value: context.read<KhatmahCubit>(),
                    child: KhatmahEditDialog(plan: widget.plan),
                  ),
                );
              } else if (value == 'reset') {
                _showResetConfirmation(context);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit_rounded, size: 20),
                    const SizedBox(width: 8),
                    Text('khatmah_edit_plan'.tr()),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'reset',
                child: Row(
                  children: [
                    const Icon(
                      Icons.restart_alt_rounded,
                      size: 20,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'khatmah_reset_plan'.tr(),
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontFamily: "IBM Plex Sans Arabic",
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: _buildPortraitLayout(context, isDark, textColor, subColor),
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    bool isDark,
    Color textColor,
    Color subColor,
  ) {
    final plan = widget.plan;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          // Progress ring
          _buildProgressRing(context, isDark, textColor, subColor),
          const SizedBox(height: 24),

          // Day info
          _buildDayInfo(context, isDark, textColor, subColor),
          const SizedBox(height: 16),

          // Today's page range card
          _buildTodayRangeCard(context, isDark, textColor, subColor),
          const SizedBox(height: 16),

          // Stats row
          _buildStatsRow(context, isDark, textColor, subColor),
          const SizedBox(height: 16),

          // Juz selector grid (juz-based plans only)
          if (plan.isJuzBased) ...[
            _buildJuzGrid(context, isDark, textColor, subColor),
            const SizedBox(height: 16),
          ],

          // Estimated Completion
          _buildEstimatedCompletion(context, isDark, textColor, subColor),
          const SizedBox(height: 20),

          // Motivational verse
          _buildMotivationalVerse(isDark, textColor, subColor),
          const SizedBox(height: 24),

          // Buttons
          _buildActionButtons(context, isDark),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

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
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
            fontFamily: context.locale.languageCode == 'ar'
                ? 'IBM Plex Sans Arabic'
                : null,
          ),
        ),
        if (khatmahCount > 0) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: EmeraldColors.emerald500.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.stars_rounded,
                  size: 16,
                  color: EmeraldColors.emerald500,
                ),
                const SizedBox(width: 4),
                Text(
                  context.locale.languageCode == 'ar'
                      ? 'الختمات المكتملة: ${localizeNumber(khatmahCount, context)}'
                      : 'Completed Khatmahs: ${localizeNumber(khatmahCount, context)}',
                  style: const TextStyle(
                    color: EmeraldColors.emerald600,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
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
              ? [const Color(0xFF1E3A5F), const Color(0xFF0F172A)]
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
          const SizedBox(height: 8),
          Text(
            'khatmah_today_range'.tr(),
            style: TextStyle(
              fontSize: 14,
              color: subColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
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
          const SizedBox(height: 4),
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
            style: TextStyle(fontSize: 13, color: subColor),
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
    // Live pages read — updates as the user swipes inside KhatmahPageViewer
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
        const SizedBox(width: 12),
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
        const SizedBox(width: 12),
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
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          const Icon(
            FlutterIslamicIcons.quran,
            color: Colors.amber,
            size: 24,
          ), // Updated
          const SizedBox(height: 8),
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
          const SizedBox(height: 8),
          Text(
            _getVerseRefKey().tr(),
            style: TextStyle(
              fontSize: 13,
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
            fontSize: 13,
            color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[600],
          ),
        ),
        Text(
          DateFormat.yMMMd(context.locale.toString()).format(completionDate),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, bool isDark) {
    final plan = widget.plan;
    // For juz-based plans, the user must select a juz before reading
    final canRead = !plan.isJuzBased || plan.activeJuzs.isNotEmpty;
    final isAr = context.locale.languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 56,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: canRead
                  ? [EmeraldColors.emerald500, EmeraldColors.emerald600]
                  : [Colors.grey.shade400, Colors.grey.shade500],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: canRead
                ? [
                    BoxShadow(
                      color: EmeraldColors.emerald500.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: ElevatedButton.icon(
            onPressed: canRead
                ? () {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (_) => KhatmahPageViewer(
                          startPage: plan.todayStartPage,
                          endPage: plan.todayEndPage,
                          onCompleted: () {
                            // Advance the plan via KhatmahCubit
                            if (plan.isJuzBased) {
                              context
                                  .read<KhatmahCubit>()
                                  .completeCurrentJuzs();
                            } else {
                              context.read<KhatmahCubit>().completeToday();
                            }
                          },
                        ),
                      ),
                    );
                  }
                : null,
            icon: const Icon(
              FlutterIslamicIcons.quran2,
              size: 24,
              color: Colors.white,
            ),
            label: Text(
              !canRead
                  ? (isAr ? 'اختر الجزء أولاً' : 'Select a Juz first')
                  : 'khatmah_view_pages'.tr(),
              style: const TextStyle(
                fontFamily: "IBM Plex Sans Arabic",
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              disabledBackgroundColor: Colors.transparent,
              disabledForegroundColor: Colors.white70,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  // ── Juz Selector Grid ─────────────────────────────────────────────────────

  Widget _buildJuzGrid(
    BuildContext context,
    bool isDark,
    Color textColor,
    Color subColor,
  ) {
    final plan = widget.plan;
    final isAr = context.locale.languageCode == 'ar';
    final completed = plan.completedJuzs.toSet();
    final active = plan.activeJuzs.toSet();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.grid_view_rounded,
              size: 18,
              color: EmeraldColors.emerald600,
            ),
            const SizedBox(width: 8),
            Text(
              isAr ? 'اختر جزءا للقراءة' : 'Select a Juz to read',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: textColor,
                fontFamily: isAr ? 'IBM Plex Sans Arabic' : null,
              ),
            ),
            const Spacer(),
            Text(
              '${completed.length}/30',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: EmeraldColors.emerald600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(30, (i) {
              final juz = i + 1;
              final isDone = completed.contains(juz);
              final isActive = active.contains(juz);

              Color bg;
              Color fg;
              BoxBorder? border;

              if (isDone) {
                bg = EmeraldColors.emerald500;
                fg = Colors.white;
              } else if (isActive) {
                bg = isDark
                    ? EmeraldColors.emerald600.withValues(alpha: 0.3)
                    : EmeraldColors.emerald50;
                fg = EmeraldColors.emerald700;
                border = Border.all(color: EmeraldColors.emerald500, width: 2);
              } else {
                bg = isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.grey.shade100;
                fg = isDark ? Colors.white70 : Colors.grey.shade700;
              }

              return GestureDetector(
                onTap: isDone
                    ? null
                    : () {
                        int startJuz = juz;
                        if (startJuz + plan.juzPerDay - 1 > 30) {
                          startJuz = 30 - plan.juzPerDay + 1;
                        }
                        if (startJuz < 1) startJuz = 1;

                        List<int> selected = [];
                        for (int k = 0; k < plan.juzPerDay; k++) {
                          if (startJuz + k <= 30) {
                            selected.add(startJuz + k);
                          }
                        }
                        context.read<KhatmahCubit>().selectJuzs(selected);
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(12),
                    border: border,
                  ),
                  alignment: Alignment.center,
                  child: isDone
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 20,
                        )
                      : Text(
                          localizeNumber(juz, context),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isActive
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: fg,
                          ),
                        ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  // Commented out unused method - keeping for future use
  // Widget _buildIndependentNote(Color subColor) {
  //   return Container(
  //     padding: const EdgeInsets.all(10),
  //     decoration: BoxDecoration(
  //       color: Colors.amber.withValues(alpha: 0.08),
  //       borderRadius: BorderRadius.circular(10),
  //     ),
  //     child: Row(
  //       children: [
  //         const Icon(Icons.info_outline, color: Colors.amber, size: 16),
  //         const SizedBox(width: 6),
  //         Expanded(
  //           child: Text(
  //             'khatmah_independent_note'.tr(),
  //             style: TextStyle(fontSize: 11, color: subColor),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  void _showResetConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final isDark = Theme.of(dialogContext).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'khatmah_reset_confirm_title'.tr(),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(
            'khatmah_reset_confirm_body'.tr(),
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'common_cancel'.tr(),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<KhatmahCubit>().deletePlan();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'khatmah_reset_plan'.tr(),
                style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final bool isDark;

  const _StatTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark
            ? color.withValues(alpha: 0.1)
            : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.blueGrey[300] : Colors.blueGrey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
