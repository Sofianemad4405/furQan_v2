import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';

class CompletionItem extends StatelessWidget {
  final String label;
  final String value;
  final double percent;
  final MaterialColor color;
  final String displayValue;
  final bool isDark;
  final VoidCallback? onTap;

  const CompletionItem({
    super.key,
    required this.label,
    required this.value,
    required this.percent,
    required this.color,
    required this.displayValue,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(FurqanSpace.lg),
        decoration: BoxDecoration(
          gradient: isDark
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    FurqanColors.nightRaised.withValues(alpha: 0.6),
                    FurqanColors.night.withValues(alpha: 0.5),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.9),
                    color.shade50.withValues(alpha: 0.5),
                  ],
                ),
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : color.shade200,
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: FurqanType.label,
                  ),
                ),
                Text(
                  displayValue,
                  style: TextStyle(
                    color: color[300],
                    fontWeight: FontWeight.bold,
                    fontSize: FurqanType.label,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: isDark
                    ? FurqanColors.night
                    : color.shade100,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isDark ? color[500]! : color[700]!,
                ),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
