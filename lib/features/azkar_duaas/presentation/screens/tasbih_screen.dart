import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/features/azkar_duaas/domain/entities/zikr_item_entity.dart';
import 'package:furqan/features/azkar_duaas/domain/tasbih_presets.dart';
import 'package:furqan/features/azkar_duaas/domain/zikr_progress.dart';
import 'package:furqan/features/azkar_duaas/presentation/widgets/azkar_theme.dart';

/// Dedicated Tasbih corner reusing [ZikrProgress] as the single dhikr counter.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> {
  final ZikrProgress _progress = ZikrProgress();
  late List<ZikrItemEntity> _items;
  int _selectedIndex = 0;
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _items = List<ZikrItemEntity>.from(TasbihPresets.defaults);
    _restore();
  }

  Future<void> _restore() async {
    final saved = await TasbihStorage.restoreInto(_progress, _items);
    final idx = _items.indexWhere((e) => e.id == saved.selectedId);
    if (mounted) {
      setState(() {
        _totalCount = saved.total;
        if (idx >= 0) _selectedIndex = idx;
      });
    }
  }

  ZikrItemEntity get _activeItem => _items[_selectedIndex];

  Future<void> _persist() async {
    await TasbihStorage.save(
      progress: _progress,
      items: _items,
      total: _totalCount,
      selectedId: _activeItem.id,
    );
  }

  void _onTapCounter() {
    final completed = _progress.increment(_activeItem);
    if (completed) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
    setState(() {
      _totalCount += 1;
    });
    _persist();
  }

  void _resetActive() {
    HapticFeedback.mediumImpact();
    setState(() {
      _progress.reset(_activeItem);
    });
    _persist();
  }

  void _setTarget(int target) {
    setState(() {
      _items[_selectedIndex] = TasbihPresets.withTarget(_activeItem, target);
    });
    _persist();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final item = _activeItem;
    final count = _progress.countOf(item);
    final target = _progress.targetOf(item);
    final ratio = (count / target).clamp(0.0, 1.0);
    final isDone = _progress.isCompleted(item);

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1220) : const Color(0xFFF8FAFC),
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
                          isArabic ? 'ركن التسبيح' : 'Tasbih Corner',
                          style: AzkarTheme.mainFont.copyWith(
                            fontSize: FurqanType.stat,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : FurqanColors.night,
                          ),
                        ),
                        Text(
                          isArabic
                              ? 'الإجمالي: $_totalCount تسبيحة'
                              : 'Total: $_totalCount',
                          style: TextStyle(
                            fontSize: FurqanType.caption,
                            color: isDark ? Colors.white60 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isArabic ? 'تصفير العداد' : 'Reset counter',
                    onPressed: count > 0 ? _resetActive : null,
                    icon: Icon(
                      Icons.refresh_rounded,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

            // Preset selector
            SizedBox(
              height: 46,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _items.length,
                separatorBuilder: (_, __) => const SizedBox(width: FurqanSpace.sm),
                itemBuilder: (context, index) {
                  final preset = _items[index];
                  final selected = index == _selectedIndex;
                  return ChoiceChip(
                    label: Text(
                      isArabic
                          ? preset.arabicText
                          : preset.languageArabicTranslatedText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    selected: selected,
                    selectedColor: AzkarTheme.emerald,
                    labelStyle: TextStyle(
                      fontSize: FurqanType.label,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected
                          ? Colors.white
                          : (isDark ? Colors.white70 : const Color(0xFF334155)),
                    ),
                    onSelected: (_) {
                      setState(() => _selectedIndex = index);
                      _persist();
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: FurqanSpace.lg),

            // Target selector chips
            Wrap(
              spacing: 8,
              children: [33, 99, 100, 1000].map((t) {
                final selected = target == t;
                return ChoiceChip(
                  label: Text('$t'),
                  selected: selected,
                  selectedColor: AzkarTheme.emerald.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    fontSize: FurqanType.caption,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? AzkarTheme.emerald
                        : (isDark ? Colors.white60 : Colors.black54),
                  ),
                  onSelected: (_) => _setTarget(t),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Active dhikr text card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDone
                        ? AzkarTheme.emerald
                        : (isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.black.withValues(alpha: 0.06)),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      item.arabicText,
                      textAlign: TextAlign.center,
                      style: AzkarTheme.arabicFont.copyWith(
                        fontSize: 28,
                        height: 1.6,
                        color: isDark ? Colors.white : FurqanColors.night,
                      ),
                    ),
                    if (!isArabic && item.translatedText.isNotEmpty) ...[
                      const SizedBox(height: FurqanSpace.sm),
                      Text(
                        item.translatedText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white60 : Colors.black54,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const Spacer(),

            // Main circular tap counter
            GestureDetector(
              onTap: _onTapCounter,
              child: SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 10,
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.black.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isDone ? const Color(0xFFF59E0B) : AzkarTheme.emerald,
                        ),
                      ),
                    ),
                    Container(
                      width: 186,
                      height: 186,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: isDone
                              ? [const Color(0xFFD97706), const Color(0xFFF59E0B)]
                              : [FurqanColors.emeraldInk, AzkarTheme.emerald],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AzkarTheme.emerald.withValues(alpha: 0.3),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$count',
                            style: const TextStyle(
                              fontSize: 52,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '/ $target',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: FurqanSpace.lg),
            Text(
              isDone
                  ? (isArabic ? 'أتممت الهدف! بارك الله فيك' : 'Target completed!')
                  : (isArabic ? 'اضغط للتسبيح' : 'Tap to count'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDone
                    ? const Color(0xFFF59E0B)
                    : (isDark ? Colors.white60 : Colors.black54),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
