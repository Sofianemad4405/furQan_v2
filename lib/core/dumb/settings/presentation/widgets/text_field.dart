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
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: subTextColor,
                ),
              ),
              if (!enabled)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.lock_outline,
                    size: 14,
                    color: subTextColor.withOpacity(0.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: TextEditingController(text: initialValue),
            maxLines: maxLines,
            onChanged: enabled ? onChanged : null,
            enabled: enabled,
            readOnly: !enabled,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              filled: true,
              fillColor: enabled ? cardColor : cardColor.withOpacity(0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: borderColor.withOpacity(0.5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF10B981),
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
