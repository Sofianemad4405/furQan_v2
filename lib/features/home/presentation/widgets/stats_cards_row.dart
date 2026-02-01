import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/home/presentation/widgets/stat_card.dart';
import 'package:furqan/core/utils/localization_utils.dart';

/// Helper to build an animated value for numeric values, or static text for time strings
Widget _buildAnimatedOrStaticValue(
  BuildContext context,
  String value,
  bool isDark, {
  double fontSize = 48,
}) {
  final numericValue = int.tryParse(value);

  if (numericValue != null) {
    // Numeric value - animate it
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: numericValue),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return Text(
          localizeNumber(animatedValue, context),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        );
      },
    );
  } else {
    // Time string like "1h 30m" - display as-is
    return Text(
      value,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: isDark ? Colors.white : Colors.black87,
      ),
    );
  }
}

class StatsCardsRow extends StatelessWidget {
  const StatsCardsRow({
    super.key,
    required this.isDark,
    required this.context,
    required this.values,
  });
  final bool isDark;
  final BuildContext context;
  final List<String> values;

  void _showStatDialog(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    String description,
    bool isDark,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        final size = MediaQuery.of(dialogContext).size;
        final isLandscape = size.width > size.height;

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(
            horizontal: isLandscape ? size.width * 0.15 : 40,
            vertical: isLandscape ? size.height * 0.15 : 24,
          ),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: isLandscape ? 520 : 380,
              maxHeight: isLandscape ? size.height * 0.65 : 420,
            ),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: color.withValues(alpha: 0.3),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.2),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: isLandscape
                  ? _buildLandscapeDialogContent(
                      dialogContext,
                      title,
                      value,
                      icon,
                      color,
                      description,
                      isDark,
                    )
                  : _buildPortraitDialogContent(
                      dialogContext,
                      title,
                      value,
                      icon,
                      color,
                      description,
                      isDark,
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLandscapeDialogContent(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    String description,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left side - Icon and Value (centered, prominent)
          Expanded(
            flex: 2,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [color, color.withValues(alpha: 0.7)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.4),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Icon(icon, size: 28, color: Colors.white),
                ),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.grey[600],
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 8),
                _buildAnimatedOrStaticValue(
                  context,
                  value,
                  isDark,
                  fontSize: 36,
                ),
              ],
            ),
          ),
          // Vertical divider
          Container(
            width: 1,
            height: 100,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  color.withValues(alpha: 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Right side - Badge, Description and Button
          Expanded(
            flex: 3,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 12,
                        color: color,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'home_today_progress'.tr(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Description
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white70 : Colors.grey[700],
                    height: 1.4,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 16),
                // Button
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, color.withValues(alpha: 0.8)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        'home_stat_dialog_awesome'.tr(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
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

  Widget _buildPortraitDialogContent(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    String description,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withValues(alpha: 0.7)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 20,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Icon(icon, size: 36, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.grey[600],
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          _buildAnimatedOrStaticValue(context, value, isDark, fontSize: 52),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.calendar_today_rounded, size: 14, color: color),
                const SizedBox(width: 8),
                Text(
                  'home_today_progress'.tr(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.grey[700],
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Close button
          SizedBox(
            width: double.infinity,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.8)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  'home_stat_dialog_awesome'.tr(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: statsCards(isDark, context, values, _showStatDialog),
      ),
    );
  }
}

List<Widget> statsCards(
  bool isDark,
  BuildContext context,
  List<String> values,
  void Function(BuildContext, String, String, IconData, Color, String, bool)
  showDialog,
) => [
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: 'home_stat_ayahs'.tr(),
      value: values[0],
      icon: Icons.auto_stories_rounded,
      color: Colors.amber,
      onTap: () => showDialog(
        context,
        'home_stat_ayahs_title'.tr(),
        values[0],
        Icons.auto_stories_rounded,
        Colors.amber,
        'home_stat_ayahs_desc'.tr(),
        isDark,
      ),
    ),
  ),
  const SizedBox(width: 12),
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: 'home_stat_surahs'.tr(),
      value: values[1],
      icon: Icons.menu_book_rounded,
      color: Colors.blue,
      onTap: () => showDialog(
        context,
        'home_stat_surahs_title'.tr(),
        values[1],
        Icons.menu_book_rounded,
        Colors.blue,
        'home_stat_surahs_desc'.tr(),
        isDark,
      ),
    ),
  ),
  const SizedBox(width: 12),
  Expanded(
    child: StatCard(
      isDark: isDark,
      label: 'home_stat_minutes'.tr(),
      value: values[2],
      icon: Icons.access_time_filled_rounded,
      color: const Color(0xFF10B981),
      onTap: () => showDialog(
        context,
        'home_stat_minutes_title'.tr(),
        values[2],
        Icons.access_time_filled_rounded,
        const Color(0xFF10B981),
        'home_stat_minutes_desc'.tr(),
        isDark,
      ),
    ),
  ),
];
