import 'dart:async';
import 'dart:developer' as dev;
import 'dart:io';
import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';
import 'package:furqan/features/reading/domain/entities/mushaf_text_ayah.dart';
import 'package:furqan/features/reading/domain/entities/surah.dart';
import 'package:furqan/features/reading/domain/entities/verse.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_state.dart';
import 'package:furqan/features/reading/presentation/widgets/shareable_verse_card.dart';
import 'package:furqan/features/reading/presentation/widgets/similarity_match_sheet.dart';
import 'package:furqan/features/reading/presentation/widgets/tafsir_provider_card.dart';

class SurahLyricsView extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final String surahNameArabic;
  final ScrollController scrollController;

  const SurahLyricsView({
    super.key,
    required this.surahNumber,
    required this.surahName,
    required this.surahNameArabic,
    required this.scrollController,
  });

  @override
  State<SurahLyricsView> createState() => _SurahLyricsViewState();
}

class _SurahLyricsViewState extends State<SurahLyricsView> {
  // Local audio player for single ayah playback
  final AudioPlayer _ayahAudioPlayer = AudioPlayer();
  StreamSubscription? _playerStateSubscription;
  int? _currentlyPlayingAyah;

  // Keys for scrolling
  final Map<int, GlobalKey> _ayahKeys = {};

  @override
  void initState() {
    super.initState();
    // Load surah data using named parameter
    context.read<MushafTextCubit>().loadSurah(surahNumber: widget.surahNumber);
  }

  @override
  void dispose() {
    _ayahAudioPlayer.dispose();
    _playerStateSubscription?.cancel();
    super.dispose();
  }

  void _scrollToAyah(int ayahNumber) {
    final key = _ayahKeys[ayahNumber];
    if (key != null) {
      final ctx = key.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          alignment: 0.1, // Near top
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[700] : Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.surahNameArabic,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    Text(
                      widget.surahName,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  color: isDark ? Colors.white70 : Colors.black54,
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Content
          Expanded(
            child: BlocListener<AudioCubit, AudioState>(
              listenWhen: (prev, curr) =>
                  // Same surah and highlight changed
                  curr.currentSurahNumber == widget.surahNumber &&
                  prev.position != curr.position,
              listener: (context, audioState) {
                // AudioState doesn't track verse, but we can use highlightedAyahNumber from MushafTextState
                final mushafState = context.read<MushafTextCubit>().state;
                if (mushafState.highlightedAyahNumber != null) {
                  _scrollToAyah(mushafState.highlightedAyahNumber!);
                }
              },
              child: BlocBuilder<MushafTextCubit, MushafTextState>(
                builder: (context, state) {
                  if (state.status == MushafTextStatus.loading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.status == MushafTextStatus.error) {
                    return Center(child: Text(state.errorMessage ?? 'Error'));
                  }

                  final surah = state.currentSurah;
                  if (surah == null) {
                    return const Center(child: Text('Surah not found'));
                  }

                  return BlocBuilder<AudioCubit, AudioState>(
                    builder: (context, audioState) {
                      // Use highlightedAyahNumber from MushafTextState for verse highlight
                      final currentAyahNumber =
                          audioState.currentSurahNumber == widget.surahNumber
                          ? state.highlightedAyahNumber
                          : null;

                      return ListView.separated(
                        controller: widget.scrollController,
                        padding: const EdgeInsets.all(20),
                        itemCount: surah.ayahs.length + 1, // +1 for Footer
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          if (index == surah.ayahs.length) {
                            return const SizedBox(height: 80); // Bottom padding
                          }

                          final ayah = surah.ayahs[index];
                          // Ensure key exists
                          _ayahKeys.putIfAbsent(
                            ayah.ayahNumber,
                            () => GlobalKey(),
                          );

                          final isPlaying =
                              ayah.ayahNumber == currentAyahNumber;
                          final isSelected =
                              ayah.ayahNumber == state.selectedAyah?.ayahNumber;
                          final isLocalPlaying =
                              _currentlyPlayingAyah == ayah.ayahNumber;

                          return _buildAyahCard(
                            key: _ayahKeys[ayah.ayahNumber],
                            ayah: ayah,
                            isDark: isDark,
                            isArabic: context.locale.languageCode == 'ar',
                            isPlaying: isPlaying || isLocalPlaying,
                            isSelected: isSelected,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAyahCard({
    required Key? key,
    required MushafTextAyah ayah,
    required bool isDark,
    required bool isArabic,
    required bool isPlaying,
    required bool isSelected,
  }) {
    return GestureDetector(
      key: key,
      onTap: () => _showAyahActionsSheet(ayah),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isPlaying
              ? const Color(0xFF059669).withValues(alpha: 0.1)
              : (isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.03)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isPlaying
                ? const Color(0xFF059669).withValues(alpha: 0.3)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: Ayah Number & Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isPlaying
                        ? const Color(0xFF059669)
                        : (isDark ? Colors.white10 : Colors.black12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${ayah.ayahNumber}',
                    style: TextStyle(
                      color: isPlaying
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black54),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Icon(
                  Icons.more_horiz_rounded,
                  color: isDark ? Colors.white24 : Colors.black26,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Arabic Text
            Text(
              ayah.arabicText,
              textAlign: TextAlign.justify,
              textDirection: ui.TextDirection.rtl,
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 24,
                height: 2.0,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            // Translation
            Text(
              ayah.translationText,
              textAlign: TextAlign.left,
              textDirection: ui.TextDirection.ltr,
              style: TextStyle(
                fontSize: 14,
                height: 1.6,
                color: isDark ? Colors.white60 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAyahActionsSheet(MushafTextAyah ayah) {
    final isArabic = context.locale.languageCode == 'ar';
    // Highlight locally
    context.read<MushafTextCubit>().selectAyah(ayah);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header
                    Text(
                      '${ayah.surahNameEnglish} - ${isArabic ? 'آية' : 'Verse'} ${ayah.ayahNumber}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black,
                        fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    // Listen
                    _buildActionButton(
                      icon: Icons.headphones_rounded,
                      label: 'mushaf_listen'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showReciterSelectionSheet(
                          ayah,
                          Theme.of(context).brightness == Brightness.dark,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Translation
                    _buildActionButton(
                      icon: Icons.translate_rounded,
                      label: 'mushaf_translation'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTranslationSheet(
                          ayah,
                          Theme.of(context).brightness == Brightness.dark,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Tafsir
                    _buildActionButton(
                      icon: Icons.auto_stories_rounded,
                      label: 'reading_tafsir'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTafsirSheet(
                          ayah,
                          Theme.of(context).brightness == Brightness.dark,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Share
                    _buildActionButton(
                      icon: Icons.share_rounded,
                      label: 'mushaf_share'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showShareSheet(
                          ayah,
                          Theme.of(context).brightness == Brightness.dark,
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Copy
                    _buildActionButton(
                      icon: Icons.copy_rounded,
                      label: 'mushaf_copy'.tr(),
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: ayah.arabicText));
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'mushaf_copied_clipboard'.tr(),
                              style: const TextStyle(color: Colors.white),
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Find Similarities
                    _buildActionButton(
                      icon: Icons.manage_search_rounded,
                      label: 'mushaf_find_similarities'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (context) => SizedBox(
                            height: MediaQuery.of(context).size.height * 0.7,
                            child: SimilarityMatchSheet(
                              ayah: ayah,
                              isDark:
                                  Theme.of(context).brightness ==
                                  Brightness.dark,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    // Transliteration
                    _buildActionButton(
                      icon: Icons.abc_rounded,
                      label: 'reading_transliteration'.tr(),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showTransliterationSheet(
                          ayah,
                          Theme.of(context).brightness == Brightness.dark,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF059669), size: 22),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black,
                fontFamily: 'IBM Plex Sans Arabic',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showReciterSelectionSheet(MushafTextAyah ayah, bool isDark) {
    // Access reciters from the data source class static
    const reciters = RecitationLocalDataSource.availableReciters;
    final isArabic = context.locale.languageCode == 'ar';

    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[600] : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Title
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  isArabic ? 'اختر القارئ' : 'Select Reciter',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              // Reciter list
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: reciters.length,
                  itemBuilder: (context, index) {
                    final reciter = reciters[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isDark
                            ? const Color(0xFF059669)
                            : const Color(0xFF10B981),
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text(
                        isArabic ? reciter.nameAr : reciter.nameEn,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _playAyahWithReciter(ayah, reciter);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _playAyahWithReciter(
    MushafTextAyah ayah,
    LocalReciterInfo reciter,
  ) async {
    try {
      // Stop global
      await context.read<AudioCubit>().stop();
      // Stop local
      await _ayahAudioPlayer.stop();

      final recitationDataSource = sl<RecitationLocalDataSource>();
      final audioInfo = await recitationDataSource.getVerseAudioInfo(
        reciterId: reciter.id,
        surahNumber: ayah.surahNumber,
        ayahNumber: ayah.ayahNumber,
      );

      if (audioInfo == null || audioInfo.audioUrl.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('audio_not_found'.tr())));
        }
        return;
      }

      setState(() {
        _currentlyPlayingAyah = ayah.ayahNumber;
      });

      await _ayahAudioPlayer.setUrl(audioInfo.audioUrl);
      await _ayahAudioPlayer.play();

      _playerStateSubscription?.cancel();
      _playerStateSubscription = _ayahAudioPlayer.playerStateStream.listen((
        state,
      ) {
        if (state.processingState == ProcessingState.completed) {
          if (mounted) {
            setState(() {
              _currentlyPlayingAyah = null;
            });
          }
        }
      });
    } catch (e) {
      dev.log('Error: $e');
    }
  }

  void _showShareSheet(MushafTextAyah ayah, bool isDark) {
    final repaintBoundaryKey = GlobalKey();
    final rootContext = context;
    final isArabic = rootContext.locale.languageCode == 'ar';
    final responsive = Responsive(rootContext);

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
            padding: EdgeInsets.all(responsive.sp(24)),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(responsive.radius(24)),
              ),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 4,
                    width: 40,
                    color: Colors.grey,
                    margin: const EdgeInsets.only(bottom: 16),
                  ),
                  Text(
                    'reading_share_verse'.tr(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: ShareableVerseCard(
                      verse: Verse(
                        verseNumber: ayah.ayahNumber,
                        text: ayah.arabicText,
                        translation: ayah.translationText,
                        isLiked: false,
                      ),
                      surah: Surah(
                        index: ayah.surahNumber.toString(),
                        name: ayah.surahNameEnglish,
                        verses: [],
                        count: 0,
                      ),
                      displayVerseNumber: ayah.ayahNumber,
                      repaintBoundaryKey: repaintBoundaryKey,
                      isBasmala: false,
                      isArabic: isArabic,
                      isDarkMode: isDark,
                      surahNameArabic: ayah.surahNameArabic,
                    ),
                  ),
                  const SizedBox(height: 16),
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
                      label: Text('mushaf_share_as_card'.tr()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF059669),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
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
      final boundary =
          repaintBoundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) return;
      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final fileName =
          'verse_${ayah.surahNumber}_${ayah.ayahNumber}_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(pngBytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Verse ${ayah.ayahNumber} - ${ayah.surahNameEnglish}',
          subject: 'FurQan',
        ),
      );
    } catch (e) {
      dev.log('Share error: $e');
    }
  }

  void _showTranslationSheet(MushafTextAyah ayah, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.7,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                'mushaf_translation'.tr(),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                '${ayah.surahNameEnglish} - ${ayah.ayahNumber}',
                style: const TextStyle(color: Color(0xFF059669)),
              ),
              const SizedBox(height: 20),
              Text(
                ayah.arabicText,
                style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 22,
                  color: isDark ? Colors.white : Colors.black,
                ),
                textDirection: ui.TextDirection.rtl,
              ),
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 10),
              Text(
                ayah.translationText,
                style: TextStyle(
                  fontSize: 16,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTransliterationSheet(MushafTextAyah ayah, bool isDark) {
    final future = sl<ReadingRepo>().getTransliteration(
      ayah.surahNumber,
      ayah.ayahNumber,
    );
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.7,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: FutureBuilder<String?>(
          future: future,
          builder: (c, s) {
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  s.data ?? 'No data',
                  style: TextStyle(
                    fontSize: 18,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showTafsirSheet(MushafTextAyah ayah, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.8,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: FutureBuilder(
          future: sl<ReadingRepo>().getTafsirProviders(),
          builder: (c, s) {
            if (!s.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = s.data as List;
            return ListView.builder(
              itemCount: list.length,
              itemBuilder: (c, i) => TafsirProviderCard(
                provider: list[i],
                surahNo: ayah.surahNumber,
                ayahNo: ayah.ayahNumber,
                isDark: isDark,
                readingRepo: sl<ReadingRepo>(),
              ),
            );
          },
        ),
      ),
    );
  }
}
