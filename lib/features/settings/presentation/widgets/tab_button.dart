import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class TabButton extends StatelessWidget {
  const TabButton({
    super.key,
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
    this.isCompact = false,
  });

  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final verticalPadding = isCompact ? 6.0 : 10.0;
    final fontSize = isCompact ? 11.0 : 14.0;
    final borderRadius = isCompact ? 8.0 : 12.0;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          decoration: BoxDecoration(
            color: isActive
                ? (isDark ? const Color(0xFF10B981) : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 4,
                    ),
                  ]
                : [],
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
              color: isActive
                  ? (isDark ? Colors.white : const Color(0xFF10B981))
                  : (isDark ? Colors.blueGrey[400] : Colors.blueGrey[600]),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}
