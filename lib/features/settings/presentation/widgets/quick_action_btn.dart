import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class QuickActionBtn extends StatelessWidget {
  const QuickActionBtn({
    super.key,
    required this.label,
    required this.icon,
    required this.gradient,
    required this.onTap,
    this.isDestructive = false,
  });

  final String label;
  final IconData icon;
  final List<Color> gradient;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isDestructive
              ? null
              : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white),
          gradient: isDestructive
              ? const LinearGradient(colors: [Colors.black54, Colors.black87])
              : null,
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
            ),
          ],
        ),
        child: Row(
          children: [
            // Fixed-width icon container for consistent alignment
            SizedBox(
              width: 36,
              height: 36,
              child: isDestructive
                  ? Center(child: Icon(icon, size: 20, color: Colors.redAccent))
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: gradient),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Icon(icon, size: 16, color: Colors.white),
                      ),
                    ),
            ),
            const SizedBox(width: FurqanSpace.md),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: FurqanType.minimum,
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  color: isDestructive
                      ? Colors.redAccent
                      : (isDark ? Colors.white : Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
