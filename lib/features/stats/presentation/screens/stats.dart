import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'dart:developer';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/constants/challenges.dart';
import 'package:furqan/features/stats/data/enums/stats_enums.dart';
import 'package:furqan/features/stats/presentation/widgets/section_header.dart';
import 'package:furqan/features/stats/presentation/widgets/stat_card.dart';
import 'package:furqan/features/stats/presentation/widgets/completion_item.dart';
import 'package:furqan/features/stats/presentation/widgets/chart_bar.dart';
import 'package:furqan/features/stats/presentation/widgets/achievements_grid.dart';
import 'package:furqan/features/stats/presentation/widgets/summary_card.dart';
import 'package:furqan/features/stats/presentation/widgets/info_dialog.dart';
import 'package:furqan/features/stats/presentation/cubit/stats_cubit.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  bool _hasLoadedStats = false;
  List<SurahMeta> _surahs = [];

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted) {
        setState(() {
          _surahs = surahs;
        });
      }
    } catch (e) {
      log('🔴 Error loading surahs in stats: $e');
    }
  }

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
    return BlocListener<StatsCubit, StatsState>(
      listener: (context, state) {
        // Auto-acknowledge newly unlocked achievements without showing snackbars
        if (state.newAchievements.isNotEmpty) {
          context.read<StatsCubit>().acknowledgeCelebrations();
        }
      },
      child: _StatsView(surahs: _surahs),
    );
  }
}

class _StatsView extends StatelessWidget {
  final List<SurahMeta> surahs;
  const _StatsView({required this.surahs});

  void _showSurahDetails(
    BuildContext context,
    List<int> surahIds, {
    List<Map<String, int>>? ayahsRead,
  }) {
    if (surahIds.isEmpty && (ayahsRead == null || ayahsRead.isEmpty)) return;
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    showDialog(
      context: context,
      builder: (context) {
        return Center(
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: isLandscape ? responsive.wp(10) : responsive.sp(24),
              vertical: isLandscape ? responsive.hp(5) : responsive.sp(24),
            ),
            width: isLandscape
                ? MediaQuery.of(context).size.width * 0.6
                : MediaQuery.of(context).size.width * 0.85,
            constraints: BoxConstraints(
              maxHeight:
                  MediaQuery.of(context).size.height *
                  (isLandscape ? 0.85 : 0.7),
            ),
            child: Material(
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              borderRadius: BorderRadius.circular(responsive.radius(16)),
              elevation: 24,
              child: Padding(
                padding: EdgeInsets.all(
                  isLandscape ? responsive.sp(16) : responsive.sp(24),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(responsive.sp(8)),
                          decoration: BoxDecoration(
                            color: const Color(
                              0xFF059669,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                              responsive.radius(12),
                            ),
                          ),
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: const Color(0xFF059669),
                            size: responsive.iconSize(isLandscape ? 18 : 22),
                          ),
                        ),
                        SizedBox(width: responsive.sp(12)),
                        Expanded(
                          child: Text(
                            ayahsRead != null
                                ? 'stats_ayahs_read'.tr()
                                : 'stats_surahs_read'.tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: responsive.fontSize(
                                isLandscape ? 16 : 18,
                              ),
                              color: isDark ? Colors.white : Colors.black,
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : null,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: responsive.vsp(isLandscape ? 12 : 20)),

                    // List Content
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: ayahsRead != null
                            ? ayahsRead.length
                            : surahIds.length,
                        separatorBuilder: (_, __) =>
                            SizedBox(height: responsive.vsp(8)),
                        itemBuilder: (context, index) {
                          if (ayahsRead != null) {
                            final entry = ayahsRead[index];
                            final surahIdx = entry['surah'] ?? 0;
                            final verseIdx = entry['verse'] ?? 0;
                            final meta = surahs
                                .where((s) => int.tryParse(s.index) == surahIdx)
                                .firstOrNull;
                            final surahName = meta != null
                                ? (isArabic ? meta.titleAr : meta.title)
                                : 'common_surah'.tr();

                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: responsive.sp(12),
                                vertical: responsive.vsp(10),
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.03)
                                    : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(
                                  responsive.radius(12),
                                ),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.05)
                                      : Colors.grey.shade200,
                                ),
                              ),
                              child: Text(
                                'quran_verse_from_surah'.tr(
                                  namedArgs: {
                                    'verse': localizeNumber(verseIdx, context),
                                    'surah': surahName,
                                  },
                                ),
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black87,
                                  fontSize: responsive.fontSize(14),
                                  fontWeight: FontWeight.w500,
                                  fontFamily: isArabic
                                      ? 'IBM Plex Sans Arabic'
                                      : null,
                                ),
                              ),
                            );
                          }

                          final id = surahIds[index];
                          final meta = surahs
                              .where((s) => int.tryParse(s.index) == id)
                              .firstOrNull;
                          return Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: responsive.sp(12),
                              vertical: responsive.vsp(10),
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.03)
                                  : Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(
                                responsive.radius(12),
                              ),

                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.05)
                                    : Colors.grey.shade200,
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(
                                  localizeNumber(id, context),
                                  style: TextStyle(
                                    color: const Color(0xFF059669),
                                    fontWeight: FontWeight.bold,
                                    fontSize: responsive.fontSize(14),
                                  ),
                                ),
                                SizedBox(width: responsive.sp(12)),
                                Expanded(
                                  child: Text(
                                    meta != null
                                        ? (isArabic ? meta.titleAr : meta.title)
                                        : "${'common_surah'.tr()} ${localizeNumber(id, context)}",
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black,
                                      fontWeight: FontWeight.w600,
                                      fontSize: responsive.fontSize(14),
                                      fontFamily: isArabic
                                          ? 'IBM Plex Sans Arabic'
                                          : null,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: responsive.iconSize(16),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: responsive.vsp(isLandscape ? 12 : 20)),

                    // Close Button
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: responsive.vsp(12),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.radius(12),
                            ),
                          ),
                        ),
                        child: Text(
                          'common_close'.tr(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsive.fontSize(16),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showChallengeDetails(BuildContext context, List<int> challengeIds) {
    if (challengeIds.isEmpty) return;
    final isArabic = context.locale.languageCode == 'ar';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    showDialog(
      context: context,
      builder: (context) {
        return Center(
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: EdgeInsets.symmetric(
              horizontal: responsive.sp(isLandscape ? 32 : 16),
            ),
            child: Container(
              width: isLandscape
                  ? MediaQuery.of(context).size.width * 0.6
                  : double.infinity,
              constraints: BoxConstraints(
                maxHeight:
                    MediaQuery.of(context).size.height *
                    (isLandscape ? 0.85 : 0.7),
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : Colors.white,
                borderRadius: BorderRadius.circular(responsive.radius(24)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header with gradient
                  Container(
                    margin: EdgeInsets.all(
                      responsive.sp(isLandscape ? 12 : 16),
                    ),
                    padding: EdgeInsets.all(
                      responsive.sp(isLandscape ? 10 : 20),
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.orange.withValues(alpha: 0.2),
                          Colors.amber.withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(
                        responsive.radius(20),
                      ),
                      border: Border.all(
                        color: Colors.orange.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(
                            responsive.sp(isLandscape ? 8 : 12),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.emoji_events,
                            color: Colors.orange,
                            size: responsive.iconSize(isLandscape ? 20 : 28),
                          ),
                        ),
                        SizedBox(width: responsive.sp(16)),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'stats_challenges_done'.tr(),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsive.fontSize(
                                    isLandscape ? 12 : 18,
                                  ),
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontFamily: isArabic
                                      ? 'IBM Plex Sans Arabic'
                                      : null,
                                ),
                              ),
                              if (!isLandscape)
                                SizedBox(height: responsive.sp(4)),
                              Text(
                                isArabic
                                    ? '${challengeIds.length} تحديات مكتملة'
                                    : '${challengeIds.length} challenges completed',
                                style: TextStyle(
                                  fontSize: responsive.fontSize(10),
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.black54,
                                  fontFamily: isArabic
                                      ? 'IBM Plex Sans Arabic'
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Challenge list
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.symmetric(
                        horizontal: responsive.sp(isLandscape ? 12 : 16),
                      ),
                      itemCount: challengeIds.length,
                      itemBuilder: (context, index) {
                        final id = challengeIds[index];
                        final template = kDailyChallengesTemplates
                            .where((t) => t['id'] == id)
                            .firstOrNull;
                        return Container(
                          margin: EdgeInsets.only(
                            bottom: responsive.vsp(isLandscape ? 8 : 12),
                          ),
                          padding: EdgeInsets.all(
                            responsive.sp(isLandscape ? 6 : 16),
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(
                              responsive.radius(16),
                            ),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.08)
                                  : Colors.grey.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Icon with background
                              Container(
                                width: responsive.sp(isLandscape ? 24 : 44),
                                height: responsive.sp(isLandscape ? 24 : 44),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(
                                    responsive.radius(12),
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: template != null
                                    ? Icon(
                                        getChallengeIcon(
                                          template['icon'] as String,
                                        ).icon,
                                        color: getChallengeIcon(
                                          template['icon'] as String,
                                        ).color,
                                        size: responsive.iconSize(
                                          isLandscape ? 18 : 22,
                                        ),
                                      )
                                    : Icon(
                                        Icons.emoji_events,
                                        color: Colors.orange,
                                        size: responsive.iconSize(
                                          isLandscape ? 18 : 22,
                                        ),
                                      ),
                              ),
                              SizedBox(width: responsive.sp(14)),
                              // Title
                              Expanded(
                                child: Text(
                                  (template != null
                                          ? (isArabic
                                                ? template['title_ar']
                                                : template['title'])
                                          : "${'stats_challenges_done'.tr()} #$id") ??
                                      "",
                                  style: TextStyle(
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black87,
                                    fontWeight: FontWeight.w600,
                                    fontSize: responsive.fontSize(
                                      isLandscape ? 10 : 14,
                                    ),
                                    fontFamily: isArabic
                                        ? 'IBM Plex Sans Arabic'
                                        : null,
                                  ),
                                ),
                              ),
                              // Checkmark
                              Container(
                                padding: EdgeInsets.all(responsive.sp(6)),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFF10B981,
                                  ).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  color: const Color(0xFF10B981),
                                  size: responsive.iconSize(12),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  // Bottom button with safe area
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      responsive.sp(isLandscape ? 12 : 16),
                      responsive.sp(isLandscape ? 4 : 8),
                      responsive.sp(isLandscape ? 12 : 16),
                      responsive.sp(isLandscape ? 8 : 16),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: responsive.vsp(isLandscape ? 12 : 16),
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              responsive.radius(14),
                            ),
                          ),
                        ),
                        child: Text(
                          'common_close'.tr(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: responsive.fontSize(12),
                            fontFamily: isArabic
                                ? 'IBM Plex Sans Arabic'
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      barrierDismissible: true,
    );
  }

  void _showInfoDialog(
    BuildContext context,
    String title,
    String subtitle,
    dynamic icon, // Changed from IconData to handle emoji strings
    Color color,
    List<Color>? gradientColors,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => InfoDialog(
        title: title,
        subtitle: subtitle,
        icon: icon,
        iconColor: color,
        gradientColors: gradientColors,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    // Fixed smaller values for landscape
    final horizontalPadding = isLandscape ? 12.0 : responsive.sp(24);
    final verticalPadding = isLandscape ? 6.0 : responsive.sp(24);
    final bottomPadding = isLandscape ? 12.0 : responsive.sp(120);
    final headerFontSize = isLandscape ? 16.0 : responsive.fontSize(28);
    final subtitleFontSize = isLandscape ? 10.0 : responsive.fontSize(14);
    final sectionSpacing = isLandscape ? 10.0 : responsive.sp(32);
    final gridSpacing = isLandscape ? 6.0 : responsive.sp(12);
    final gridAspectRatio = isLandscape ? 1.2 : 1.4;

    return BlocBuilder<StatsCubit, StatsState>(
      // Only rebuild when stats data actually changes
      buildWhen: (previous, current) =>
          previous.isLoading != current.isLoading ||
          previous.period != current.period ||
          previous.selectedMetric != current.selectedMetric ||
          previous.monthlyStats != current.monthlyStats ||
          previous.last7Days.length != current.last7Days.length ||
          previous.weeklyStats.length != current.weeklyStats.length,
      builder: (context, state) {
        final monthlyStats = state.monthlyStats;

        if (state.isLoading && monthlyStats == null) {
          return const Center(child: CircularProgressIndicator());
        }

        // Normalize data for charts using selected metric
        final selectedMetric = state.selectedMetric;
        List<Map<String, dynamic>> chartData = [];
        if (state.period == StatsPeriod.last7Days &&
            state.last7Days.isNotEmpty) {
          final maxValue = state.last7Days
              .map((e) => e.getValueForMetric(selectedMetric))
              .reduce((a, b) => a > b ? a : b)
              .toDouble();
          chartData = state.last7Days.map((point) {
            final value = point.getValueForMetric(selectedMetric);
            return {
              'label': _getDayLabel(context, point.date),
              'val': maxValue > 0 ? value / maxValue : 0.0,
              'rawValue': value,
              'active': _isToday(point.date),
              'isEmpty': value == 0,
            };
          }).toList();
        } else if (state.period == StatsPeriod.weekly &&
            state.weeklyStats.isNotEmpty) {
          final maxValue = state.weeklyStats
              .map((e) => e.getValueForMetric(selectedMetric))
              .reduce((a, b) => a > b ? a : b)
              .toDouble();
          chartData = state.weeklyStats.map((point) {
            final value = point.getValueForMetric(selectedMetric);
            return {
              'label': point.label,
              'val': maxValue > 0 ? value / maxValue : 0.0,
              'rawValue': value,
              'active': _isCurrentWeek(point.weekStart),
              'isEmpty': value == 0,
            };
          }).toList();
        }

        return RefreshIndicator(
          onRefresh: () async {
            await context.read<StatsCubit>().loadStats();
          },
          color: const Color(0xFF059669),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              verticalPadding,
              horizontalPadding,
              bottomPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isLandscape) const Gap(20),
                // Header
                Text(
                  'stats_your_progress'.tr(),
                  style: TextStyle(
                    fontSize: headerFontSize,
                    fontWeight: FontWeight.bold,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'stats_track_journey'.tr(),
                  style: TextStyle(
                    fontSize: subtitleFontSize,
                    fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: sectionSpacing),

                // 1. Overview Grid - uses landscape-aware values
                LayoutBuilder(
                  builder: (context, constraints) {
                    // In landscape, use 4 columns; otherwise 2-3 based on width
                    final crossAxisCount = isLandscape
                        ? 4
                        : (constraints.maxWidth > 400 ? 3 : 2);

                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: gridSpacing,
                      crossAxisSpacing: gridSpacing,
                      childAspectRatio: gridAspectRatio,
                      children: [
                        StatCard(
                          title: localizeNumber(
                            monthlyStats?.totalAyahsRead ?? 0,
                            context,
                          ),
                          subtitle: 'stats_ayahs_read'.tr(),
                          icon: FlutterIslamicIcons.quran,
                          gradientColors: const [
                            Color(0xFF059669),
                            Color(0xFF115E59),
                          ],
                          onTap: () => _showInfoDialog(
                            context,
                            'stats_ayahs_read'.tr(),
                            '${'stats_ayahs_read_desc'.tr()}\n${localizeNumber(monthlyStats?.totalAyahsRead ?? 0, context)}',
                            FlutterIslamicIcons.quran,
                            Colors.green,
                            const [Color(0xFF059669), Color(0xFF115E59)],
                          ),
                        ),
                        StatCard(
                          title: isArabic
                              ? _formatArabicReadingTime(
                                  monthlyStats?.formattedReadingTime ?? '0h',
                                  context,
                                )
                              : monthlyStats?.formattedReadingTime ?? '0h',
                          subtitle: 'stats_reading_time'.tr(),
                          icon: Icons.access_time_rounded,
                          gradientColors: const [
                            Color(0xFF2563EB),
                            Color(0xFF3730A3),
                          ],
                          onTap: () => _showInfoDialog(
                            context,
                            'stats_reading_time'.tr(),
                            '${'stats_time_reading_desc'.tr()}\n${isArabic ? _formatArabicReadingTime(monthlyStats?.formattedReadingTime ?? '0h', context) : monthlyStats?.formattedReadingTime ?? '0h'}',
                            Icons.access_time_rounded,
                            Colors.blueAccent,
                            const [Color(0xFF2563EB), Color(0xFF3730A3)],
                          ),
                        ),
                        //lola
                        StatCard(
                          title: localizeNumber(
                            monthlyStats?.surahsCompleted ?? 0,
                            context,
                          ),
                          subtitle: 'stats_surahs_read'.tr(),
                          icon: FlutterIslamicIcons.solidMosque,
                          gradientColors: const [
                            Color(0xFF9333EA),
                            Color(0xFF86198F),
                          ],
                          onTap: () => _showInfoDialog(
                            context,
                            'stats_surahs_read'.tr(),
                            '${'stats_surahs_read_desc'.tr()}\n${localizeNumber(monthlyStats?.surahsCompleted ?? 0, context)}',
                            FlutterIslamicIcons.solidMosque,
                            Colors.purpleAccent,
                            const [Color(0xFF9333EA), Color(0xFF86198F)],
                          ),
                        ),
                        StatCard(
                          title: _formatListeningTime(
                            monthlyStats?.listeningMinutes ?? 0,
                            context,
                          ),
                          subtitle: 'stats_listening_time'.tr(),
                          icon: Icons.headphones_rounded,
                          gradientColors: const [
                            Color(0xFFF97316),
                            Color(0xFFB91C1C),
                          ],
                          onTap: () => _showInfoDialog(
                            context,
                            'stats_listening_time'.tr(),
                            '${'stats_listening_time_desc'.tr()}\n${_formatListeningTime(monthlyStats?.listeningMinutes ?? 0, context)}',
                            Icons.headphones_rounded,
                            Colors.orangeAccent,
                            const [Color(0xFFF97316), Color(0xFFB91C1C)],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                SizedBox(height: sectionSpacing),

                // 2. Completion Section
                SectionHeader(
                  title: 'stats_completion'.tr(),
                  icon: Icons.check_circle_outline,
                  color: Colors.blue,
                ),
                SizedBox(height: isLandscape ? 8.0 : responsive.sp(16)),
                Column(
                  children: [
                    CompletionItem(
                      label: 'stats_quran_completion'.tr(),
                      value:
                          '${localizeNumber(monthlyStats?.quranProgress ?? 0, context)}%',
                      percent: (monthlyStats?.quranProgress ?? 0) / 100,
                      color: Colors.blue,
                      displayValue:
                          '${localizeNumber(monthlyStats?.quranProgress ?? 0, context)}%',
                      isDark: isDark,
                    ),
                    CompletionItem(
                      label: 'stats_surahs_completed'.tr(),
                      value:
                          '${localizeNumber(monthlyStats?.surahsCompleted ?? 0, context)}/${localizeNumber(114, context)}',
                      percent: (monthlyStats?.surahsCompleted ?? 0) / 114,
                      color: Colors.blue,
                      displayValue:
                          '${localizeNumber(monthlyStats?.surahsCompleted ?? 0, context)}/${localizeNumber(114, context)}',
                      isDark: isDark,
                      onTap: () => _showSurahDetails(
                        context,
                        state.monthlyStats?.surahsCompletedIds ?? [],
                      ),
                    ),
                    CompletionItem(
                      label: 'stats_daily_challenges'.tr(),
                      value:
                          '${localizeNumber(monthlyStats?.dailyChallengesCompleted ?? 0, context)}/${localizeNumber(90, context)}',
                      percent: (90 > 0)
                          ? ((monthlyStats?.dailyChallengesCompleted ?? 0) / 90)
                          : 0.0,
                      color: Colors.orange,
                      displayValue:
                          '${localizeNumber(monthlyStats?.dailyChallengesCompleted ?? 0, context)}/${localizeNumber(90, context)}',
                      isDark: isDark,
                      onTap: () => _showChallengeDetails(
                        context,
                        state.monthlyStats?.challengesCompletedIds ?? [],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sectionSpacing),

                // 3. Activity Chart
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: SectionHeader(
                        title: 'stats_activity'.tr(),
                        icon: Icons.trending_up_rounded,
                        color: Colors.blue,
                      ),
                    ),
                    // Chart Toggles + Date Picker
                    Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E293B)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(
                          isLandscape ? 8.0 : responsive.radius(12),
                        ),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.grey.shade300,
                        ),
                      ),
                      padding: EdgeInsets.all(
                        isLandscape ? 3.0 : responsive.sp(4),
                      ),
                      child: Row(
                        children: [
                          _buildPeriodToggle(
                            context,
                            'stats_week'.tr(),
                            StatsPeriod.last7Days,
                            state.period,
                            responsive,
                          ),
                          _buildPeriodToggle(
                            context,
                            'stats_month'.tr(),
                            StatsPeriod.weekly,
                            state.period,
                            responsive,
                          ),
                          GestureDetector(
                            onTap: () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate:
                                    state.selectedDate ?? DateTime.now(),
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                                builder: (context, child) {
                                  return Theme(
                                    data: Theme.of(context).copyWith(
                                      colorScheme: const ColorScheme.dark(
                                        primary: Color(0xFF059669),
                                        onPrimary: Colors.white,
                                        surface: Color(0xFF1E293B),
                                        onSurface: Colors.white,
                                      ),
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (picked != null) {
                                // ignore: use_build_context_synchronously
                                context.read<StatsCubit>().loadStatsByDate(
                                  picked,
                                );
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: EdgeInsets.symmetric(
                                horizontal: isLandscape ? 6.0 : 10,
                                vertical: isLandscape ? 3.0 : 4,
                              ),
                              decoration: BoxDecoration(
                                color: state.period == StatsPeriod.specificDate
                                    ? const Color(0xFF475569)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  isLandscape ? 8.0 : 12,
                                ),
                              ),
                              child: Icon(
                                Icons.calendar_today,
                                size: isLandscape ? 10.0 : 14,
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
                SizedBox(height: isLandscape ? 8.0 : 16.0),
                Container(
                  height: state.period == StatsPeriod.specificDate
                      ? null
                      : (isLandscape ? 120.0 : 200),
                  padding: EdgeInsets.all(isLandscape ? 10.0 : 24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(isLandscape ? 8.0 : 12),
                    gradient: isDark
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF1E293B).withValues(alpha: 0.6),
                              const Color(0xFF0F172A).withValues(alpha: 0.4),
                            ],
                          )
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.8),
                              Colors.grey.shade100.withValues(alpha: 0.6),
                            ],
                          ),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: state.period == StatsPeriod.specificDate
                      ? _buildDateStatsView(context, state, isDark)
                      : chartData.isEmpty
                      ? Center(
                          child: Text(
                            'stats_no_data'.tr(),
                            style: TextStyle(
                              fontFamily: isArabic
                                  ? 'IBM Plex Sans Arabic'
                                  : null,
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
                            // Get the metric-specific label and unit
                            String metricLabel;
                            String unit;
                            switch (selectedMetric) {
                              case ChartMetric.ayahsRead:
                                metricLabel = 'stats_metric_ayahs_read'.tr();
                                unit = 'stats_ayahs'.tr();
                                break;
                              case ChartMetric.surahsCompleted:
                                metricLabel = 'stats_metric_surahs_completed'
                                    .tr();
                                unit = 'stats_surahs'.tr();
                                break;
                              case ChartMetric.listeningMinutes:
                                metricLabel = 'stats_metric_listening_minutes'
                                    .tr();
                                unit = 'stats_minutes'.tr();
                                break;
                              case ChartMetric.readingMinutes:
                                metricLabel = 'stats_metric_reading_minutes'
                                    .tr();
                                unit = 'stats_minutes'.tr();
                                break;
                            }
                            return Expanded(
                              child: GestureDetector(
                                onTap: () => _showInfoDialog(
                                  context,
                                  data['label'] as String,
                                  '${localizeNumber(data['rawValue'] as int, context)} $unit\n($metricLabel)',
                                  Icons.bar_chart_rounded,
                                  Colors.blueAccent,
                                  [
                                    Colors.blueAccent.withValues(alpha: 0.8),
                                    Colors.blue.shade900,
                                  ],
                                ),
                                child: ChartBar(
                                  heightFactor: data['val'],
                                  label: data['label'],
                                  isActive: data['active'] ?? false,
                                  isEmpty: data['isEmpty'] ?? false,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
                SizedBox(height: isLandscape ? 8.0 : 12.0),

                // Metric Switcher
                if (state.period != StatsPeriod.specificDate)
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF1E293B)
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(
                          isLandscape ? 8.0 : responsive.radius(12),
                        ),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.grey.shade300,
                        ),
                      ),
                      padding: EdgeInsets.all(
                        isLandscape ? 8.0 : responsive.sp(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildMetricToggle(
                            context,
                            ChartMetric.ayahsRead,
                            Icons.menu_book_rounded,
                            state.selectedMetric,
                            responsive,
                          ),
                          _buildMetricToggle(
                            context,
                            ChartMetric.surahsCompleted,
                            Icons.check_circle_outline,
                            state.selectedMetric,
                            responsive,
                          ),
                          _buildMetricToggle(
                            context,
                            ChartMetric.readingMinutes,
                            Icons.access_time_rounded,
                            state.selectedMetric,
                            responsive,
                          ),
                          _buildMetricToggle(
                            context,
                            ChartMetric.listeningMinutes,
                            Icons.headphones_rounded,
                            state.selectedMetric,
                            responsive,
                          ),
                        ],
                      ),
                    ),
                  ),
                SizedBox(height: sectionSpacing),

                // 4. Achievements Grid
                SectionHeader(
                  title: 'stats_achievements'.tr(),
                  icon: Icons.emoji_events,
                  color: Colors.amber,
                ),
                SizedBox(height: isLandscape ? 8.0 : 16.0),
                AchievementsGrid(
                  isDark: isDark,
                  onAchievementTap: (ctx, title, sub, icon, col) =>
                      _showInfoDialog(ctx, title, sub, icon, col, null),
                ),
                SizedBox(height: sectionSpacing),

                // 5. Summary Cards
                SectionHeader(
                  title: 'stats_additional'.tr(),
                  icon: Icons.insights_rounded,
                  color: Colors.indigo,
                ),
                SizedBox(height: isLandscape ? 6.0 : 12.0),
                Row(
                  children: [
                    Expanded(
                      child: SummaryCard(
                        title: localizeNumber(
                          monthlyStats?.totalAzkarAndDuas ?? 0,
                          context,
                        ),
                        subtitle: 'stats_azkar_duas'.tr(),
                        icon: FlutterIslamicIcons.solidTasbihHand,
                        color: Colors.indigo,
                        isDark: isDark,
                        isCompact: isLandscape,
                        onTap: () => _showInfoDialog(
                          context,
                          'stats_azkar_duas'.tr(),
                          'stats_azkar_duas_desc'.tr(
                            namedArgs: {
                              'count': localizeNumber(
                                monthlyStats?.totalAzkarAndDuas ?? 0,
                                context,
                              ),
                            },
                          ),
                          FlutterIslamicIcons.solidTasbihHand,
                          Colors.indigo,
                          [Colors.indigo.shade400, Colors.indigo.shade900],
                        ),
                      ),
                    ),
                    SizedBox(width: isLandscape ? 8 : 16),
                    Expanded(
                      child: SummaryCard(
                        title: localizeNumber(
                          monthlyStats?.ahadithRead ?? 0,
                          context,
                        ),
                        subtitle: 'stats_ahadith_read'.tr(),
                        icon: FlutterIslamicIcons.quran,
                        color: Colors.teal,
                        isDark: isDark,
                        isCompact: isLandscape,
                        onTap: () => _showInfoDialog(
                          context,
                          'stats_ahadith_read'.tr(),
                          'stats_ahadith_read_desc'.tr(
                            namedArgs: {
                              'count': localizeNumber(
                                monthlyStats?.ahadithRead ?? 0,
                                context,
                              ),
                            },
                          ),
                          FlutterIslamicIcons.quran,
                          Colors.teal,
                          [Colors.teal.shade400, Colors.teal.shade900],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
          color: isActive ? const Color(0xFF475569) : Colors.transparent,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey,
            fontSize: fontSize,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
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
            color: isActive ? const Color(0xFF475569) : Colors.transparent,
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
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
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
              color: const Color(0xFF059669),
            ),
            SizedBox(width: responsive.sp(8)),
            Flexible(
              child: Text(
                'stats_for_date'.tr(namedArgs: {'date': formattedDate}),
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: responsive.fontSize(16),
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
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
          _formatReadingTime(dateStats.readingTimeMinutes, context),
          Icons.access_time,
          Colors.blue,
        ),
        _buildDateStatRow(
          context,
          'stats_listening_time'.tr(),
          '${localizeNumber(dateStats.listeningMinutes, context)} ${'common_m'.tr()}',
          Icons.headphones,
          Colors.purple,
        ),
        _buildDateStatRow(
          context,
          'stats_ayahs_read'.tr(),
          localizeNumber(dateStats.ayahsCompleted, context),
          Icons.menu_book,
          Colors.green,
          // onTap: () => _showSurahDetails(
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
          onTap: () =>
              _showChallengeDetails(context, dateStats.challengesCompletedIds),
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
                  fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                  fontSize: responsive.fontSize(13),
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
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

  String _formatArabicReadingTime(String time, BuildContext context) {
    // time is usually "2h 30m" or "45m" or "1.5h"
    if (time.contains('h')) {
      final parts = time.split(' ');
      String result = "";
      for (final part in parts) {
        if (part.contains('h')) {
          final val = double.tryParse(part.replaceAll('h', '')) ?? 0.0;
          final displayedVal = val == val.toInt() ? val.toInt() : val;
          result +=
              "${localizeNumber(displayedVal, context)} ${'prayer_h'.tr()} ";
        } else if (part.contains('m')) {
          final val = double.tryParse(part.replaceAll('m', '')) ?? 0.0;
          final displayedVal = val == val.toInt() ? val.toInt() : val;
          result +=
              "${localizeNumber(displayedVal, context)} ${'common_m'.tr()}";
        }
      }
      return result.trim();
    } else {
      final val = double.tryParse(time.replaceAll('m', '')) ?? 0.0;
      final displayedVal = val == val.toInt() ? val.toInt() : val;
      return "${localizeNumber(displayedVal, context)} ${'common_m'.tr()}";
    }
  }

  String _formatReadingTime(double minutes, BuildContext context) {
    if (minutes < 1 && minutes > 0) {
      // Show in seconds if less than 1 minute but greater than 0
      final seconds = (minutes * 60).round();
      return '${localizeNumber(seconds, context)} ${'common_s'.tr()}';
    } else if (minutes < 60) {
      // Show in minutes if less than 60 minutes
      // Round to 1 decimal place for sub-minute precision
      final displayMinutes = minutes < 10
          ? double.parse(minutes.toStringAsFixed(1))
          : minutes.round();
      return '${localizeNumber(displayMinutes, context)} ${'common_min'.tr()}';
    } else {
      // Show in hours and minutes if 60 or more minutes
      final hours = minutes ~/ 60;
      final remainingMinutes = (minutes % 60).round();

      if (remainingMinutes == 0) {
        return '${localizeNumber(hours, context)} ${'prayer_h'.tr()}';
      } else {
        return '${localizeNumber(hours, context)} ${'prayer_h'.tr()} ${localizeNumber(remainingMinutes, context)} ${'common_m'.tr()}';
      }
    }
  }

  String _formatListeningTime(int minutes, BuildContext context) {
    if (minutes < 60) {
      // Show in minutes if less than 60 minutes
      return '${localizeNumber(minutes, context)} ${'common_min'.tr()}';
    } else {
      // Show in hours and minutes if 60 or more minutes
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;

      if (remainingMinutes == 0) {
        return '${localizeNumber(hours, context)} ${'prayer_h'.tr()}';
      } else {
        return '${localizeNumber(hours, context)} ${'prayer_h'.tr()} ${localizeNumber(remainingMinutes, context)} ${'common_m'.tr()}';
      }
    }
  }
}
