import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/features/search/domain/search_response.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/features/reading/presentation/widgets/tafsir_content.dart';
import 'package:furqan/core/services/prefs.dart';
import 'dart:developer' as logger;
import 'package:furqan/core/ui/snackbar_helper.dart';

class SearchResultCard extends StatefulWidget {
  final SearchAyah ayah;
  final bool isDark;
  final VoidCallback onTap;
  final String? searchQuery;
  final bool isCompact;

  const SearchResultCard({
    super.key,
    required this.ayah,
    required this.isDark,
    required this.onTap,
    this.searchQuery,
    this.isCompact = false,
  });

  @override
  State<SearchResultCard> createState() => _SearchResultCardState();
}

class _SearchResultCardState extends State<SearchResultCard> {
  late final AudioPlayer _player;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _showMore = false;
  bool _openedTafsir = false;

  // Transliteration state
  String? _transliteration;
  bool _transliterationLoading = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    GlobalAudioManager().registerPlayer(
      _player,
      'search_${widget.ayah.number}',
    );
    _loadTransliteration();
  }

  Future<void> _loadTransliteration() async {
    setState(() => _transliterationLoading = true);
    try {
      final transliteration = await context
          .read<VerseResources>()
          .getTransliteration(
            widget.ayah.surah.number,
            widget.ayah.numberInSurah,
          );
      if (mounted) {
        setState(() {
          _transliteration = transliteration;
          _transliterationLoading = false;
        });
      }
    } catch (e) {
      logger.log('❌ Error loading transliteration: $e');
      if (mounted) {
        setState(() => _transliterationLoading = false);
      }
    }
  }

  @override
  void dispose() {
    GlobalAudioManager().unregisterPlayer('search_${widget.ayah.number}');
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    if (_isLoading) return;
    try {
      if (_isPlaying) {
        await _player.pause();
        return;
      }
      setState(() => _isLoading = true);
      GlobalAudioManager().stopAllExcept('search_${widget.ayah.number}');
      final audio = await context.read<VerseResources>().getVerseAudio(
        widget.ayah.surah.number,
        widget.ayah.numberInSurah,
      );
      if (!mounted) return;
      if (audio.isEmpty) throw StateError('No verse audio available');
      await _player.setUrl(audio.values.first.url);
      if (!mounted) return;
      setState(() {
        _isPlaying = true;
        _isLoading = false;
      });

      // The play future completes on pause, stop or completion. Avoid adding
      // another stream listener on every tap.
      await _player.play();
      if (!mounted) return;
      if (_player.processingState == ProcessingState.completed) {
        await _player.pause();
      }
    } catch (error) {
      if (!mounted) return;
      logger.log('Verse audio playback failed', error: error);
      SnackBarHelper.showSnackBarOnce(
        context,
        'errors_audio_play'.tr(),
        backgroundColor: Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isPlaying = false;
        });
      }
    }
  }

  Widget _buildHighlightedText(String text, TextStyle baseStyle) {
    final query = widget.searchQuery;
    if (query == null || query.isEmpty) {
      return Text(
        text,
        textAlign: TextAlign.right,
        textDirection: ui.TextDirection.rtl,
        style: baseStyle,
      );
    }

    final List<TextSpan> spans = [];
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    int start = 0;

    while (true) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        }
        break;
      }

      if (index > start) {
        spans.add(
          TextSpan(text: text.substring(start, index), style: baseStyle),
        );
      }

      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: baseStyle.copyWith(
            backgroundColor: FurqanColors.emeraldBright.withValues(alpha: 0.3),
            color: widget.isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

      start = index + query.length;
    }

    return RichText(
      textAlign: TextAlign.right,
      textDirection: ui.TextDirection.rtl,
      text: TextSpan(children: spans),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isCompact) {
      return _buildCompactCard();
    }
    return ValueListenableBuilder<bool>(
      valueListenable: context.read<Prefs>().transliteration,
      builder: (_, visible, _) => _buildFullCard(visible),
    );
  }

  Widget _buildCompactCard() {
    final isArabic = context.locale.languageCode == 'ar';
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: widget.isDark ? FurqanColors.nightRaised : Colors.white,
          borderRadius: BorderRadius.circular(FurqanRadius.md),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : FurqanColors.emeraldBright.withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [FurqanColors.emeraldBright, FurqanColors.emerald],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  widget.ayah.surah.number.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: FurqanType.caption,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isArabic
                        ? widget.ayah.surah.name
                        : widget.ayah.surah.englishName,
                    style: TextStyle(
                      fontSize: FurqanType.label,
                      fontWeight: FontWeight.bold,
                      color: widget.isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: FurqanSpace.xxs),
                  Text(
                    'search_ayah_number'.tr(
                      namedArgs: {
                        'number': widget.ayah.numberInSurah.toString(),
                      },
                    ),
                    style: TextStyle(
                      fontSize: 10,
                      color: widget.isDark ? Colors.white60 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullCard(bool visible) {
    final isArabic = context.locale.languageCode == 'ar';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: widget.isDark ? FurqanColors.nightRaised : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.05)
              : FurqanColors.emeraldBright.withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: FurqanColors.emeraldBright.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCardHeader(isArabic),
          _buildCardBody(visible),
          if (_openedTafsir)
            Visibility(
              visible: _showMore,
              maintainState: true,
              child: Padding(
                padding: const EdgeInsets.all(FurqanSpace.md),
                child: TafsirContent(
                  surahNumber: widget.ayah.surah.number,
                  ayahNumber: widget.ayah.numberInSurah,
                  initialProviderId: 5,
                  isDark: widget.isDark,
                ),
              ),
            ),
          _buildCardFooter(visible),
        ],
      ),
    );
  }

  Widget _buildCardHeader(bool isArabic) {
    return Padding(
      padding: const EdgeInsets.all(FurqanSpace.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [FurqanColors.emeraldBright, FurqanColors.emerald],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                widget.ayah.surah.number.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: FurqanSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic
                      ? widget.ayah.surah.name
                      : widget.ayah.surah.englishName,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  'search_ayah_number'.tr(
                    namedArgs: {'number': widget.ayah.numberInSurah.toString()},
                  ),
                  style: TextStyle(
                    fontSize: FurqanType.caption,
                    color: widget.isDark ? Colors.white60 : Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          _buildPlayButton(),
        ],
      ),
    );
  }

  Widget _buildPlayButton() {
    return GestureDetector(
      onTap: _togglePlayPause,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: _isPlaying
              ? const Color(0xFFEF4444)
              : FurqanColors.emeraldBright.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: FurqanColors.emeraldBright,
                  ),
                )
              : Icon(
                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: _isPlaying ? Colors.white : FurqanColors.emeraldBright,
                  size: 24,
                ),
        ),
      ),
    );
  }

  Widget _buildCardBody(bool visible) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(FurqanSpace.lg),
        decoration: BoxDecoration(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.03)
              : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
        ),
        child: Column(
          children: [
            _buildHighlightedText(
              widget.ayah.text,
              TextStyle(
                fontFamily: 'UthmanicHafs1',
                fontSize: 22,
                height: 1.8,
                color: widget.isDark ? Colors.white : Colors.black87,
              ),
            ),
            if (visible) _buildTransliterationText(),
          ],
        ),
      ),
    );
  }

  Widget _buildCardFooter(bool visible) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          TextButton.icon(
            onPressed: () {
              setState(() {
                _openedTafsir = true;
                _showMore = !_showMore;
              });
            },
            icon: Icon(
              _showMore ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 20,
            ),
            label: Text(
              _showMore ? 'search_show_less'.tr() : 'search_show_tafsir'.tr(),
              style: const TextStyle(fontFamily: FurqanType.arabicFamily),
            ),
            style: TextButton.styleFrom(
              foregroundColor: FurqanColors.emeraldBright,
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: FurqanType.label,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () =>
                context.read<Prefs>().saveShowTransliteration(!visible),
            icon: Icon(
              visible ? Icons.subtitles_off_rounded : Icons.subtitles_rounded,
              size: 20,
            ),
            label: Text(
              visible
                  ? 'search_hide_transliteration'.tr()
                  : 'search_show_transliteration'.tr(),
              style: const TextStyle(fontFamily: FurqanType.arabicFamily),
            ),
            style: TextButton.styleFrom(
              foregroundColor: FurqanColors.emeraldBright,
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: FurqanType.label,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransliterationText() {
    if (_transliterationLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 8.0),
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: FurqanColors.emeraldBright,
            ),
          ),
        ),
      );
    }

    if (_transliteration == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(height: 1, color: Colors.black12),
          const SizedBox(height: FurqanSpace.md),
          Text(
            _transliteration!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              fontStyle: FontStyle.italic,
              fontFamily: 'Outfit',
              color: widget.isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
