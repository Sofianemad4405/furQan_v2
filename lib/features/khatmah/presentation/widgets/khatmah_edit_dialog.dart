import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/khatmah/domain/khatmah_plan.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';

/// Dialog for editing the Khatmah plan (change days, pages per day, or by Juz).
class KhatmahEditDialog extends StatefulWidget {
  final KhatmahPlan plan;
  const KhatmahEditDialog({super.key, required this.plan});

  @override
  State<KhatmahEditDialog> createState() => _KhatmahEditDialogState();
}

class _KhatmahEditDialogState extends State<KhatmahEditDialog> {
  int _mode = 0; // 0: Days, 1: Pages, 2: Juz
  late TextEditingController _controller;
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    // Default to Days mode, user can switch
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

  void _setMode(int mode) {
    setState(() {
      _mode = mode;
      if (mode == 0) {
        _controller.text = widget.plan.totalDays.toString();
      } else if (mode == 1) {
        _controller.text = widget.plan.pagesPerDay.toString();
      } else {
        // Estimate Juz (1 Juz = 20 pages)
        int estimatedJuz = (widget.plan.pagesPerDay / 20).round();
        if (estimatedJuz < 1) estimatedJuz = 1;
        if (estimatedJuz > 30) estimatedJuz = 30;
        _controller.text = estimatedJuz.toString();
      }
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
                    surface: FurqanColors.nightRaised,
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
                    onSurface: FurqanColors.night,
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
    if (_mode == 0) {
      cubit.editDays(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: true,
      );
    } else if (_mode == 1) {
      cubit.editPagesPerDay(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: false,
      );
    } else {
      // By Juz
      int juzCount = value;
      if (juzCount > 30) juzCount = 30;
      cubit.editPagesPerDay(
        juzCount * 20,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: true,
      );
    }
    Navigator.of(context).pop();
  }

  void _reset() {
    final value = int.tryParse(_controller.text);
    if (value == null || value <= 0) return;

    final cubit = context.read<KhatmahCubit>();
    if (_mode == 0) {
      cubit.resetWithDays(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: true,
      );
    } else if (_mode == 1) {
      cubit.resetWithPagesPerDay(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: false,
      );
    } else {
      // By Juz
      int juzCount = value;
      if (juzCount > 30) juzCount = 30;
      cubit.resetWithPagesPerDay(
        juzCount * 20,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: true,
      );
    }
    Navigator.of(context).pop();
  }

  void _onTextChanged(String text) {
    if (_mode == 2) {
      final value = int.tryParse(text);
      if (value != null && value > 30) {
        _controller.text = '30';
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : FurqanColors.night;
    final isArabic = context.locale.languageCode == 'ar';

    return AlertDialog(
      backgroundColor: isDark ? FurqanColors.nightRaised : Colors.white,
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
                    ? FurqanColors.night
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(FurqanRadius.md),
              ),
              padding: const EdgeInsets.all(3),
              child: Row(
                children: [
                  Expanded(
                    child: _MiniToggle(
                      label: 'khatmah_by_days'.tr(),
                      selected: _mode == 0,
                      onTap: () => _setMode(0),
                    ),
                  ),
                  Expanded(
                    child: _MiniToggle(
                      label: 'khatmah_by_pages'.tr(),
                      selected: _mode == 1,
                      onTap: () => _setMode(1),
                    ),
                  ),
                  Expanded(
                    child: _MiniToggle(
                      label: isArabic ? 'بالأجزاء' : 'By Juz',
                      selected: _mode == 2,
                      onTap: () => _setMode(2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: FurqanSpace.lg),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: _onTextChanged,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: isDark
                    ? FurqanColors.night
                    : const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                  borderSide: BorderSide.none,
                ),
                hintText: _mode == 0
                    ? 'khatmah_enter_days'.tr()
                    : _mode == 1
                    ? 'khatmah_enter_pages'.tr()
                    : '1',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
            const SizedBox(height: FurqanSpace.sm),
            Text(
              'khatmah_edit_hint'.tr(),
              style: TextStyle(
                fontSize: FurqanType.caption,
                color: isDark ? Colors.blueGrey[400] : Colors.blueGrey[500],
              ),
            ),
            const SizedBox(height: FurqanSpace.lg),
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
                      ? FurqanColors.night
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(FurqanRadius.md),
                  border: Border.all(
                    color: _reminderTime != null
                        ? EmeraldColors.emerald500
                        : Colors.transparent,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      FlutterIslamicIcons.lantern,
                      color: EmeraldColors.emerald500,
                      size: 18,
                    ),
                    const SizedBox(width: FurqanSpace.sm),
                    Expanded(
                      child: Text(
                        'khatmah_daily_reminder'.tr(),
                        style: TextStyle(
                          fontSize: FurqanType.label,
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
                        fontSize: FurqanType.label,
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
              fontFamily: FurqanType.arabicFamily,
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
            style: const TextStyle(fontFamily: FurqanType.arabicFamily),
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
            fontSize: FurqanType.caption,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }
}
