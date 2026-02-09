import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/khatmah/data/models/khatmah_plan.dart';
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
            return _KhatmahReadingBody(plan: plan);
          },
        ),
      ],
    );
  }
}

class _KhatmahReadingBody extends StatelessWidget {
  final KhatmahPlan plan;
  const _KhatmahReadingBody({required this.plan});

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
    return (plan.currentDay - 1) % _motivationalVerses.length;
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
                    child: KhatmahEditDialog(plan: plan),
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

          // Estimated Completion
          _buildEstimatedCompletion(context, isDark, textColor, subColor),
          const SizedBox(height: 20),

          // Motivational verse
          _buildMotivationalVerse(isDark, textColor, subColor),
          const SizedBox(height: 24),

          // Buttons
          _buildActionButtons(context, isDark),
          const SizedBox(height: 16),

          // Independent note
          _buildIndependentNote(subColor),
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
                tween: Tween(begin: 0.0, end: plan.progress),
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
                  '${localizeNumber((plan.progress * 100).toInt(), context)}%',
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
    return Text(
      'khatmah_day_of'.tr(
        namedArgs: {
          'current': localizeNumber(plan.currentDay, context),
          'total': localizeNumber(plan.totalDays, context),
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
          Icon(
            Icons.auto_stories_rounded,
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
            'khatmah_pages_range'.tr(
              namedArgs: {
                'start': localizeNumber(plan.todayStartPage, context),
                'end': localizeNumber(plan.todayEndPage, context),
              },
            ),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: EmeraldColors.emerald600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'khatmah_pages_count'.tr(
              namedArgs: {'count': localizeNumber(plan.pagesPerDay, context)},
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
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: Icons.check_circle_outline_rounded,
            value: localizeNumber(plan.pagesRead, context),
            label: 'khatmah_pages_read'.tr(),
            color: EmeraldColors.emerald500,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            icon: Icons.hourglass_bottom_rounded,
            value: localizeNumber(plan.pagesRemaining, context),
            label: 'khatmah_pages_left'.tr(),
            color: Colors.orange,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            icon: Icons.calendar_today_rounded,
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
          const Icon(Icons.format_quote_rounded, color: Colors.amber, size: 24),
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
    final completionDate = plan.startDate.add(Duration(days: plan.totalDays));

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // View pages button
        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context, rootNavigator: true).push(
                MaterialPageRoute(
                  builder: (_) => KhatmahPageViewer(
                    startPage: plan.todayStartPage,
                    endPage: plan.todayEndPage,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(
              'khatmah_view_pages'.tr(),
              style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: EmeraldColors.emerald600,
              side: const BorderSide(color: EmeraldColors.emerald500),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Complete today button
        SizedBox(
          height: 56,
          child: ElevatedButton.icon(
            onPressed: () => _showCompletionDialog(context),
            icon: const Icon(Icons.check_rounded),
            label: Text(
              'khatmah_complete_today'.tr(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                fontFamily: "IBM Plex Sans Arabic",
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: EmeraldColors.emerald600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIndependentNote(Color subColor) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.amber, size: 16),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              'khatmah_independent_note'.tr(),
              style: TextStyle(fontSize: 11, color: subColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showCompletionDialog(BuildContext context) {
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
            'khatmah_complete_dialog_title'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: context.locale.languageCode == 'ar'
                  ? 'IBM Plex Sans Arabic'
                  : null,
            ),
          ),
          content: Text(
            'khatmah_complete_dialog_body'.tr(
              namedArgs: {
                'start': localizeNumber(plan.todayStartPage, context),
                'end': localizeNumber(plan.todayEndPage, context),
              },
            ),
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
                context.read<KhatmahCubit>().completeToday();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: EmeraldColors.emerald600,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'common_confirm'.tr(),
                style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
              ),
            ),
          ],
        );
      },
    );
  }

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
