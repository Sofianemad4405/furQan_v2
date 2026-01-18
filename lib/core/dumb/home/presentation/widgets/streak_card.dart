import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/core/services/streak_messaging.dart';
import 'package:furqan/core/services/streak_service.dart';

/// A beautifully redesigned streak card with spiritual aesthetics
/// and context-aware, honest messaging.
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

class _StreakCardState extends State<StreakCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _glowController;
  late Animation<double> _glowAnimation;
  final StreakService _streakService = const StreakService();

  bool get _wasActiveToday =>
      _streakService.wasActiveToday(lastActiveDate: widget.lastActivityDate);

  bool get _isAtRisk =>
      _streakService.isStreakAtRisk(lastActiveDate: widget.lastActivityDate);

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Color get _primaryColor {
    if (widget.streak == 0) {
      return const Color(0xFF64748B); // Slate for no streak
    }
    if (_isAtRisk && !_wasActiveToday) {
      return const Color(0xFFEF4444); // Red for at risk
    }
    if (_wasActiveToday) {
      return const Color(0xFF10B981); // Green for active today
    }
    return const Color(0xFFF59E0B); // Amber for active streak
  }

  Color get _secondaryColor {
    if (widget.streak == 0) {
      return const Color(0xFF94A3B8);
    }
    if (_isAtRisk && !_wasActiveToday) {
      return const Color(0xFFFCA5A5);
    }
    if (_wasActiveToday) {
      return const Color(0xFF6EE7B7);
    }
    return const Color(0xFFFCD34D);
  }

  IconData get _statusIcon {
    if (widget.streak == 0) {
      return Icons.eco_outlined;
    }
    if (_wasActiveToday) {
      return Icons.check_circle_outline_rounded;
    }
    if (_isAtRisk) {
      return Icons.hourglass_top_rounded;
    }
    return Icons.local_fire_department_rounded;
  }

  void _showStreakInfoDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _StreakInfoDialog(
        isDark: widget.isDark,
        streak: widget.streak,
        maxStreak: widget.maxStreak,
        wasActiveToday: _wasActiveToday,
        isAtRisk: _isAtRisk,
        primaryColor: _primaryColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final fontFamily = isArabic ? 'IBM Plex Sans Arabic' : null;

    return GestureDetector(
      onTap: _showStreakInfoDialog,
      child: AnimatedBuilder(
        animation: _glowAnimation,
        builder: (context, child) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: widget.isDark
                    ? [
                        _primaryColor.withValues(alpha: 0.15),
                        _primaryColor.withValues(alpha: 0.05),
                      ]
                    : [
                        _primaryColor.withValues(alpha: 0.08),
                        _secondaryColor.withValues(alpha: 0.04),
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _primaryColor.withValues(alpha: 0.2),
                width: 1,
              ),
              boxShadow: widget.streak > 0 && _wasActiveToday
                  ? [
                      BoxShadow(
                        color: _primaryColor.withValues(
                          alpha: _glowAnimation.value * 0.3,
                        ),
                        blurRadius: 20,
                        spreadRadius: -5,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: Icon + Label + Info button
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _primaryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(_statusIcon, color: _primaryColor, size: 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.streak == 0
                            ? 'streak_title_start'.tr()
                            : 'streak_title_active'.tr(),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _primaryColor,
                          letterSpacing: 0.5,
                          fontFamily: fontFamily,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: _primaryColor.withValues(alpha: 0.5),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Main content row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Streak number
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                localizeNumber(widget.streak, context),
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: widget.isDark
                                      ? Colors.white
                                      : _primaryColor,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.streak == 1
                                    ? 'streak_day_singular'.tr()
                                    : 'streak_day_plural'.tr(),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: widget.isDark
                                      ? Colors.white70
                                      : _primaryColor.withValues(alpha: 0.7),
                                  fontFamily: fontFamily,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Context-aware message
                          Text(
                            StreakMessaging.getMessage(
                              widget.streak,
                              wasActiveToday: _wasActiveToday,
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              color: widget.isDark
                                  ? Colors.white60
                                  : Colors.black54,
                              fontFamily: fontFamily,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Status indicator
                    if (widget.streak > 0) _buildStatusBadge(fontFamily),
                  ],
                ),

                // Subtitle/warning message
                if (widget.streak > 0) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _wasActiveToday
                              ? Icons.check_circle_rounded
                              : Icons.schedule_rounded,
                          size: 14,
                          color: _wasActiveToday
                              ? const Color(0xFF10B981)
                              : _isAtRisk
                              ? const Color(0xFFEF4444)
                              : Colors.grey,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            StreakMessaging.getSubtitle(
                              widget.streak,
                              wasActiveToday: _wasActiveToday,
                              isStreakAtRisk: _isAtRisk,
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: widget.isDark
                                  ? Colors.white54
                                  : Colors.black45,
                              fontFamily: fontFamily,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusBadge(String? fontFamily) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _primaryColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            StreakMessaging.getEmoji(widget.streak),
            style: const TextStyle(fontSize: 14),
          ),
          if (widget.maxStreak > 0 && widget.streak >= widget.maxStreak) ...[
            const SizedBox(width: 4),
            Text(
              'streak_best'.tr(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: _primaryColor,
                fontFamily: fontFamily,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Dialog showing detailed streak information
class _StreakInfoDialog extends StatelessWidget {
  const _StreakInfoDialog({
    required this.isDark,
    required this.streak,
    required this.maxStreak,
    required this.wasActiveToday,
    required this.isAtRisk,
    required this.primaryColor,
  });

  final bool isDark;
  final int streak;
  final int maxStreak;
  final bool wasActiveToday;
  final bool isAtRisk;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final fontFamily = isArabic ? 'IBM Plex Sans Arabic' : null;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header with gradient
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primaryColor.withValues(alpha: 0.15),
                    primaryColor.withValues(alpha: 0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  // Streak number with emoji
                  Text(
                    StreakMessaging.getEmoji(streak),
                    style: const TextStyle(fontSize: 40),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizeNumber(streak, context),
                    style: TextStyle(
                      fontSize: 56,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : primaryColor,
                    ),
                  ),
                  Text(
                    streak == 1
                        ? 'streak_day_singular'.tr()
                        : 'streak_day_plural'.tr(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? Colors.white70
                          : primaryColor.withValues(alpha: 0.7),
                      fontFamily: fontFamily,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Best streak chip
                  if (maxStreak > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.emoji_events_rounded,
                            size: 16,
                            color: isDark
                                ? Colors.amber[300]
                                : Colors.amber[700],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'streak_best_record'.tr(
                              namedArgs: {
                                'days': localizeNumber(maxStreak, context),
                              },
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white70 : Colors.black54,
                              fontFamily: fontFamily,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Scrollable content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Activities that count
                    _buildSection(
                      context,
                      icon: Icons.auto_awesome_rounded,
                      title: 'streak_what_counts'.tr(),
                      color: const Color(0xFF8B5CF6),
                      fontFamily: fontFamily,
                      child: Column(
                        children: StreakMessaging.getCountingActivities()
                            .map(
                              (activity) =>
                                  _buildActivityItem(activity, fontFamily),
                            )
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // How it works
                    _buildSection(
                      context,
                      icon: Icons.lightbulb_outline_rounded,
                      title: 'streak_how_it_works'.tr(),
                      color: const Color(0xFF3B82F6),
                      fontFamily: fontFamily,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoRow(
                            '✅',
                            'streak_rule_active'.tr(),
                            fontFamily,
                          ),
                          _buildInfoRow(
                            '⏭️',
                            'streak_rule_consecutive'.tr(),
                            fontFamily,
                          ),
                          _buildInfoRow(
                            '🔄',
                            'streak_rule_reset'.tr(),
                            fontFamily,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tips
                    _buildSection(
                      context,
                      icon: Icons.tips_and_updates_rounded,
                      title: 'streak_tips_title'.tr(),
                      color: const Color(0xFFF59E0B),
                      fontFamily: fontFamily,
                      child: Column(
                        children: StreakMessaging.getTips()
                            .take(3)
                            .map((tip) => _buildTipItem(tip, fontFamily))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Close button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    backgroundColor: primaryColor.withValues(alpha: 0.1),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'streak_close'.tr(),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                      fontFamily: fontFamily,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required String? fontFamily,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
                fontFamily: fontFamily,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.03)
                : Colors.grey.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.grey.withValues(alpha: 0.1),
            ),
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildActivityItem(String activity, String? fontFamily) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: primaryColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              activity,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white70 : Colors.black54,
                fontFamily: fontFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String emoji, String text, String? fontFamily) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white70 : Colors.black54,
                fontFamily: fontFamily,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem(String tip, String? fontFamily) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 12)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.black45,
                fontFamily: fontFamily,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
