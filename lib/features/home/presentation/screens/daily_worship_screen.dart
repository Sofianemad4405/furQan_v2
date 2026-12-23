import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/home/domain/daily_worship.dart';

class DailyWorshipScreen extends StatefulWidget {
  const DailyWorshipScreen({super.key});

  @override
  State<DailyWorshipScreen> createState() => _DailyWorshipScreenState();
}

class _DailyWorshipScreenState extends State<DailyWorshipScreen> {
  late final store = context.read<WorshipTasks>();
  List<DailyWorshipTask> _tasks = [];
  bool _loading = true;
  String _filter = 'pinned'; // 'pinned', 'all', or WorshipSlot.name

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final loaded = await store.load();
    if (mounted) {
      setState(() {
        _tasks = loaded;
        _loading = false;
      });
    }
  }

  Future<void> _commit(List<DailyWorshipTask> updated) async {
    setState(() => _tasks = updated);
    await store.save(updated);
  }

  List<DailyWorshipTask> get _filteredTasks {
    if (_filter == 'pinned') {
      return _tasks.where((t) => t.pinned).toList();
    }
    if (_filter == 'all') {
      return _tasks;
    }
    return _tasks.where((t) => t.slot.name == _filter).toList();
  }

  void _showAddTaskDialog(bool isDark, bool isArabic) {
    final controller = TextEditingController();
    WorshipSlot selectedSlot = WorshipSlot.values.firstWhere(
      (s) => s.name == _filter,
      orElse: () => WorshipSlot.general,
    );
    bool pinned = _filter == 'pinned';

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark ? FurqanColors.night : Colors.white,
              title: Text(
                isArabic ? 'إضافة عبادة أو مهمة' : 'Add Worship Task',
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: InputDecoration(
                      hintText: isArabic
                          ? 'مثال: صلاة الضحى أو سورة الملك'
                          : 'e.g. Duha prayer or Surah Al-Mulk',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: FurqanSpace.md),
                  DropdownButtonFormField<WorshipSlot>(
                    initialValue: selectedSlot,
                    decoration: InputDecoration(
                      labelText: isArabic ? 'الوقت / الصلاة' : 'Prayer / Slot',
                      border: const OutlineInputBorder(),
                    ),
                    items: WorshipSlot.values
                        .map(
                          (slot) => DropdownMenuItem(
                            value: slot,
                            child: Text(slot.label(isArabic)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setDialogState(() => selectedSlot = v);
                    },
                  ),
                  const SizedBox(height: FurqanSpace.sm),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: pinned,
                    onChanged: (v) => setDialogState(() => pinned = v ?? false),
                    title: Text(
                      isArabic
                          ? 'تثبيت في العبادات اليومية'
                          : 'Pin to Daily Worship',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(isArabic ? 'إلغاء' : 'Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final text = controller.text.trim();
                    if (text.isNotEmpty) {
                      _commit(
                        DailyWorship.addCustom(
                          _tasks,
                          title: text,
                          slot: selectedSlot,
                          pinned: pinned,
                        ),
                      );
                    }
                    Navigator.pop(dialogContext);
                  },
                  child: Text(isArabic ? 'إضافة' : 'Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final now = DateTime.now();
    final completedToday = _tasks.where((t) => t.isCompletedOn(now)).length;
    final total = _tasks.length;
    final ratio = total == 0 ? 0.0 : completedToday / total;
    final visible = _filteredTasks;

    final filters = <(String key, String label)>[
      ('pinned', isArabic ? 'المثبّتة' : 'Pinned'),
      ('all', isArabic ? 'الكل' : 'All'),
      for (final slot in WorshipSlot.values) (slot.name, slot.label(isArabic)),
    ];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1220) : const Color(0xFFF8FAFC),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: FurqanColors.emerald,
        foregroundColor: Colors.white,
        onPressed: () => _showAddTaskDialog(isDark, isArabic),
        icon: const Icon(Icons.add_rounded),
        label: Text(isArabic ? 'إضافة مهمة' : 'Add Task'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  AppBackButton(
                    contained: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: FurqanSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'عباداتي اليومية' : 'Daily Worship',
                          style: TextStyle(
                            fontSize: FurqanType.stat,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : FurqanColors.night,
                          ),
                        ),
                        Text(
                          isArabic
                              ? 'مهام لكل صلاة وعبادات يومية مثبّتة ($completedToday/$total)'
                              : 'Per-prayer & pinned daily tasks ($completedToday/$total)',
                          style: TextStyle(
                            fontSize: FurqanType.caption,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(FurqanRadius.sm),
                child: LinearProgressIndicator(
                  value: ratio,
                  minHeight: 8,
                  backgroundColor: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.08),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    FurqanColors.emeraldBright,
                  ),
                ),
              ),
            ),

            SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: FurqanSpace.sm),
                itemBuilder: (context, index) {
                  final (key, label) = filters[index];
                  final selected = _filter == key;
                  return ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    selectedColor: FurqanColors.emerald,
                    labelStyle: TextStyle(
                      fontSize: FurqanType.caption,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? Colors.white
                          : (isDark ? Colors.white70 : const Color(0xFF334155)),
                    ),
                    onSelected: (_) => setState(() => _filter = key),
                  );
                },
              ),
            ),

            const SizedBox(height: FurqanSpace.sm),

            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : visible.isEmpty
                  ? Center(
                      child: Text(
                        isArabic
                            ? 'لا توجد مهام في هذا القسم بعد'
                            : 'No tasks in this section yet',
                        style: TextStyle(
                          color: isDark ? Colors.white54 : Colors.black45,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: visible.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final task = visible[index];
                        final done = task.isCompletedOn(now);
                        return Container(
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: done
                                  ? FurqanColors.emeraldBright.withValues(alpha: 0.5)
                                  : (isDark
                                        ? Colors.white.withValues(alpha: 0.06)
                                        : Colors.black.withValues(alpha: 0.06)),
                            ),
                          ),
                          child: ListTile(
                            onTap: () => _commit(
                              DailyWorship.toggleCompletion(
                                _tasks,
                                task.id,
                                now,
                              ),
                            ),
                            leading: Icon(
                              done
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: done
                                  ? FurqanColors.emeraldBright
                                  : (isDark ? Colors.white54 : Colors.black38),
                            ),
                            title: Text(
                              task.title(isArabic),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: done
                                    ? (isDark ? Colors.white54 : Colors.black45)
                                    : (isDark
                                          ? Colors.white
                                          : FurqanColors.night),
                              ),
                            ),
                            subtitle: Text(
                              task.slot.label(isArabic),
                              style: TextStyle(
                                fontSize: FurqanType.caption,
                                color: isDark ? Colors.white54 : Colors.black54,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: isArabic ? 'تثبيت' : 'Pin',
                                  icon: Icon(
                                    task.pinned
                                        ? Icons.push_pin_rounded
                                        : Icons.push_pin_outlined,
                                    size: 18,
                                    color: task.pinned
                                        ? const Color(0xFFF59E0B)
                                        : (isDark
                                              ? Colors.white54
                                              : Colors.black45),
                                  ),
                                  onPressed: () => _commit(
                                    DailyWorship.togglePin(
                                      _tasks,
                                      task.id,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: isArabic ? 'حذف' : 'Delete',
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: isDark
                                        ? Colors.white38
                                        : Colors.black38,
                                  ),
                                  onPressed: () => _commit(
                                    DailyWorship.remove(_tasks, task.id),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
