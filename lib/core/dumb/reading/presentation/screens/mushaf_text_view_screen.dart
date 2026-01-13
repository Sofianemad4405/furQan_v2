import 'dart:developer' as dev;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/dumb/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/mushaf_text_surah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/surah.dart';
import 'package:furqan/core/dumb/reading/domain/entities/verse.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/core/dumb/reading/presentation/cubit/mushaf_text_state.dart';
import 'package:furqan/core/dumb/reading/presentation/widgets/mushaf_surah_header.dart';
import 'package:furqan/core/dumb/reading/presentation/widgets/shareable_verse_card.dart';

/// Mushaf Text View - Continuous text-based Quran reading mode for a single surah
class MushafTextViewScreen extends StatefulWidget {
  final int? initialSurahNumber;
  final int? initialAyahNumber;

  const MushafTextViewScreen({
    super.key,
    this.initialSurahNumber,
    this.initialAyahNumber,
  });

  @override
  State<MushafTextViewScreen> createState() => _MushafTextViewScreenState();
}

class _MushafTextViewScreenState extends State<MushafTextViewScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load only the selected surah (default to surah 1 if not specified)
      final surahNumber = widget.initialSurahNumber ?? 1;
      context.read<MushafTextCubit>().loadSurah(
        surahNumber: surahNumber,
        initialAyahNumber: widget.initialAyahNumber,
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          Positioned.fill(
            child: BlocBuilder<MushafTextCubit, MushafTextState>(
              builder: (context, state) {
                if (state.status == MushafTextStatus.loading) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF059669)),
                        SizedBox(height: 16),
                        Text(
                          'Loading...',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                if (state.status == MushafTextStatus.error) {
                  return Center(
                    child: Text(
                      state.errorMessage ?? 'Error loading Quran',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  );
                }

                if (state.status == MushafTextStatus.loaded && state.currentSurah != null) {
                  return SafeArea(
                    child: Column(
                      children: [
                        _buildAppBar(context, isDark, state),
                        Expanded(
                          child: _buildSurahContent(context, state, isDark),
                        ),
                      ],
                    ),
                  );
                }

                return const SizedBox.expand();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, bool isDark, MushafTextState state) {
    final surah = state.currentSurah;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: Icon(
              context.locale.languageCode == 'ar'
                  ? Icons.arrow_forward_ios_rounded
                  : Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : Colors.black,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const Spacer(),
          // Surah name as title
          if (surah != null)
            Text(
              context.locale.languageCode == 'ar' 
                  ? surah.nameArabic 
                  : surah.nameEnglish,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          const Spacer(),
          // Font size controls
          IconButton(
            icon: Icon(
              Icons.text_decrease,
              color: isDark ? Colors.white70 : Colors.black54,
              size: 20,
            ),
            onPressed: () => context.read<MushafTextCubit>().decreaseFontSize(),
          ),
          IconButton(
            icon: Icon(
              Icons.text_increase,
              color: isDark ? Colors.white70 : Colors.black54,
              size: 20,
            ),
            onPressed: () => context.read<MushafTextCubit>().increaseFontSize(),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahContent(
    BuildContext context,
    MushafTextState state,
    bool isDark,
  ) {
    final surah = state.currentSurah!;
    
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: _SurahSection(
        surah: surah,
        isDark: isDark,
        fontSize: state.fontSize,
        selectedAyah: state.selectedAyah,
        onAyahSelected: (ayah) {
          context.read<MushafTextCubit>().selectAyah(ayah);
        },
      ),
    );
  }
}

/// Individual Surah section with continuous text and selection support
class _SurahSection extends StatefulWidget {
  final MushafTextSurah surah;
  final bool isDark;
  final double fontSize;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;

  const _SurahSection({
    required this.surah,
    required this.isDark,
    required this.fontSize,
    required this.selectedAyah,
    required this.onAyahSelected,
  });

  @override
  State<_SurahSection> createState() => _SurahSectionState();
}

class _SurahSectionState extends State<_SurahSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Surah header
          MushafSurahHeader(
            surah: widget.surah,
            isDark: widget.isDark,
          ),
          
          // Basmala (except for Surah 9 - At-Tawbah and Surah 1 - Al-Fatiha which has it in the text)
          if (widget.surah.surahNumber != 9 && widget.surah.surahNumber != 1)
            MushafBasmala(
              isDark: widget.isDark,
              fontSize: widget.fontSize,
            ),
          
          const SizedBox(height: 8),
          
          // Continuous Quran text with selection support
          _AyahSelectableText(
            surah: widget.surah,
            isDark: widget.isDark,
            fontSize: widget.fontSize,
            selectedAyah: widget.selectedAyah,
            onAyahSelected: widget.onAyahSelected,
          ),
          
          // صدق الله العظيم at the end of the surah
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'صَدَقَ اللَّهُ الْعَظِيمُ',
              textAlign: TextAlign.center,
              textDirection: ui.TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: widget.fontSize,
                color: widget.isDark ? const Color(0xFFD4AF37) : const Color(0xFF1A4D2E),
                fontWeight: FontWeight.w600,
                height: 1.8,
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// Helper class to track ayah positions
class _AyahPosition {
  final int startOffset;
  final int endOffset;
  final MushafTextAyah ayah;

  _AyahPosition({
    required this.startOffset,
    required this.endOffset,
    required this.ayah,
  });
}

/// Custom selectable text widget that enforces single-ayah selection
class _AyahSelectableText extends StatefulWidget {
  final MushafTextSurah surah;
  final bool isDark;
  final double fontSize;
  final MushafTextAyah? selectedAyah;
  final Function(MushafTextAyah) onAyahSelected;

  const _AyahSelectableText({
    required this.surah,
    required this.isDark,
    required this.fontSize,
    required this.selectedAyah,
    required this.onAyahSelected,
  });

  @override
  State<_AyahSelectableText> createState() => _AyahSelectableTextState();
}

class _AyahSelectableTextState extends State<_AyahSelectableText> {
  final List<_AyahPosition> _ayahPositions = [];
  
  @override
  void initState() {
    super.initState();
    _buildAyahPositions();
  }
  
  @override
  void didUpdateWidget(_AyahSelectableText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.surah != widget.surah) {
      _buildAyahPositions();
    }
  }

  void _buildAyahPositions() {
    _ayahPositions.clear();
    int currentOffset = 0;
    
    for (final ayah in widget.surah.ayahs) {
      final text = ayah.arabicText + ayah.ayahSeparator;
      final start = currentOffset;
      final end = currentOffset + text.length;
      
      _ayahPositions.add(_AyahPosition(
        startOffset: start,
        endOffset: end,
        ayah: ayah,
      ));
      
      currentOffset = end;
    }
  }

  MushafTextAyah? _findAyahAtOffset(int offset) {
    for (final pos in _ayahPositions) {
      if (offset >= pos.startOffset && offset < pos.endOffset) {
        return pos.ayah;
      }
    }
    return null;
  }

  bool _selectionSpansMultipleAyahs(int start, int end) {
    MushafTextAyah? startAyah;
    MushafTextAyah? endAyah;
    
    for (final pos in _ayahPositions) {
      if (start >= pos.startOffset && start < pos.endOffset) {
        startAyah = pos.ayah;
      }
      if (end > pos.startOffset && end <= pos.endOffset) {
        endAyah = pos.ayah;
      }
    }
    
    return startAyah != endAyah;
  }

  @override
  Widget build(BuildContext context) {
    // Build the continuous text with styled ayah separators
    final textSpans = <InlineSpan>[];
    
    for (final ayah in widget.surah.ayahs) {
      // Arabic text
      textSpans.add(TextSpan(
        text: ayah.arabicText,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: widget.fontSize,
          height: 2.0,
          color: widget.isDark ? Colors.white : Colors.black87,
        ),
      ));
      
      // Ayah separator with number
      textSpans.add(TextSpan(
        text: ayah.ayahSeparator,
        style: TextStyle(
          fontFamily: 'Amiri',
          fontSize: widget.fontSize * 0.85,
          color: widget.isDark
              ? const Color(0xFFD4AF37)
              : const Color(0xFF059669),
          fontWeight: FontWeight.w600,
        ),
      ));
    }

    return Directionality(
      textDirection: ui.TextDirection.rtl,
      child: SelectableText.rich(
        TextSpan(children: textSpans),
        textDirection: ui.TextDirection.rtl,
        textAlign: TextAlign.justify,
        enableInteractiveSelection: true,
        selectionControls: MaterialTextSelectionControls(),
        contextMenuBuilder: (context, editableTextState) {
          final selection = editableTextState.textEditingValue.selection;
          if (!selection.isValid || selection.isCollapsed) {
            return const SizedBox.shrink();
          }
          
          final start = selection.start;
          final end = selection.end;
          
          // Check if selection spans multiple ayahs
          final spansMultiple = _selectionSpansMultipleAyahs(start, end);
          
          // Find the selected ayah (for single ayah operations)
          final selectedAyah = _findAyahAtOffset(start);
          
          // Get selected text for copy
          final selectedText = editableTextState.textEditingValue.text.substring(start, end);
          
          return _buildContextMenu(
            context,
            editableTextState,
            selectedAyah,
            spansMultiple,
            selectedText,
          );
        },
      ),
    );
  }

  Widget _buildContextMenu(
    BuildContext context,
    EditableTextState editableTextState,
    MushafTextAyah? selectedAyah,
    bool spansMultipleAyahs,
    String selectedText,
  ) {
    final isDark = widget.isDark;
    
    return AdaptiveTextSelectionToolbar(
      anchors: editableTextState.contextMenuAnchors,
      children: [
        // Copy button - always available for any selection
        TextButton.icon(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: selectedText));
            editableTextState.hideToolbar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('mushaf_copy'.tr()),
                behavior: SnackBarBehavior.floating,
                duration: const Duration(seconds: 1),
              ),
            );
          },
          icon: const Icon(Icons.copy, size: 18),
          label: Text('mushaf_copy'.tr()),
        ),
        // Share button - only for single ayah
        if (!spansMultipleAyahs && selectedAyah != null)
          TextButton.icon(
            onPressed: () {
              editableTextState.hideToolbar();
              widget.onAyahSelected(selectedAyah);
              _showShareSheet(selectedAyah, isDark);
            },
            icon: const Icon(Icons.share, size: 18),
            label: Text('mushaf_share'.tr()),
          ),
        // Translation button - only for single ayah
        if (!spansMultipleAyahs && selectedAyah != null)
          TextButton.icon(
            onPressed: () {
              editableTextState.hideToolbar();
              _showTranslationSheet(selectedAyah, isDark);
            },
            icon: const Icon(Icons.translate, size: 18),
            label: Text('mushaf_translation'.tr()),
          ),
      ],
    );
  }

  void _showTranslationSheet(MushafTextAyah ayah, bool isDark) {
    final rootContext = context;
    final isArabic = rootContext.locale.languageCode == 'ar';
    
    showModalBottomSheet(
      context: rootContext,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.75,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  // Title
                  Text(
                    'mushaf_translation'.tr(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  // Surah and Ayah info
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
                  // Arabic text
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.black.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ayah.arabicText,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 22,
                        height: 1.8,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      textDirection: ui.TextDirection.rtl,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Translation text
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF059669).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      ayah.translationText,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.6,
                        color: isDark ? Colors.grey[300] : Colors.grey[800],
                      ),
                      textAlign: TextAlign.start,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Close button
                  TextButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: Text(
                      'common_cancel'.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showShareSheet(MushafTextAyah ayah, bool isDark) {
    final repaintBoundaryKey = GlobalKey();
    final rootContext = context;
    final isArabic = rootContext.locale.languageCode == 'ar';

    showModalBottomSheet(
      context: rootContext,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Handle bar
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey[400],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  // Title
                  Text(
                    'reading_share_verse'.tr(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Verse card preview
                  Center(
                    child: ShareableVerseCard(
                      verse: Verse(
                        verseNumber: ayah.ayahNumber,
                        text: ayah.arabicText,
                        translation: ayah.translationText,
                        isLiked: false,
                      ),
                      surah: Surah(
                        index: ayah.surahNumber.toString().padLeft(3, '0'),
                        name: ayah.surahNameArabic,
                        verses: [],
                        count: 0,
                      ),
                      displayVerseNumber: ayah.ayahNumber,
                      repaintBoundaryKey: repaintBoundaryKey,
                      isBasmala: false,
                      isArabic: isArabic,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Share as card button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        await _shareAyahAsCard(
                          repaintBoundaryKey: repaintBoundaryKey,
                          ayah: ayah,
                        );
                        if (sheetContext.mounted) Navigator.pop(sheetContext);
                      },
                      icon: const Icon(Icons.share),
                      label: Text('mushaf_share_as_card'.tr(),style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Cancel button
                  TextButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                    },
                    child: Text(
                      'common_cancel'.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _shareAyahAsCard({
    required GlobalKey repaintBoundaryKey,
    required MushafTextAyah ayah,
  }) async {
    try {
      final boundary = repaintBoundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Could not capture verse card');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        throw Exception('Could not convert image to bytes');
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'verse_${ayah.surahNumber}_${ayah.ayahNumber}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);

      final shareText =
          'Verse ${ayah.ayahNumber} from Surah ${ayah.surahNameEnglish}';

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: shareText,
          subject: 'Quran Verse - FurQan App',
        ),
      );
    } catch (e) {
      dev.log('🔴 Share error: $e');
    }
  }
}
