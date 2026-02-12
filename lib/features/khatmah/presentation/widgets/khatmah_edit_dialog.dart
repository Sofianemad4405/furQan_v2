import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart'; // Added
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/khatmah/data/models/khatmah_plan.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';

/// Dialog for editing the Khatmah plan (change days or pages per day).
class KhatmahEditDialog extends StatefulWidget {
  final KhatmahPlan plan;
  const KhatmahEditDialog({super.key, required this.plan});

  @override
  State<KhatmahEditDialog> createState() => _KhatmahEditDialogState();
}

class _KhatmahEditDialogState extends State<KhatmahEditDialog> {
  bool _editByDays = true;
  late TextEditingController _controller;
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.plan.totalDays.toString());
    if (widget.plan.reminderHour != null &&
        widget.plan.reminderMinute != null) {
      _reminderTime = TimeOfDay(
        hour: widget.plan.reminderHour!,
        minute: widget.plan.reminderMinute!,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle(bool byDays) {
    setState(() {
      _editByDays = byDays;
      _controller.text = byDays
          ? widget.plan.totalDays.toString()
          : widget.plan.pagesPerDay.toString();
    });
  }

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? now,
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: isDark
              ? ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: EmeraldColors.emerald500,
                    onPrimary: Colors.white,
                    surface: Color(0xFF1E293B),
                    onSurface: Colors.white,
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(
                      foregroundColor: EmeraldColors.emerald500,
                    ),
                  ),
                )
              : ThemeData.light().copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: EmeraldColors.emerald600,
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Color(0xFF0F172A),
                  ),
                  textButtonTheme: TextButtonThemeData(
                    style: TextButton.styleFrom(
                      foregroundColor: EmeraldColors.emerald600,
                    ),
                  ),
                ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _reminderTime = picked;
      });
    }
  }

  void _apply() {
    final value = int.tryParse(_controller.text);
    if (value == null || value <= 0) return;

    final cubit = context.read<KhatmahCubit>();
    if (_editByDays) {
      cubit.editDays(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
      );
    } else {
      cubit.editPagesPerDay(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
      );
    }
    Navigator.of(context).pop();
  }

  void _reset() {
    final value = int.tryParse(_controller.text);
    if (value == null || value <= 0) return;

    final cubit = context.read<KhatmahCubit>();
    if (_editByDays) {
      cubit.resetWithDays(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
      );
    } else {
      cubit.resetWithPagesPerDay(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return AlertDialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'khatmah_edit_plan'.tr(),
        textAlign: TextAlign.center,
        style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Toggle
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(3),
              child: Row(
                children: [
                  Expanded(
                    child: _MiniToggle(
                      label: 'khatmah_by_days'.tr(),
                      selected: _editByDays,
                      onTap: () => _toggle(true),
                    ),
                  ),
                  Expanded(
                    child: _MiniToggle(
                      label: 'khatmah_by_pages'.tr(),
                      selected: !_editByDays,
                      onTap: () => _toggle(false),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                hintText: _editByDays
                    ? 'khatmah_enter_days'.tr()
                    : 'khatmah_enter_pages'.tr(),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'khatmah_edit_hint'.tr(),
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[500],
              ),
            ),
            const SizedBox(height: 16),
            // Reminder Time Picker
            GestureDetector(
              onTap: _pickTime,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _reminderTime != null
                        ? EmeraldColors.emerald500
                        : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      FlutterIslamicIcons.solidLantern, // Updated
                      color: EmeraldColors.emerald500,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'khatmah_daily_reminder'.tr(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                    Text(
                      _reminderTime != null
                          ? _reminderTime!.format(context)
                          : 'khatmah_set_reminder'.tr(),
                      style: TextStyle(
                        fontSize: 13,
                        color: _reminderTime != null
                            ? EmeraldColors.emerald600
                            : Colors.grey,
                        fontWeight: _reminderTime != null
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'common_cancel'.tr(),
            style: const TextStyle(color: Colors.grey),
          ),
        ),
        TextButton(
          onPressed: _reset,
          child: Text(
            'khatmah_reset_plan'.tr(),
            style: const TextStyle(
              color: Colors.redAccent,
              fontFamily: "IBM Plex Sans Arabic",
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _apply,
          style: ElevatedButton.styleFrom(
            backgroundColor: EmeraldColors.emerald600,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            elevation: 0,
          ),
          child: Text(
            'common_save'.tr(),
            style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
          ),
        ),
      ],
    );
  }
}

class _MiniToggle extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _MiniToggle({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? EmeraldColors.emerald600 : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }
}
