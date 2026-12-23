import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/mushaf_text_cubit.dart';
import '../cubit/mushaf_text_state.dart';
import 'mushaf_text_content.dart';

class TextReaderToolbar extends StatelessWidget {
  const TextReaderToolbar({
    super.key,
    required this.state,
    required this.isDark,
    required this.isLandscape,
    required this.continuous,
    required this.onShare,
    required this.onToggle,
  });
  final MushafTextState state;
  final bool isDark;
  final bool isLandscape;
  final bool continuous;
  final VoidCallback onShare;
  final VoidCallback onToggle;
  @override
  Widget build(BuildContext context) {
    final surah = state.currentSurah;
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          AppBackButton(
            onPressed: () => Navigator.pop(context),
            color: isDark ? Colors.white : Colors.black,
          ),
          Expanded(
            child: Center(
              child: surah == null
                  ? const SizedBox.shrink()
                  : Text(
                      isArabic ? surah.nameArabic : surah.nameEnglish,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
            ),
          ),
          if (!isLandscape)
            IconButton(
              icon: Icon(
                continuous
                    ? Icons.view_agenda_rounded
                    : Icons.chrome_reader_mode_rounded,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
              onPressed: onToggle,
              onLongPress: onShare,
              tooltip: continuous
                  ? 'mushaf_switch_to_pages'.tr()
                  : 'mushaf_switch_to_scroll'.tr(),
            ),
          IconButton(
            icon: Icon(
              Icons.remove_circle_outline_rounded,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            tooltip: 'reading_decrease_font'.tr(),
            onPressed: () => context.read<MushafTextCubit>().decreaseFontSize(),
          ),
          IconButton(
            icon: Icon(
              Icons.add_circle_outline_rounded,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            tooltip: 'reading_increase_font'.tr(),
            onPressed: () => context.read<MushafTextCubit>().increaseFontSize(),
          ),
        ],
      ),
    );
  }
}

class TextReaderFooter extends StatelessWidget {
  const TextReaderFooter({
    super.key,
    required this.current,
    required this.total,
    required this.isDark,
    required this.isLandscape,
    required this.onPrevious,
    required this.onNext,
  });
  final int current;
  final int total;
  final bool isDark;
  final bool isLandscape;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Previous button
          IconButton(
            tooltip: MaterialLocalizations.of(context).previousPageTooltip,
            onPressed: onPrevious,
            icon: Icon(
              Icons.arrow_back_ios_rounded,
              size: 20,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            iconSize: 20,
          ),
          // Page indicator in center
          Expanded(
            child: Center(
              child: MushafPageIndicator(
                currentPage: current,
                totalPages: total,
                isDark: isDark,
                isLandscape: isLandscape,
              ),
            ),
          ),
          // Next button
          IconButton(
            tooltip: MaterialLocalizations.of(context).nextPageTooltip,
            onPressed: onNext,
            icon: Icon(
              Icons.arrow_forward_ios_rounded,
              size: 20,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            iconSize: 20,
          ),
        ],
      ),
    );
  }
}
