import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/home/presentation/widgets/stat_card.dart';
import 'package:furqan/core/utils/localization_utils.dart';

/// Helper to get appropriate description based on stat value
String _getStatDescription(String statType, String value) {
  // Try to extract numeric value (handle both numbers and time strings like "1h 30m")
  int numericValue = 0;

  // For time strings, extract total minutes
  if (value.contains('h') ||
      value.contains('m') ||
      value.contains('س') ||
      value.contains('د')) {
    // Parse time format like "1h 30m" or "1س 30د"
    final hourMatch = RegExp(r'(\d+)[hس]').firstMatch(value);
    final minMatch = RegExp(r'(\d+)[mد]').firstMatch(value);
    final hours = hourMatch != null ? int.parse(hourMatch.group(1)!) : 0;
    final mins = minMatch != null ? int.parse(minMatch.group(1)!) : 0;
    numericValue = hours * 60 + mins;
  } else {
    // Regular numeric value
    numericValue = int.tryParse(value) ?? 0;
  }

  // Return appropriate message based on value
  if (numericValue == 0) {
    return 'home_stat_${statType}_zero'.tr();
  } else if (numericValue <= 5 && statType != 'minutes') {
    return 'home_stat_${statType}_low'.tr();
  } else if (numericValue <= 10 && statType == 'minutes') {
    return 'home_stat_${statType}_low'.tr();
  } else {
    return 'home_stat_${statType}_desc'.tr();
  }
}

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
    required this.values,
  });
  final bool isDark;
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
        // final responsive = Responsive(context);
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
              color: isDark ? FurqanColors.nightRaised : Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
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
              borderRadius: BorderRadius.circular(FurqanRadius.xl),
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
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(FurqanSpace.lg),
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
                  const SizedBox(height: FurqanSpace.md),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: FurqanType.label,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : Colors.grey[600],
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.sm),
                  _buildAnimatedOrStaticValue(
                    context,
                    value,
                    isDark,
                    fontSize: 36,
                  ),
                ],
              ),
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
            child: SingleChildScrollView(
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
                            fontSize: FurqanType.minimum,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.md),
                  // Description
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: FurqanType.label,
                      color: isDark ? Colors.white70 : Colors.grey[700],
                      height: 1.4,
                    ),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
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
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(FurqanSpace.xl),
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
                fontSize: FurqanType.body,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.grey[600],
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: FurqanSpace.md),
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
                  const SizedBox(width: FurqanSpace.sm),
                  Text(
                    'home_today_progress'.tr(),
                    style: TextStyle(
                      fontSize: FurqanType.caption,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: FurqanSpace.lg),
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
          ],
        ),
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
      label: (values[0] == '1' ? 'quran_ayah' : 'home_stat_ayahs').tr(),
      value: values[0],
      icon: Icons.auto_stories_outlined,
      color: context.furqan.goldText,
      onTap: () => showDialog(
        context,
        'home_stat_ayahs_title'.tr(),
        values[0],
        Icons.auto_stories_rounded,
        Colors.amber,
        _getStatDescription('ayahs', values[0]),
        isDark,
      ),
    ),
  ),
  const SizedBox(width: FurqanSpace.md),
  Expanded(
    child: StatCard(
      label: (values[1] == '1' ? 'quran_surah' : 'home_stat_surahs').tr(),
      value: values[1],
      icon: Icons.check_circle_outline,
      color: isDark ? Colors.blue.shade300 : Colors.blue.shade800,
      onTap: () => showDialog(
        context,
        'home_stat_surahs_title'.tr(),
        values[1],
        Icons.menu_book_rounded,
        Colors.blue,
        _getStatDescription('surahs', values[1]),
        isDark,
      ),
    ),
  ),
  const SizedBox(width: FurqanSpace.md),
  Expanded(
    child: StatCard(
      label: (values[2] == '1' ? 'common_min' : 'home_stat_minutes').tr(),
      value: values[2],
      icon: Icons.access_time_rounded,
      color: context.furqan.accentText,
      onTap: () => showDialog(
        context,
        'home_stat_minutes_title'.tr(),
        values[2],
        Icons.access_time_filled_rounded,
        FurqanColors.emeraldBright,
        _getStatDescription('minutes', values[2]),
        isDark,
      ),
    ),
  ),
];
