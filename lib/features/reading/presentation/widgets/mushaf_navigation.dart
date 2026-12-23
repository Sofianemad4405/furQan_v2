import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/utils/localization_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/core/quran/surah_catalog.dart' as local_quran;
import 'package:furqan/features/quran_renderer/presentation/widgets/mushaf_page_controls.dart';

class MushafToolbar extends StatelessWidget {
  const MushafToolbar({
    super.key,
    required this.bgColor,
    required this.textColor,
    required this.oneHanded,
    required this.page,
    required this.surah,
    required this.pageMode,
    required this.pageTitle,
    required this.readingToggle,
    required this.onSelectSurah,
    required this.onSwitch,
    required this.onTheme,
    required this.onShare,
    required this.onOneHanded,
  });
  final Color bgColor;
  final Color textColor;
  final bool oneHanded;
  final ValueListenable<int> page;
  final int surah;
  final bool pageMode;
  final String Function() pageTitle;
  final Widget readingToggle;
  final VoidCallback onSelectSurah;
  final VoidCallback onSwitch;
  final VoidCallback onTheme;
  final VoidCallback? onShare;
  final VoidCallback onOneHanded;
  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    final title = pageMode
        ? ValueListenableBuilder<int>(
            valueListenable: page,
            builder: (context, pageNum, _) => Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  pageTitle(),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    fontFamily: FurqanType.arabicFamily,
                  ),
                ),
                Text(
                  'khatmah_page_label'.tr(
                    namedArgs: {'current': localizeNumber(pageNum, context)},
                  ),
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.6),
                    fontSize: FurqanType.caption,
                    fontWeight: FontWeight.w400,
                    fontFamily: FurqanType.arabicFamily,
                  ),
                ),
              ],
            ),
          )
        : GestureDetector(
            onTap: onSelectSurah,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        isArabic
                            ? local_quran.getSurahNameArabic(surah)
                            : local_quran.getSurahNameEnglish(surah),
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          fontFamily: FurqanType.arabicFamily,
                        ),
                      ),
                    ),
                    const SizedBox(width: FurqanSpace.xs),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: textColor.withValues(alpha: 0.6),
                      size: 20,
                    ),
                  ],
                ),
                Text(
                  '${local_quran.getVerseCount(surah)} ${isArabic ? 'آيات' : 'verses'}',
                  style: TextStyle(
                    color: textColor.withValues(alpha: 0.6),
                    fontSize: FurqanType.caption,
                    fontFamily: FurqanType.arabicFamily,
                  ),
                ),
              ],
            ),
          );
    final actions = <Widget>[
      readingToggle,
      // View mode toggle
      IconButton(
        icon: Icon(
          !pageMode ? FlutterIslamicIcons.quran2 : FlutterIslamicIcons.quran,
          color: EmeraldColors.emerald600,
        ),
        onPressed: onSwitch,
        tooltip: pageMode
            ? (isArabic ? 'عرض السورة كقائمة' : 'Surah List View')
            : (isArabic ? 'عرض صفحة المصحف' : 'Mushaf Page View'),
      ),
      if (pageMode) ...[
        IconButton(
          icon: Icon(
            oneHanded ? Icons.touch_app_rounded : Icons.touch_app_outlined,
            color: oneHanded
                ? EmeraldColors.emerald600
                : textColor.withValues(alpha: 0.5),
          ),
          onPressed: onOneHanded,
          tooltip: isArabic ? 'التصفح بيد واحدة' : 'One-handed mode',
        ),
      ],
      IconButton(
        icon: const Icon(
          Icons.palette_outlined,
          color: EmeraldColors.emerald600,
        ),
        onPressed: onTheme,
        tooltip: isArabic ? 'لون الصفحة' : 'Page Theme',
      ),
      onShare == null
          ? const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(EmeraldColors.emerald600),
                ),
              ),
            )
          : IconButton(
              icon: const Icon(
                Icons.share_outlined,
                color: EmeraldColors.emerald600,
              ),
              onPressed: onShare,
              tooltip: 'common_share'.tr(),
            ),
    ];
    final back = BackButton(color: textColor);
    return Container(
      constraints: const BoxConstraints(minHeight: kToolbarHeight),
      color: bgColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final titleSpace =
              constraints.maxWidth -
              (actions.length + 1) * kMinInteractiveDimension;
          if (titleSpace < MediaQuery.textScalerOf(context).scale(16) * 6) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    back,
                    Expanded(child: title),
                    const SizedBox(width: kMinInteractiveDimension),
                  ],
                ),
                Wrap(alignment: WrapAlignment.center, children: actions),
              ],
            );
          }
          return Row(
            children: [
              back,
              Expanded(child: title),
              ...actions,
            ],
          );
        },
      ),
    );
  }
}

class MushafFooter extends StatelessWidget {
  const MushafFooter({
    super.key,
    required this.bgColor,
    required this.textColor,
    required this.oneHanded,
    required this.page,
    required this.listSurah,
    required this.onSurah,
    required this.juz,
    required this.hizb,
    required this.onJuz,
    required this.onHizb,
    required this.controller,
  });
  final Color bgColor;
  final Color textColor;
  final bool oneHanded;
  final ValueListenable<int> page;
  final int? listSurah;
  final ValueChanged<int> onSurah;
  final int Function() juz;
  final int Function() hizb;
  final ValueChanged<int> onJuz;
  final ValueChanged<int> onHizb;
  final PageController controller;
  @override
  Widget build(BuildContext context) {
    if (listSurah != null) {
      final surah = listSurah!;
      // In surah list mode, show surah navigation arrows
      final isArabic = context.locale.languageCode == 'ar';
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: surah > 1 ? () => onSurah(surah - 1) : null,
              icon: Icon(
                Icons.arrow_back_ios_rounded,
                size: 14,
                color: surah > 1
                    ? EmeraldColors.emerald600
                    : textColor.withValues(alpha: 0.3),
              ),
              label: Text(
                isArabic ? 'السابقة' : 'Previous',
                style: TextStyle(
                  color: surah > 1
                      ? EmeraldColors.emerald600
                      : textColor.withValues(alpha: 0.3),
                  fontSize: FurqanType.caption,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                ),
              ),
            ),
            Text(
              '${isArabic ? 'سورة' : 'Surah'} $surah / 114',
              style: TextStyle(
                color: textColor.withValues(alpha: 0.6),
                fontSize: FurqanType.caption,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
              ),
            ),
            TextButton.icon(
              onPressed: surah < 114 ? () => onSurah(surah + 1) : null,
              icon: Text(
                isArabic ? 'التالية' : 'Next',
                style: TextStyle(
                  color: surah < 114
                      ? EmeraldColors.emerald600
                      : textColor.withValues(alpha: 0.3),
                  fontSize: FurqanType.caption,
                  fontFamily: isArabic ? FurqanType.arabicFamily : null,
                ),
              ),
              label: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: surah < 114
                    ? EmeraldColors.emerald600
                    : textColor.withValues(alpha: 0.3),
              ),
            ),
          ],
        ),
      );
    }

    final isArabic = context.locale.languageCode == 'ar';
    final color = textColor;

    Widget menu(
      int current,
      int count,
      String Function(int, bool) label,
      ValueChanged<int> navigate,
      Color ink,
    ) {
      return PopupMenuButton<int>(
        initialValue: current,
        tooltip: label(current, isArabic),
        color: bgColor,
        onSelected: navigate,
        itemBuilder: (_) => [
          for (var i = 1; i <= count; i++)
            PopupMenuItem(
              value: i,
              child: Text(label(i, isArabic), style: TextStyle(color: color)),
            ),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label(current, isArabic),
                  style: TextStyle(
                    color: ink,
                    fontSize: FurqanType.caption,
                    fontWeight: FontWeight.w600,
                    fontFamily: isArabic ? FurqanType.arabicFamily : 'Ubuntu',
                  ),
                ),
              ),
              Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: ink),
            ],
          ),
        ),
      );
    }

    final selectors = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ValueListenableBuilder<int>(
        valueListenable: page,
        builder: (context, _, child) => Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            menu(juz(), 30, juzLabel, onJuz, EmeraldColors.emerald600),
            menu(hizb(), 60, hizbLabel, onHizb, color),
          ],
        ),
      ),
    );
    return oneHanded
        ? MushafPageControls(
            controller: controller,
            color: color,
            child: selectors,
          )
        : SizedBox(width: double.infinity, child: selectors);
  }
}
