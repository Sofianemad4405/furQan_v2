import 'package:flutter/material.dart';
import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/core/utils/localization_utils.dart';

/// Compact stat tile on the home dashboard (ayahs, surahs, minutes).
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.furqan;
    final displayValue = value.localizedDigits(context);

    // Children are excluded so the tile reads as one sentence; the tap action
    // is re-exposed here because excluding the subtree also drops InkWell's.
    return Semantics(
      button: onTap != null,
      label: '$label: $displayValue',
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: FurqanRadius.card,
          child: Ink(
            decoration: palette.card(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 88),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: FurqanSpace.sm,
                  vertical: FurqanSpace.md,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 18, color: color),
                    const SizedBox(height: FurqanSpace.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        displayValue,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: FurqanType.stat,
                          height: 1.2,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: FurqanSpace.xxs),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: FurqanType.caption,
                        fontWeight: FontWeight.w500,
                        color: palette.textMuted,
                      ),

                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
