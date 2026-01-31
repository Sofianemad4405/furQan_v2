import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/features/tafsir/presentation/entities/tafsir_provider_entity.dart';

/// Expandable Tafsir Provider Card
class TafsirProviderCard extends StatefulWidget {
  final TafsirProviderEntity provider;
  final int surahNo;
  final int ayahNo;
  final bool isDark;
  final ReadingRepo readingRepo;

  const TafsirProviderCard({
    super.key,
    required this.provider,
    required this.surahNo,
    required this.ayahNo,
    required this.isDark,
    required this.readingRepo,
  });

  @override
  State<TafsirProviderCard> createState() => _TafsirProviderCardState();
}

class _TafsirProviderCardState extends State<TafsirProviderCard> {
  bool _isExpanded = false;
  VerseTafsirEntity? _tafsir;
  bool _isLoading = false;
  String? _error;

  Future<void> _loadTafsir() async {
    if (_tafsir != null || _isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final tafsir = await widget.readingRepo.getVerseTafsir(
        widget.provider.id,
        widget.surahNo,
        widget.ayahNo,
      );
      setState(() {
        _tafsir = tafsir;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isExpanded = !_isExpanded;
        });
        if (_isExpanded) {
          _loadTafsir();
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isExpanded
                ? const Color(0xFFD4AF37).withValues(alpha: 0.4)
                : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            // Provider Header (tappable)
            GestureDetector(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
                if (_isExpanded) {
                  _loadTafsir();
                }
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: Color(0xFF10B981),
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            (context.locale.languageCode == 'en' &&
                                    widget.provider.nameEn != null)
                                ? widget.provider.nameEn!
                                : widget.provider.name ?? 'Tafsir',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: widget.isDark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          Text(
                            widget.provider.language ?? '',
                            style: TextStyle(
                              fontSize: 11,
                              color: widget.isDark
                                  ? Colors.white54
                                  : Colors.black45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: widget.isDark ? Colors.white38 : Colors.black38,
                    ),
                  ],
                ),
              ),
            ),

            // Expandable Content
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: _isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox.shrink(),
              secondChild: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: _isLoading
                    ? const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFD4AF37),
                              ),
                            ),
                          ),
                        ),
                      )
                    : _error != null
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'Error loading tafsir',
                          style: TextStyle(
                            color: widget.isDark
                                ? Colors.white54
                                : Colors.black45,
                          ),
                        ),
                      )
                    : _tafsir != null
                    ? Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: widget.isDark
                              ? Colors.black.withValues(alpha: 0.2)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(
                              0xFFD4AF37,
                            ).withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          _tafsir!.text,
                          style: TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 16,
                            height: 1.8,
                            color: widget.isDark
                                ? Colors.white
                                : Colors.black87,
                          ),
                          textDirection: TextDirection.rtl,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
