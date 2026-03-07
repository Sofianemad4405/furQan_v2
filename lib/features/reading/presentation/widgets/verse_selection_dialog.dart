import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:furqan/features/quran_renderer/data/quran_data_service.dart';
import 'package:furqan/core/themes/emerald_colors.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';

/// Dialog for selecting verses to share from the current page
class VerseSelectionDialog extends StatefulWidget {
  final int pageNumber;
  final Function(List<VerseInfo>) onConfirm;

  const VerseSelectionDialog({
    super.key,
    required this.pageNumber,
    required this.onConfirm,
  });

  @override
  State<VerseSelectionDialog> createState() => _VerseSelectionDialogState();
}

class _VerseSelectionDialogState extends State<VerseSelectionDialog> {
  int? _rangeStart;
  int? _rangeEnd;
  List<VerseInfo> _pageVerses = [];

  @override
  void initState() {
    super.initState();
    _loadPageVerses();
  }

  void _loadPageVerses() {
    try {
      final pageData = getPageData(widget.pageNumber);
      final List<VerseInfo> verses = [];

      for (final range in pageData) {
        final surah = int.tryParse(range['surah'].toString());
        final start = int.tryParse(range['start'].toString());
        final end = int.tryParse(range['end'].toString());

        if (surah == null || start == null || end == null) continue;

        for (int ayah = start; ayah <= end; ayah++) {
          try {
            final verseText = getVerse(surah, ayah);
            final surahNameArabic = getSurahNameArabic(surah);
            final surahNameEnglish = getSurahNameEnglish(surah);
            verses.add(
              VerseInfo(
                surahNumber: surah,
                ayahNumber: ayah,
                verseText: verseText,
                surahNameArabic: surahNameArabic,
                surahNameEnglish: surahNameEnglish,
              ),
            );
          } catch (_) {}
        }
      }

      setState(() {
        _pageVerses = verses;
      });
    } catch (e) {
      // Error loading verses
    }
  }

  void _toggleVerse(int index) {
    setState(() {
      if (_rangeStart == null) {
        // First selection
        _rangeStart = index;
        _rangeEnd = index;
      } else if (_rangeStart == index && _rangeEnd == index) {
        // Deselect if clicking the only selected item
        _rangeStart = null;
        _rangeEnd = null;
      } else if (index < _rangeStart!) {
        // Extend range backwards
        _rangeStart = index;
      } else if (index > _rangeEnd!) {
        // Extend range forwards
        _rangeEnd = index;
      } else {
        // Click within range - reset to this single item
        _rangeStart = index;
        _rangeEnd = index;
      }
    });
  }

  bool _isVerseSelected(int index) {
    if (_rangeStart == null || _rangeEnd == null) return false;
    return index >= _rangeStart! && index <= _rangeEnd!;
  }

  void _selectAll() {
    setState(() {
      if (_rangeStart == 0 && _rangeEnd == _pageVerses.length - 1) {
        _rangeStart = null;
        _rangeEnd = null;
      } else {
        _rangeStart = 0;
        _rangeEnd = _pageVerses.length - 1;
      }
    });
  }

  int get _selectedCount {
    if (_rangeStart == null || _rangeEnd == null) return 0;
    return _rangeEnd! - _rangeStart! + 1;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.5,
          maxWidth: MediaQuery.of(context).size.width * 0.9,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'mushaf_select_verses'.tr(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                      fontFamily: 'IBM Plex Sans Arabic',
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: Icon(
                    Icons.close_rounded,
                    color: isDark ? Colors.white : Colors.black,
                    size: 20,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Select all button
            SizedBox(
              height: 36,
              child: TextButton.icon(
                onPressed: _selectAll,
                icon: Icon(
                  _rangeStart == 0 && _rangeEnd == _pageVerses.length - 1
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  color: EmeraldColors.emerald600,
                  size: 20,
                ),
                label: Text(
                  _rangeStart == 0 && _rangeEnd == _pageVerses.length - 1
                      ? 'mushaf_deselect_all'.tr()
                      : 'common_select_all'.tr(),
                  style: const TextStyle(
                    fontFamily: 'IBM Plex Sans Arabic',
                    color: EmeraldColors.emerald600,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
            const Divider(height: 8),
            // Verse list (scrollable)
            Expanded(
              child: _pageVerses.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      shrinkWrap: false,
                      itemCount: _pageVerses.length,
                      itemBuilder: (context, index) {
                        final verse = _pageVerses[index];
                        final isSelected = _isVerseSelected(index);

                        return Card(
                          color: isSelected
                              ? (isDark
                                    ? EmeraldColors.emerald900.withOpacity(0.5)
                                    : EmeraldColors.emerald50)
                              : (isDark
                                    ? const Color(0xFF1E293B)
                                    : Colors.grey[100]),
                          margin: const EdgeInsets.only(bottom: 6),
                          child: InkWell(
                            onTap: () => _toggleVerse(index),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Row(
                                children: [
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.circle_outlined,
                                    color: isSelected
                                        ? (isDark
                                              ? EmeraldColors.emerald400
                                              : EmeraldColors.emerald600)
                                        : Colors.grey,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${isArabic ? verse.surahNameArabic : verse.surahNameEnglish} - ${isArabic ? 'آية' : 'Verse'} ${verse.ayahNumber}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: isSelected
                                                ? (isDark
                                                      ? EmeraldColors.emerald300
                                                      : EmeraldColors
                                                            .emerald600)
                                                : Colors.grey,
                                            fontFamily: 'IBM Plex Sans Arabic',
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          verse.verseText,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontFamily: 'Amiri',
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black87,
                                            height: 1.6,
                                          ),
                                          textDirection: ui.TextDirection.rtl,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            // Selected count
            if (_selectedCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? EmeraldColors.emerald900.withOpacity(0.5)
                      : EmeraldColors.emerald50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$_selectedCount ${_selectedCount == 1 ? (isArabic ? 'آية محددة' : 'verse selected') : (isArabic ? 'آيات محددة' : 'verses selected')}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: isDark
                        ? EmeraldColors.emerald300
                        : EmeraldColors.emerald700,
                    fontFamily: 'IBM Plex Sans Arabic',
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 12),
            // Confirm button
            Container(
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [EmeraldColors.emerald500, EmeraldColors.emerald600],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ElevatedButton(
                onPressed: _selectedCount == 0
                    ? null
                    : () {
                        final selectedVersesList = _pageVerses
                            .asMap()
                            .entries
                            .where((entry) => _isVerseSelected(entry.key))
                            .map((entry) => entry.value)
                            .toList();
                        widget.onConfirm(selectedVersesList);
                        Navigator.of(context).pop();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: Colors.grey,
                ),
                child: Text(
                  'mushaf_share_selected'.tr(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'IBM Plex Sans Arabic',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
