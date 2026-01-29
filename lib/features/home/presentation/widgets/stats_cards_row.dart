import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/features/home/presentation/widgets/stat_card.dart';
import 'package:furqan/core/utils/localization_utils.dart';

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
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(isLandscape ? 16 : 24),
          ),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: isLandscape ? 500 : 350,
              maxHeight: isLandscape ? 200 : 400,
            ),
            padding: EdgeInsets.all(isLandscape ? 16 : 24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(isLandscape ? 16 : 24),
              border: Border.all(
                color: isDark
                    ? color.withValues(alpha: 0.3)
                    : color.withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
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
    return Row(
      children: [
        // Left side - Icon and Value
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.7)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 24, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white70 : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: int.tryParse(value) ?? 0),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, child) {
                  return Text(
                    localizeNumber(animatedValue, context),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Right side - Description and Button
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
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
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : Colors.grey[600],
                    height: 1.3,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withValues(alpha: 0.8)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'home_stat_dialog_awesome'.tr(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, color.withValues(alpha: 0.7)],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(icon, size: 32, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.grey[600],
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: int.tryParse(value) ?? 0),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, child) {
              return Text(
                localizeNumber(animatedValue, context),
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                  shadows: [
                    Shadow(color: color.withValues(alpha: 0.3), blurRadius: 10),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.2)),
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
          const SizedBox(height: 12),
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? Colors.white60 : Colors.grey[600],
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.8)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                'home_stat_dialog_awesome'.tr(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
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
