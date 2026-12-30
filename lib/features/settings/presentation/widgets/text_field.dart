import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class FTextField extends StatelessWidget {
  const FTextField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.isDark,
    required this.borderColor,
    required this.textColor,
    required this.subTextColor,
    required this.cardColor,
    this.maxLines = 1,
    this.onChanged,
    this.enabled = true,
  });

  final String label;
  final String initialValue;
  final bool isDark;
  final Color borderColor;
  final Color textColor;
  final Color subTextColor;
  final Color cardColor;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: FurqanType.caption,
                  fontWeight: FontWeight.bold,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                  color: subTextColor,
                ),
              ),
              if (!enabled)
                Padding(
                  padding: isArabic
                      ? const EdgeInsets.only(right: 8)
                      : const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.lock_outline,
                    size: 14,
                    color: subTextColor.withValues(alpha: 0.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: FurqanSpace.sm),
          TextField(
            controller: TextEditingController(text: initialValue),
            maxLines: maxLines,
            onChanged: enabled ? onChanged : null,
            enabled: enabled,
            readOnly: !enabled,
            style: TextStyle(
              color: textColor,
              fontFamily: isArabic ? FurqanType.arabicFamily : null,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: enabled ? cardColor : cardColor.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(FurqanRadius.md),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(FurqanRadius.md),
                borderSide: BorderSide(color: borderColor),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(FurqanRadius.md),
                borderSide: BorderSide(
                  color: borderColor.withValues(alpha: 0.5),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(FurqanRadius.md),
                borderSide: const BorderSide(
                  color: FurqanColors.emeraldBright,
                  width: 2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
