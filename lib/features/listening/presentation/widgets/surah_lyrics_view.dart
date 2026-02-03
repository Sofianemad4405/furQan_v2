import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:extended_text/extended_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_state.dart';
import 'package:furqan/features/reading/presentation/widgets/tafsir_provider_card.dart';
import 'package:furqan/features/tafsir/presentation/entities/tafsir_provider_entity.dart';
import 'package:share_plus/share_plus.dart';

/// Lyrics view for listening session - displays all Ayat in a scrollable list
/// with full Ayah interaction capabilities (select, tafsir, share, etc.)
class SurahLyricsView extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final String surahNameArabic;

  const SurahLyricsView({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.surahNameArabic,
  });

  @override
  State<SurahLyricsView> createState() => _SurahLyricsViewState();
}

class _SurahLyricsViewState extends State<SurahLyricsView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Load the surah data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MushafTextCubit>().loadSurah(
            surahNumber: widget.surahNumber,
          );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header with drag handle
          _buildHeader(isDark, isArabic),
          
          // Content
          Expanded(
            child: BlocBuilder<MushafTextCubit, MushafTextState>(
              builder: (context, state) {
                if (state.status == MushafTextStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF059669),
                    ),
                  );
                }

                if (state.status == MushafTextStatus.error) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'errors_general'.tr(),
                          style: TextStyle(
                            color: isDark ? Colors.white54 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (state.currentSurah == null) {
                  return const SizedBox.shrink();
                }

                return _buildAyahList(state.currentSurah!.ayahs, isDark);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark, bool isArabic) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? Colors.white.withOpacity(0.1)
                : Colors.black.withOpacity(0.1),
          ),
        ),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black26,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Title
          Row(
            children: [
              Icon(
                Icons.lyrics_rounded,
                color: const Color(0xFF059669),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isArabic ? 'نص السورة' : 'Surah Text',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isArabic
                          ? widget.surahNameArabic
                          : widget.surahName,
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color(0xFF059669),
                        fontFamily: isArabic ? 'Amiri' : null,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close_rounded,
                  color: isDark ? Colors.white : Colors.black,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAyahList(List<MushafTextAyah> ayahs, bool isDark) {
    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      itemCount: ayahs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final ayah = ayahs[index];
        return _buildAyahCard(ayah, isDark);
      },
    );
  }

  Widget _buildAyahCard(MushafTextAyah ayah, bool isDark) {
    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1A1A2E).withOpacity(0.5)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.05)
                : Colors.black.withOpacity(0.05),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ayah number badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF059669).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF059669).withOpacity(0.3),
                ),
              ),
              child: Text(
                '${ayah.ayahNumber}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF059669),
                  fontFamily: 'monospace',
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            // Ayah text with selection support
            SelectionArea(
              contextMenuBuilder: (context, state) {
                return _buildContextMenu(context, state, ayah, isDark);
              },
              child: ExtendedText(
                ayah.arabicText,
                textDirection: ui.TextDirection.rtl,
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontSize: 24,
                  fontFamily: 'Amiri',
                  height: 1.8,
                  color: isDark ? Colors.white : Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContextMenu(
    BuildContext context,
    SelectableRegionState state,
    MushafTextAyah ayah,
    bool isDark,
  ) {
    const menuTextStyle = TextStyle(
      fontFamily: 'IBM Plex Sans Arabic',
      color: Color(0xFF059669),
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );

    return AdaptiveTextSelectionToolbar(
      anchors: state.contextMenuAnchors,
      children: [
        // Translation
        TextButton.icon(
          onPressed: () {
            state.hideToolbar();
            _showTranslationSheet(ayah);
          },
          icon: const Icon(
            Icons.translate_rounded,
            color: Color(0xFF059669),
            size: 18,
          ),
          label: Text('mushaf_translation'.tr(), style: menuTextStyle),
        ),
        
        // Tafsir
        TextButton.icon(
          onPressed: () {
            state.hideToolbar();
            _showTafsirSheet(ayah);
          },
          icon: const Icon(
            Icons.auto_stories_rounded,
            color: Color(0xFF059669),
            size: 18,
          ),
          label: Text('reading_tafsir'.tr(), style: menuTextStyle),
        ),
        
        // Share
        TextButton.icon(
          onPressed: () {
            state.hideToolbar();
            _shareAyah(ayah);
          },
          icon: const Icon(
            Icons.share_rounded,
            color: Color(0xFF059669),
            size: 18,
          ),
          label: Text('mushaf_share'.tr(), style: menuTextStyle),
        ),
        
        // More options
        PopupMenuButton<String>(
          icon: const Icon(
            Icons.more_horiz_rounded,
            color: Color(0xFF059669),
            size: 20,
          ),
          tooltip: 'mushaf_more'.tr(),
          color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) {
            switch (value) {
              case 'copy':
                state.copySelection(SelectionChangedCause.toolbar);
                state.hideToolbar();
                break;
              case 'select_all':
                state.selectAll(SelectionChangedCause.toolbar);
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              value: 'copy',
              child: Row(
                children: [
                  const Icon(Icons.copy_rounded, size: 18, color: Color(0xFF059669)),
                  const SizedBox(width: 8),
                  Text('mushaf_copy'.tr(), style: menuTextStyle),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'select_all',
              child: Row(
                children: [
                  const Icon(Icons.select_all_rounded, size: 18, color: Color(0xFF059669)),
                  const SizedBox(width: 8),
                  Text('mushaf_select_all'.tr(), style: menuTextStyle),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showTranslationSheet(MushafTextAyah ayah) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Icon(Icons.translate_rounded, color: Color(0xFF059669)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'mushaf_translation'.tr(),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            
            // Translation content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Arabic text
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF059669).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        ayah.arabicText,
                        textAlign: TextAlign.right,
                        textDirection: ui.TextDirection.rtl,
                        style: TextStyle(
                          fontSize: 22,
                          fontFamily: 'Amiri',
                          height: 1.8,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Translation
                    Text(
                      ayah.translationText,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Reference
                    Text(
                      ayah.englishReference,
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color(0xFF059669),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTafsirSheet(MushafTextAyah ayah) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                // Title
                Text(
                  'reading_tafsir'.tr(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                // Ayah reference
                Text(
                  '${ayah.surahNameEnglish} - ${isArabic ? 'آية' : 'Verse'} ${ayah.ayahNumber}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF059669),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                // Tafsir providers list
                Expanded(
                  child: FutureBuilder<List<TafsirProviderEntity>>(
                    future: sl<ReadingRepo>().getTafsirProviders(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF059669),
                          ),
                        );
                      }
                      if (snapshot.hasError || !snapshot.hasData) {
                        return Center(
                          child: Text(
                            'error_no_data'.tr(),
                            style: TextStyle(
                              color: isDark ? Colors.white54 : Colors.black54,
                            ),
                          ),
                        );
                      }

                      final providers = snapshot.data!;
                      return ListView.builder(
                        itemCount: providers.length,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemBuilder: (context, index) {
                          return TafsirProviderCard(
                            provider: providers[index],
                            surahNo: ayah.surahNumber,
                            ayahNo: ayah.ayahNumber,
                            isDark: isDark,
                            readingRepo: sl<ReadingRepo>(),
                          );
                        },
                      );
                    },
                  ),
                ),
                // Close button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: Text('common_cancel'.tr()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _shareAyah(MushafTextAyah ayah) {
    final text = '''
${ayah.arabicText}

${ayah.translationText}

${ayah.englishReference}
''';
    Share.share(text);
  }
}
