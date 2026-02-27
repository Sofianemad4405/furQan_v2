import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/tafsir_book.dart';
import '../../data/repositories/tafsir_repository_impl.dart';
import '../../data/data_sources/tafsir_remote_data_source.dart';
import '../../data/data_sources/tafsir_local_data_source.dart';

import '../../../../core/di/get_it_service.dart';
import '../../../reading/domain/repo/use_cases/get_surah_use_case.dart';
import '../../../reading/domain/entities/surah_meta.dart';
import '../../../reading/domain/entities/verse.dart';

class TafsirDetailScreen extends StatefulWidget {
  final TafsirBook book;
  final int surahNumber;
  final SurahMeta surahMeta;

  const TafsirDetailScreen({
    super.key,
    required this.book,
    required this.surahNumber,
    required this.surahMeta,
  });

  @override
  State<TafsirDetailScreen> createState() => _TafsirDetailScreenState();
}

class _TafsirDetailScreenState extends State<TafsirDetailScreen> {
  late Future<Map<String, dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = _loadData();
  }

  Future<Map<String, dynamic>> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final localDataSource = TafsirLocalDataSource(prefs);
    final remoteDataSource = TafsirRemoteDataSource();
    final repository = TafsirRepositoryImpl(remoteDataSource, localDataSource);

    // Fetch Tafsir JSON
    final tafsirList = await repository.getTafsirForSurah(
      widget.book.id,
      widget.surahNumber,
    );

    // Fetch Actual Quran Text
    final getSurahUseCase = sl<GetSurahUseCase>();
    final quranSurah = await getSurahUseCase(
      widget.surahNumber.toString().padLeft(3, '0'),
    );

    return {'tafsir': tafsirList, 'quran': quranSurah.verses};
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final localeIsAr = context.locale.languageCode == 'ar';
    final surahTitle = localeIsAr
        ? widget.surahMeta.titleAr
        : widget.surahMeta.title;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0F172A)
          : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(
          '$surahTitle - ${widget.book.titleKey != null ? widget.book.titleKey!.tr() : widget.book.title}',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            fontFamily: "IBM Plex Sans Arabic",
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.teal),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Text(
                  "${'tafsir_detail_loading_error'.tr()}\n${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!['tafsir'].isEmpty) {
            return Center(child: Text('tafsir_detail_empty'.tr()));
          }

          final list = snapshot.data!['tafsir'] as List<dynamic>;
          final verses = snapshot.data!['quran'] as List<Verse>;

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              final ayahMatchStr =
                  item['aya'] ?? item['ayah'] ?? item['verse'] ?? (index + 1);
              final ayahMatch = ayahMatchStr is String
                  ? int.tryParse(ayahMatchStr) ?? 0
                  : ayahMatchStr as int;

              String text = item['text'] ?? '';
              if (text.isEmpty && item is Map && item.containsKey('value')) {
                text = item['value'].toString();
              }

              // Remove HTML tags safety
              text = text.replaceAll(
                RegExp(r'<br\s*/?>', caseSensitive: false),
                '\n',
              );
              text = text.replaceAll(
                RegExp(r'<p>', caseSensitive: false),
                '\n',
              );
              text = text.replaceAll(
                RegExp(r'<[^>]*>', multiLine: true),
                '',
              ); // Strip remaining tags like <b>
              text = text.trim();

              if (text.isEmpty) return const SizedBox.shrink();

              // Safe verse matching
              final actualVerse = verses.firstWhere(
                (v) => v.verseNumber == ayahMatch,
                orElse: () => Verse(
                  verseNumber: ayahMatch,
                  text: '',
                  translation: '',
                  isLiked: false,
                ),
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: _ExpandableAyahCard(
                  ayahNumber: ayahMatch,
                  ayahText: actualVerse.text,
                  tafsirText: text,
                  isDark: isDark,
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ExpandableAyahCard extends StatefulWidget {
  final int ayahNumber;
  final String ayahText;
  final String tafsirText;
  final bool isDark;

  const _ExpandableAyahCard({
    required this.ayahNumber,
    required this.ayahText,
    required this.tafsirText,
    required this.isDark,
  });

  @override
  State<_ExpandableAyahCard> createState() => _ExpandableAyahCardState();
}

class _ExpandableAyahCardState extends State<_ExpandableAyahCard> {
  bool _isExpanded = false;

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.isDark ? Colors.white12 : Colors.black12,
        ),
        boxShadow: widget.isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _toggleExpanded,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ayah Number Badge
                  Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: widget.isDark
                            ? Colors.teal.shade900.withValues(alpha: 0.5)
                            : Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'tafsir_ayah_number'.tr(args: ['${widget.ayahNumber}']),
                        style: TextStyle(
                          color: widget.isDark
                              ? Colors.teal.shade300
                              : Colors.teal.shade800,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),

                  // Arabic Ayah
                  if (widget.ayahText.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      '${widget.ayahText} ﴿${widget.ayahNumber}﴾',
                      style: TextStyle(
                        height: 1.8,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: widget.isDark
                            ? Colors.amber.shade200
                            : Colors.green.shade800,
                        fontFamily: 'amiri',
                      ),
                      textAlign: TextAlign.justify,
                      textDirection: ui.TextDirection.rtl,
                    ),
                  ],

                  // Animated Tafsir Dropdown Area
                  AnimatedCrossFade(
                    firstChild: const SizedBox(
                      height: 0,
                      width: double.infinity,
                    ),
                    secondChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: Divider(
                            color: widget.isDark
                                ? Colors.white24
                                : Colors.black12,
                            thickness: 1,
                          ),
                        ),
                        Text(
                          widget.tafsirText,
                          style: TextStyle(
                            height: 1.8,
                            fontSize: 18,
                            fontWeight: FontWeight.w400,
                            color: widget.isDark
                                ? Colors.white.withValues(alpha: 0.9)
                                : Colors.black87,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                          textAlign: TextAlign.justify,
                          textDirection: ui.TextDirection.rtl,
                        ),
                      ],
                    ),
                    crossFadeState: _isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                    sizeCurve: Curves.easeInOut,
                  ),

                  // Little chevron indicator at bottom
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: widget.isDark ? Colors.white30 : Colors.black26,
                      size: 20,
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
}
