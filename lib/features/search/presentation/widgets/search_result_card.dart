import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:furqan/features/search/data/models/search_response.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/features/tafsir/domain/entities/tafsir_provider_entity.dart';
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
  bool _showMore = false; // Toggle for showing tafsir

  // Tafsir state
  bool _tafsirLoading = false;
  VerseTafsirEntity? _tafsir;
  String? _tafsirError;
  int _selectedTafsirId = 5; // Default: At-Tafsir al-Muyassar (Updated ID)
  List<TafsirProviderEntity> _tafsirProviders = [];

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
    _loadTafsirProviders();
    _loadTransliteration();
  }

  Future<void> _loadTransliteration() async {
    setState(() => _transliterationLoading = true);
    try {
      final transliteration = await context.read<VerseResources>().getTransliteration(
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

  Future<void> _loadTafsirProviders() async {
    try {
      final repository = context.read<VerseResources>();
      final providers = await repository.getTafsirProviders();
      if (mounted) {
        setState(() {
          _tafsirProviders = providers;
          // Ensure selected ID is valid among available providers
          if (_tafsirProviders.isNotEmpty &&
              !_tafsirProviders.any((p) => p.id == _selectedTafsirId)) {
            // Default to the first available provider or Muyassar if found
            final defaultTafsir = _tafsirProviders.any((p) => p.id == 5)
                ? 5
                : _tafsirProviders.first.id;
            _selectedTafsirId = defaultTafsir;
          }
        });
      }
    } catch (e) {
      logger.log('❌ Error loading tafsir providers: $e');
    }
  }

  Future<void> _togglePlayPause() async {
    if (_isPlaying) {
      await _player.pause();
      setState(() => _isPlaying = false);
    } else {
      setState(() => _isLoading = true);
      try {
        // Stop other audio sources (fire-and-forget)
        GlobalAudioManager().stopAllExcept('search_${widget.ayah.number}');

        final repository = context.read<VerseResources>();
        final surahIndex = widget.ayah.surah.number;
        final verseAudioMap = await repository.getVerseAudio(
          surahIndex,
          widget.ayah.numberInSurah,
        );

        if (verseAudioMap.isNotEmpty) {
          final verseAudio = verseAudioMap.values.first;
          await _player.setUrl(verseAudio.url);
          _player.play();

          setState(() {
            _isPlaying = true;
            _isLoading = false;
          });

          _player.playerStateStream.listen((state) {
            if (state.processingState == ProcessingState.completed) {
              if (mounted) {
                setState(() => _isPlaying = false);
              }
            }
          });
        } else {
          throw Exception('No audio found');
        }
      } catch (e) {
        logger.log('❌ Audio error: $e');
        setState(() {
          _isLoading = false;
          _isPlaying = false;
        });
        if (mounted) {
          SnackBarHelper.showSnackBarOnce(
            context,
            'errors_audio_play'.tr(),
            backgroundColor: Colors.red,
          );
        }
      }
    }
  }

  Future<void> _loadTafsir() async {
    if (_tafsirLoading) return;

    setState(() {
      _tafsirLoading = true;
      _tafsirError = null;
    });

    try {
      final repository = context.read<VerseResources>();
      final tafsir = await repository.getVerseTafsir(
        _selectedTafsirId,
        widget.ayah.surah.number,
        widget.ayah.numberInSurah,
      );

      if (mounted) {
        setState(() {
          _tafsir = tafsir;
          _tafsirLoading = false;
        });
      }
    } catch (e) {
      logger.log('❌ Error loading tafsir: $e');
      if (mounted) {
        setState(() {
          _tafsirError = 'errors_tafsir_load'.tr();
          _tafsirLoading = false;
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
            backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.3),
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
    return _buildFullCard();
  }

  Widget _buildCompactCard() {
    final isArabic = context.locale.languageCode == 'ar';
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFF10B981).withValues(alpha: 0.1),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  widget.ayah.surah.number.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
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
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: widget.isDark ? Colors.white : Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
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

  Widget _buildFullCard() {
    final isArabic = context.locale.languageCode == 'ar';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.05)
              : const Color(0xFF10B981).withValues(alpha: 0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCardHeader(isArabic),
          _buildCardBody(),
          if (_showMore) _buildTafsirSection(isArabic),
          _buildCardFooter(isArabic),
        ],
      ),
    );
  }

  Widget _buildCardHeader(bool isArabic) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF059669)],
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
          const SizedBox(width: 12),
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
                    fontSize: 12,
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
              : const Color(0xFF10B981).withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF10B981),
                  ),
                )
              : Icon(
                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: _isPlaying ? Colors.white : const Color(0xFF10B981),
                  size: 24,
                ),
        ),
      ),
    );
  }

  Widget _buildCardBody() {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.03)
              : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(16),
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
            _buildTransliterationText(),
          ],
        ),
      ),
    );
  }

  Widget _buildTafsirSection(bool isArabic) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF10B981).withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'tafsir'.tr(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF10B981),
                ),
              ),
              _buildTafsirSelector(),
            ],
          ),
          const Divider(height: 24),
          if (_tafsirLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF10B981),
                ),
              ),
            )
          else if (_tafsirError != null)
            Text(
              _tafsirError!,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            )
          else if (_tafsir != null && _tafsir!.text.isNotEmpty)
            Builder(
              builder: (context) {
                // Check if the current selected tafsir is English to set LTR
                final isEnglishTafsir = _tafsirProviders.any(
                  (p) => p.id == _selectedTafsirId && p.language == 'en',
                );

                return Text(
                  _tafsir!.text,
                  textAlign: isEnglishTafsir ? TextAlign.left : TextAlign.right,
                  textDirection: isEnglishTafsir
                      ? ui.TextDirection.ltr
                      : ui.TextDirection.rtl,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: widget.isDark ? Colors.white70 : Colors.black87,
                  ),
                );
              },
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                'reading_no_tafsir_for_ayah'.tr(),
                style: TextStyle(
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                  color: widget.isDark ? Colors.white38 : Colors.grey,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTafsirSelector() {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _selectedTafsirId,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 16,
            color: Color(0xFF10B981),
          ),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            fontFamily: "IBM Plex Sans Arabic",
            color: Color(0xFF10B981),
          ),
          items: _tafsirProviders.map((p) {
            return DropdownMenuItem<int>(
              value: p.id,
              child: Text(p.name ?? 'Unknown'),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) {
              setState(() {
                _selectedTafsirId = val;
                _tafsir = null;
              });
              _loadTafsir();
            }
          },
        ),
      ),
    );
  }

  Widget _buildCardFooter(bool isArabic) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          TextButton.icon(
            onPressed: () {
              setState(() => _showMore = !_showMore);
              if (_showMore && _tafsir == null) {
                _loadTafsir();
              }
            },
            icon: Icon(
              _showMore ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 20,
            ),
            label: Text(
              _showMore ? 'search_show_less'.tr() : 'search_show_tafsir'.tr(),
              style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
            ),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF10B981),
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          TextButton.icon(
            onPressed: () async {
              final newShow = !context.read<Prefs>().showTransliteration;
              await context.read<Prefs>().saveShowTransliteration(newShow);
              if (mounted) {
                setState(() {});
              }
            },
            icon: Icon(
              context.read<Prefs>().showTransliteration
                  ? Icons.subtitles_off_rounded
                  : Icons.subtitles_rounded,
              size: 20,
            ),
            label: Text(
              context.read<Prefs>().showTransliteration
                  ? 'search_hide_transliteration'.tr()
                  : 'search_show_transliteration'.tr(),
              style: const TextStyle(fontFamily: "IBM Plex Sans Arabic"),
            ),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF10B981),
              textStyle: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransliterationText() {
    if (!context.read<Prefs>().showTransliteration) return const SizedBox.shrink();

    if (_transliterationLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 8.0),
        child: Center(
          child: SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFF10B981),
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
          const SizedBox(height: 12),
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
