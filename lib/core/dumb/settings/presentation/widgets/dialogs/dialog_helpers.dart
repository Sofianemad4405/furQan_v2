import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

Widget buildBottomSheetContainer(
  BuildContext context,
  bool isDark,
  String title,
  Widget content,
) {
  return SingleChildScrollView(
    child: Container(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom +
            100, // Extra padding for nav bar
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: context.locale.languageCode == 'ar'
                        ? 'IBM Plex Sans Arabic'
                        : null,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          content,
        ],
      ),
    ),
  );
}

Widget buildChip(
  String label,
  IconData icon,
  bool isActive,
  bool isDark,
  BuildContext context,
) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
    decoration: BoxDecoration(
      color: isActive
          ? const Color(0xFF10B981)
          : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100]),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: isActive
              ? Colors.white
              : (isDark ? Colors.white70 : Colors.black54),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            fontFamily: context.locale.languageCode == 'ar'
                ? 'IBM Plex Sans Arabic'
                : null,
            color: isActive
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black54),
          ),
        ),
      ],
    ),
  );
}

Widget buildSocialIcon(IconData icon, bool isDark) {
  return Icon(
    icon,
    color: isDark ? Colors.blueGrey[200] : Colors.blueGrey[600],
    size: 24,
  );
}

ButtonStyle getButtonStyle() {
  return ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF10B981),
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(vertical: 16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  );
}
