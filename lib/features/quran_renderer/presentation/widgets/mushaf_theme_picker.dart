import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../rendering/mushaf_page_themes.dart';

/// Bottom sheet that lets the reader choose a page theme. Each choice is a
/// small page sample in its own colours, so the reader sees the result
/// before picking it.
Future<void> showMushafThemePicker(
  BuildContext context, {
  required int current,
  required ValueChanged<int> onSelected,
}) {
  final theme = MushafPageTheme.of(current);
  final isArabic = context.locale.languageCode == 'ar';
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: theme.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isArabic ? 'لون الصفحة' : 'Page theme',
              style: TextStyle(
                color: theme.ink,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: FurqanType.arabicFamily,
              ),
            ),
            const SizedBox(height: FurqanSpace.lg),
            Row(
              children: [
                for (final t in MushafPageTheme.all)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: _Swatch(
                        theme: t,
                        label: isArabic ? t.nameAr : t.nameEn,
                        selected: t.index == theme.index,
                        labelColor: theme.muted,
                        onTap: () {
                          onSelected(t.index);
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _Swatch extends StatelessWidget {
  final MushafPageTheme theme;
  final String label;
  final bool selected;
  final Color labelColor;
  final VoidCallback onTap;

  const _Swatch({
    required this.theme,
    required this.label,
    required this.selected,
    required this.labelColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(FurqanRadius.sm),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 0.72,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.background,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: selected ? labelColor : theme.rule,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    'بسم',
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      color: theme.ink,
                      fontSize: 18,
                      fontFamily: FurqanType.arabicFamily,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: FurqanSpace.sm),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: labelColor,
                fontSize: FurqanType.caption,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                fontFamily: FurqanType.arabicFamily,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
