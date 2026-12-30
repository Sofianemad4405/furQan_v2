import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/services/streak_messaging.dart';
import 'package:furqan/core/services/streak_service.dart';

/// Streak card with the classic fire design and context-aware messaging.
class StreakCard extends StatefulWidget {
  const StreakCard({
    super.key,
    required this.isDark,
    required this.streak,
    this.maxStreak = 0,
    this.lastActivityDate,
  });

  final bool isDark;
  final int streak;
  final int maxStreak;
  final DateTime? lastActivityDate;

  @override
  State<StreakCard> createState() => _StreakCardState();
}

class _StreakCardState extends State<StreakCard> {
  final StreakService _streakService = const StreakService();

  bool get _wasActiveToday =>
      _streakService.wasActiveToday(lastActiveDate: widget.lastActivityDate);

  bool get _isAtRisk =>
      _streakService.isStreakAtRisk(lastActiveDate: widget.lastActivityDate);

  void _showStreakInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        final size = MediaQuery.of(ctx).size;
        final isLandscape = size.width > size.height;

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: isLandscape ? 32 : 16),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: isLandscape ? size.height * 0.9 : size.height * 0.85,
              maxWidth: isLandscape ? 700 : 400,
            ),
            decoration: BoxDecoration(
              color: widget.isDark ? FurqanColors.night : Colors.white,
              borderRadius: BorderRadius.circular(isLandscape ? 16 : 24),
            ),
            child: isLandscape
                ? _buildLandscapeDialogContent(ctx)
                : _buildPortraitDialogContent(ctx),
          ),
        );
      },
    );
  }

  Widget _buildLandscapeDialogContent(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.all(FurqanSpace.lg),
      child: Row(
        children: [
          // Left side - Icon and Stats
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    color: Colors.orange,
                    size: 36,
                  ),
                ),
                const SizedBox(height: FurqanSpace.md),
                Text(
                  'home_streak_journey'.tr(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontFamily: context.locale.languageCode == 'ar'
                        ? FurqanType.arabicFamily
                        : null,
                  ),
                ),
                const SizedBox(height: FurqanSpace.lg),
                Row(
                  children: [
                    Expanded(
                      child: _buildCompactStatCard(
                        'home_current_streak'.tr(),
                        localizeNumber(widget.streak, context),
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: FurqanSpace.sm),
                    Expanded(
                      child: _buildCompactStatCard(
                        'home_best_streak'.tr(),
                        localizeNumber(widget.maxStreak, context),
                        FurqanColors.emeraldBright,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: FurqanSpace.lg),
          // Right side - Explanation and Button
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(FurqanSpace.md),
                  decoration: BoxDecoration(
                    color: widget.isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(FurqanRadius.md),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 14,
                            color: Colors.blue[400],
                          ),
                          const SizedBox(width: FurqanSpace.sm),
                          Text(
                            'home_how_streaks_work'.tr(),
                            style: TextStyle(
                              fontSize: FurqanType.caption,
                              fontWeight: FontWeight.bold,
                              color: widget.isDark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: FurqanSpace.sm),
                      _buildCompactExplanationItem(
                        '📖',
                        'home_streak_read_ayah'.tr(),
                      ),
                      _buildCompactExplanationItem(
                        '🎧',
                        'home_streak_listen_surah'.tr(),
                      ),
                      _buildCompactExplanationItem(
                        '📿',
                        'home_streak_complete_challenge'.tr(),
                      ),
                      _buildCompactExplanationItem(
                        '🤲',
                        'home_streak_recite_adhkar'.tr(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: FurqanSpace.md),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'home_keep_fire_burning'.tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: FurqanType.caption,
                      fontFamily: context.locale.languageCode == 'ar'
                          ? FurqanType.arabicFamily
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: widget.isDark ? Colors.white60 : Colors.black54,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: FurqanSpace.xs),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactExplanationItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: FurqanType.caption)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 10,
                color: widget.isDark ? Colors.white70 : Colors.black54,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitDialogContent(BuildContext ctx) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Scrollable content
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: FurqanSpace.xxl),
                // Fire icon with glow effect
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withValues(alpha: 0.2),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_fire_department_rounded,
                    color: Colors.orange,
                    size: 52,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'home_streak_journey'.tr(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : Colors.black87,
                    fontFamily: context.locale.languageCode == 'ar'
                        ? FurqanType.arabicFamily
                        : null,
                  ),
                ),
                const SizedBox(height: 28),
                // Stats cards (side by side)
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'home_current_streak'.tr(),
                        localizeNumber(widget.streak, context),
                        (widget.streak == 1
                                ? 'streak_day_singular'
                                : 'streak_day_plural')
                            .tr(),
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: FurqanSpace.md),
                    Expanded(
                      child: _buildStatCard(
                        'home_best_streak'.tr(),
                        localizeNumber(widget.maxStreak, context),
                        (widget.maxStreak == 1
                                ? 'streak_day_singular'
                                : 'streak_day_plural')
                            .tr(),
                        FurqanColors.emeraldBright,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: FurqanSpace.xl),
                // Explanation card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: widget.isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: widget.isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.grey.shade200,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(FurqanSpace.sm),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: Colors.blue[400],
                            ),
                          ),
                          const SizedBox(width: FurqanSpace.md),
                          Text(
                            'home_how_streaks_work'.tr(),
                            style: TextStyle(
                              fontSize: FurqanType.body,
                              fontWeight: FontWeight.bold,
                              color: widget.isDark
                                  ? Colors.white
                                  : Colors.black87,
                              fontFamily: context.locale.languageCode == 'ar'
                                  ? FurqanType.arabicFamily
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: FurqanSpace.lg),
                      _buildExplanationItem('📖', 'home_streak_read_ayah'.tr()),
                      _buildExplanationItem(
                        '🎧',
                        'home_streak_listen_surah'.tr(),
                      ),
                      _buildExplanationItem(
                        '📿',
                        'home_streak_complete_challenge'.tr(),
                      ),
                      _buildExplanationItem(
                        '🤲',
                        'home_streak_recite_adhkar'.tr(),
                      ),
                      const SizedBox(height: FurqanSpace.md),
                      Container(
                        padding: const EdgeInsets.all(FurqanSpace.md),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(FurqanRadius.md),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.tips_and_updates_rounded,
                              color: Colors.orange,
                              size: 18,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'home_streak_explanation'.tr(),
                                style: TextStyle(
                                  fontSize: FurqanType.caption,
                                  height: 1.5,
                                  color: widget.isDark
                                      ? Colors.white70
                                      : Colors.black54,
                                  fontFamily:
                                      context.locale.languageCode == 'ar'
                                      ? FurqanType.arabicFamily
                                      : null,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
        // Fixed bottom button with safe area
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'home_keep_fire_burning'.tr(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: FurqanType.body,
                  fontFamily: context.locale.languageCode == 'ar'
                      ? FurqanType.arabicFamily
                      : null,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, String unit, Color color) {
    return Container(
      padding: const EdgeInsets.all(FurqanSpace.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(FurqanRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: FurqanType.minimum,
              fontWeight: FontWeight.w500,
              color: widget.isDark ? Colors.white60 : Colors.black54,
              fontFamily: context.locale.languageCode == 'ar'
                  ? FurqanType.arabicFamily
                  : null,
            ),
          ),
          const SizedBox(height: FurqanSpace.sm),
          Text(
            value,
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              fontSize: FurqanType.caption,
              fontWeight: FontWeight.w500,
              color: color.withValues(alpha: 0.8),
              fontFamily: context.locale.languageCode == 'ar'
                  ? FurqanType.arabicFamily
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplanationItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: FurqanSpace.sm),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: FurqanType.label,
                color: widget.isDark ? Colors.white70 : Colors.black54,
                fontFamily: context.locale.languageCode == 'ar'
                    ? FurqanType.arabicFamily
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    // Get context-aware message
    final streakMessage = StreakMessaging.getMessage(
      widget.streak,
      wasActiveToday: _wasActiveToday,
    );

    // Determine status color and indicator
    Color statusColor = Colors.orange;
    String? statusIndicator;

    if (_wasActiveToday) {
      statusColor = FurqanColors.emeraldBright; // Green
      statusIndicator = '✓';
    } else if (_isAtRisk && widget.streak > 0) {
      statusColor = const Color(0xFFEF4444); // Red
      statusIndicator = '!';
    }

    return GestureDetector(
      onTap: _showStreakInfoDialog,
      child: Container(
        padding: const EdgeInsets.all(FurqanSpace.xl),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: widget.isDark
                ? [
                    const Color(0xFF7C2D12).withValues(alpha: 0.6),
                    const Color(0xFF451A03).withValues(alpha: 0.6),
                  ]
                : [const Color(0xFFFFF7ED), const Color(0xFFFFEDD5)],
          ),
          borderRadius: BorderRadius.circular(FurqanRadius.xl),
          border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
        ),
        child: Stack(
          children: [
            // Large transparent fire icon - position adapts to RTL/LTR
            // PositionedDirectional(
            //   end: -30,
            //   top: -10,
            //   bottom: -10,
            //   start: 170,
            //   child: Icon(
            //     Icons.local_fire_department_rounded,
            //     size: 100,
            //     color: Colors.orange.withValues(alpha: 0.1),
            //   ),
            // ),
            // Content
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_rounded,
                            color: statusColor,
                            size: 20,
                          ),
                          const SizedBox(width: FurqanSpace.xs),
                          Text(
                            'home_your_streak'.tr(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                              fontFamily: isArabic
                                  ? FurqanType.arabicFamily
                                  : null,
                            ),
                          ),
                          const SizedBox(width: FurqanSpace.sm),
                          // Status indicator
                          if (statusIndicator != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(FurqanRadius.sm),
                              ),
                              child: Text(
                                statusIndicator,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: statusColor,
                                ),
                              ),
                            )
                          else
                            Icon(
                              Icons.info_outline,
                              size: 14,
                              color: Colors.orange.withValues(alpha: 0.6),
                            ),
                        ],
                      ),
                      const SizedBox(height: FurqanSpace.xs),
                      Text(
                        (widget.streak == 1 ? 'home_day' : 'home_days').tr(
                          namedArgs: {
                            'count': localizeNumber(widget.streak, context),
                          },
                        ),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: widget.isDark
                              ? Colors.white
                              : const Color(0xFF431407),
                        ),
                      ),
                      const SizedBox(height: FurqanSpace.xs),
                      // Context-aware message from StreakMessaging
                      Text(
                        streakMessage,
                        style: TextStyle(
                          fontSize: FurqanType.caption,
                          color: widget.isDark
                              ? Colors.orange[100]
                              : Colors.orange[800],
                          fontFamily: isArabic ? FurqanType.arabicFamily : null,
                        ),
                      ),
                    ],
                  ),
                ),
                // Streak emoji badge
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: statusColor, width: 2),
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    StreakMessaging.getEmoji(widget.streak),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
