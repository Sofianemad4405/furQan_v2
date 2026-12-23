import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
    required this.isDark,
    this.icon,
    this.iconColor,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final Function(bool) onChanged;
  final bool isDark;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    const activeColor = FurqanColors.emeraldBright;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: icon != null
            ? Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: (iconColor ?? activeColor).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor ?? activeColor, size: 20),
              )
            : null,
        title: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: FurqanType.body,
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
            color: isDark ? Colors.blueGrey[100] : Colors.blueGrey[800],
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle!,
                style: TextStyle(
                  fontSize: FurqanType.caption,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[500],
                ),
              )
            : null,
        trailing: Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeThumbColor: activeColor,
        ),
      ),
    );
  }
}
