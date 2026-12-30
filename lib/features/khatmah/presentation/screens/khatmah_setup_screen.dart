import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';
import 'package:furqan/features/khatmah/presentation/screens/khatmah_landing_screen.dart';

/// Setup screen where the user creates a new Khatmah plan.
/// Shown when no plan exists yet.
class KhatmahSetupScreen extends StatefulWidget {
  const KhatmahSetupScreen({super.key});

  @override
  State<KhatmahSetupScreen> createState() => _KhatmahSetupScreenState();
}

class _KhatmahSetupScreenState extends State<KhatmahSetupScreen> {
  int _mode = 0; // 0: Days, 1: Pages, 2: Juz
  final _controller = TextEditingController();
  int _previewDays = 30;
  int _previewPagesPerDay = 20;
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    _controller.text = '30';
    _recalculate();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _recalculate() {
    final value = int.tryParse(_controller.text);
    if (value == null || value <= 0) return;
    setState(() {
      if (_mode == 0) {
        // By Days
        _previewDays = value;
        _previewPagesPerDay = (604 / value).ceil();
      } else if (_mode == 1) {
        // By Pages
        _previewPagesPerDay = value;
        _previewDays = (604 / value).ceil();
      } else {
        // By Juz
        int juzCount = value;
        if (juzCount > 30) {
          juzCount = 30;
          _controller.text = '30';
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        }
        _previewPagesPerDay = juzCount * 20;
        _previewDays = (30 / juzCount).ceil();
      }
    });
  }

  void _setMode(int mode) {
    setState(() {
      _mode = mode;
      if (mode == 0) {
        _controller.text = '30';
      } else if (mode == 1) {
        _controller.text = '20'; // 1 juz = 20 pages
      } else {
        _controller.text = '1'; // 1 juz per day
      }
      _recalculate();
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

  void _createPlan() {
    final value = int.tryParse(_controller.text);
    if (value == null || value <= 0) return;

    final cubit = context.read<KhatmahCubit>();
    if (_mode == 0) {
      cubit.createPlanFromDays(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: true,
      );
    } else if (_mode == 1) {
      cubit.createPlanFromPagesPerDay(
        value,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: false,
      );
    } else {
      // By Juz → convert to pages per day (1 Juz = 20 pages)
      int juzCount = value;
      if (juzCount > 30) juzCount = 30;
      cubit.createPlanFromPagesPerDay(
        juzCount * 20,
        reminderHour: _reminderTime?.hour,
        reminderMinute: _reminderTime?.minute,
        isJuzBased: true,
        juzPerDay: juzCount,
      );
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const KhatmahLandingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark
        ? FurqanColors.nightRaised
        : const Color(0xFFF8FAFC);
    final textColor = isDark ? Colors.white : FurqanColors.night;
    final subColor = isDark ? Colors.blueGrey[300]! : Colors.blueGrey[600]!;
    final isArabic = context.locale.languageCode == 'ar';

    return Stack(
      children: [
        const AnimatedBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: textColor),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'khatmah_setup_title'.tr(),
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header icon
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            EmeraldColors.emerald500,
                            EmeraldColors.emerald700,
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: EmeraldColors.emerald500.withValues(
                              alpha: 0.3,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        FlutterIslamicIcons.quran2,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.lg),

                  // Title
                  Text(
                    'khatmah_setup_heading'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      fontFamily: isArabic ? FurqanType.arabicFamily : null,
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.sm),
                  Text(
                    'khatmah_setup_subtitle'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: subColor),
                  ),
                  const SizedBox(height: FurqanSpace.xxl),

                  // Toggle: By Days / By Pages / By Juz
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(FurqanRadius.lg),
                    ),
                    padding: const EdgeInsets.all(FurqanSpace.xs),
                    child: Row(
                      children: [
                        Expanded(
                          child: _ToggleChip(
                            label: 'khatmah_by_days'.tr(),
                            selected: _mode == 0,
                            onTap: () => _setMode(0),
                          ),
                        ),
                        Expanded(
                          child: _ToggleChip(
                            label: 'khatmah_by_pages'.tr(),
                            selected: _mode == 1,
                            onTap: () => _setMode(1),
                          ),
                        ),
                        Expanded(
                          child: _ToggleChip(
                            label: isArabic ? 'بالأجزاء' : 'By Juz',
                            selected: _mode == 2,
                            onTap: () => _setMode(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.xl),

                  // Input field
                  // Input field
                  Text(
                    _mode == 0
                        ? 'khatmah_enter_days'.tr()
                        : _mode == 1
                        ? 'khatmah_enter_pages'.tr()
                        : isArabic
                        ? 'أدخل عدد الأجزاء اليومية'
                        : 'Enter Juz per day',
                    style: TextStyle(
                      fontSize: FurqanType.body,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.sm),
                  TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => _recalculate(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: cardColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(FurqanRadius.lg),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(FurqanRadius.lg),
                        borderSide: const BorderSide(
                          color: EmeraldColors.emerald500,
                          width: 2,
                        ),
                      ),
                      hintText: _mode == 0
                          ? '30'
                          : _mode == 1
                          ? '20'
                          : '1',
                      hintStyle: TextStyle(
                        color: subColor.withValues(alpha: 0.5),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.xl),

                  // Preview card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [const Color(0xFF1E3A5F), FurqanColors.night]
                            : [EmeraldColors.emerald50, Colors.white],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: EmeraldColors.emerald500.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'khatmah_plan_preview'.tr(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: EmeraldColors.emerald600,
                          ),
                        ),
                        const SizedBox(height: FurqanSpace.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _PreviewStat(
                              label: 'khatmah_total_days'.tr(),
                              value: localizeNumber(_previewDays, context),
                              icon: FlutterIslamicIcons.calendar,
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: subColor.withValues(alpha: 0.2),
                            ),
                            _PreviewStat(
                              label: 'khatmah_pages_per_day'.tr(),
                              value: localizeNumber(
                                _previewPagesPerDay,
                                context,
                              ),
                              icon: FlutterIslamicIcons.quran2,
                            ),
                            Container(
                              width: 1,
                              height: 40,
                              color: subColor.withValues(alpha: 0.2),
                            ),
                            _PreviewStat(
                              label: 'khatmah_total_pages'.tr(),
                              value: localizeNumber(604, context),
                              icon: FlutterIslamicIcons.quran,
                            ),
                          ],
                        ),
                        const SizedBox(height: FurqanSpace.lg),
                        Divider(color: subColor.withValues(alpha: 0.1)),
                        const SizedBox(height: FurqanSpace.sm),
                        // Estimated Completion
                        Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            Icon(
                              Icons.flag_rounded,
                              size: 16,
                              color: isDark
                                  ? Colors.blueGrey[400]
                                  : Colors.blueGrey[600],
                            ),
                            Text(
                              '${'khatmah_estimated_completion'.tr()}: ',
                              style: TextStyle(
                                fontSize: FurqanType.label,
                                color: isDark
                                    ? Colors.blueGrey[400]
                                    : Colors.blueGrey[600],
                              ),
                            ),
                            Text(
                              DateFormat.yMMMd(
                                context.locale.toString(),
                              ).format(
                                DateTime.now().add(
                                  Duration(days: _previewDays),
                                ),
                              ),
                              style: TextStyle(
                                fontSize: FurqanType.label,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.xl),

                  // Reminder Time Picker
                  GestureDetector(
                    onTap: _pickTime,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(FurqanRadius.lg),
                        border: Border.all(
                          color: _reminderTime != null
                              ? EmeraldColors.emerald500
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(FurqanSpace.sm),
                            decoration: BoxDecoration(
                              color: EmeraldColors.emerald100.withValues(
                                alpha: 0.1,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              FlutterIslamicIcons.lantern,
                              color: EmeraldColors.emerald500,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: FurqanSpace.md),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'khatmah_daily_reminder'.tr(),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: textColor,
                                ),
                              ),
                              Text(
                                _reminderTime != null
                                    ? _reminderTime!.format(context)
                                    : 'khatmah_set_reminder'.tr(),
                                style: TextStyle(
                                  fontSize: FurqanType.caption,
                                  color: _reminderTime != null
                                      ? EmeraldColors.emerald600
                                      : subColor,
                                  fontWeight: _reminderTime != null
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: subColor.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.xl),

                  // Start button
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _createPlan,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: EmeraldColors.emerald600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(FurqanRadius.lg),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'khatmah_start_journey'.tr(),
                        style: const TextStyle(
                          fontFamily: FurqanType.arabicFamily,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleChip({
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
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? EmeraldColors.emerald600 : Colors.transparent,
          borderRadius: BorderRadius.circular(FurqanRadius.md),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }
}

class _PreviewStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _PreviewStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : FurqanColors.night;

    return Column(
      children: [
        Icon(icon, size: 20, color: EmeraldColors.emerald500),
        const SizedBox(height: FurqanSpace.xs),
        Text(
          value,
          style: TextStyle(
            fontSize: FurqanType.stat,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: FurqanType.minimum,
            color: isDark ? Colors.blueGrey[300] : Colors.blueGrey[600],
          ),
        ),
      ],
    );
  }
}
