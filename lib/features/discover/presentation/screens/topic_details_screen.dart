import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/core/quran/surah_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'dart:ui' as ui;
import 'package:furqan/features/discover/domain/entities/topic_entity.dart';
import 'package:furqan/features/reading/domain/repo/reading_repo.dart';
import 'package:furqan/features/reading/presentation/screens/mode_selection.dart';
import 'package:furqan/core/services/global_audio_manager.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/features/search/presentation/widgets/search_result_card.dart';
import 'package:furqan/features/search/domain/search_response.dart';

class TopicDetailsScreen extends StatefulWidget {
  final TopicEntity topic;
  const TopicDetailsScreen({super.key, required this.topic});

  @override
  State<TopicDetailsScreen> createState() => _TopicDetailsScreenState();
}

class _TopicDetailsScreenState extends State<TopicDetailsScreen> {
  // Cache ayah data from ReadingRepository keyed by "surah:ayah"
  final Map<String, VerseText> _ayahCache = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAllAyahs();
  }

  Future<void> _loadAllAyahs() async {
    try {
      final reading = context.read<ReadingRepository>();

      // Load each ayah directly from ReadingRepository
      for (final ayahRef in widget.topic.ayahs) {
        final parts = ayahRef.split(':');
        final surahNo = int.parse(parts[0]);
        final ayahNo = int.parse(parts[1]);

        final ayah = await reading.getAyah(surahNo, ayahNo);
        if (ayah != null) {
          _ayahCache[ayahRef] = ayah;
        }
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final topicName = (isArabic && widget.topic.arabicName != null)
        ? widget.topic.arabicName!
        : widget.topic.name;
    // Reverse ayahs list to match website order (later surahs first)
    final reversedAyahs = widget.topic.ayahs.reversed.toList();

    return Stack(
      children: [
        const AnimatedBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              topicName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: isArabic ? FurqanType.arabicFamily : null,
                fontSize: responsive.fontSize(20),
                color: isDark ? Colors.white : FurqanColors.night,
              ),
            ),
            centerTitle: false,
            leading: const AppBackButton(),
          ),
          body: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: FurqanColors.emeraldBright),
                )
              : _error != null
              ? Center(child: Text(_error!))
              : CustomScrollView(
                  slivers: [
                    // Topic Header (Optional description - only in English as descriptions are not translated)
                    if (!isArabic &&
                        widget.topic.description != null &&
                        widget.topic.description!.isNotEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            responsive.sp(24),
                            0,
                            responsive.sp(24),
                            responsive.sp(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.topic.description!.replaceAll(
                                  RegExp(r'<[^>]*>'),
                                  '',
                                ),
                                style: TextStyle(
                                  fontSize: responsive.fontSize(16),
                                  height: 1.6,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black87,
                                  fontFamily: isArabic
                                      ? FurqanType.arabicFamily
                                      : null,
                                ),
                                textDirection: ui.TextDirection.ltr,
                              ),
                              SizedBox(height: responsive.sp(16)),
                              Divider(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : Colors.black.withValues(alpha: 0.05),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Ayahs List (reversed to match website order)
                    SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final ayahRef = reversedAyahs[index];
                        final parts = ayahRef.split(':');
                        final surahNo = int.parse(parts[0]);
                        final ayahNo = int.parse(parts[1]);
                        final ayahData = _ayahCache[ayahRef];

                        if (ayahData == null) return const SizedBox.shrink();

                        // Build SearchSurah from VerseText data
                        final searchSurah = SearchSurah(
                          number: surahNo,
                          name: ayahData.surahNameArabic,
                          englishName: getSurahNameEnglish(surahNo),
                          englishNameTranslation: '',
                          revelationType: '',
                          numberOfAyahs: 0,
                        );

                        final searchAyah = SearchAyah(
                          number: ayahNo,
                          text: ayahData.ayahText,
                          surah: searchSurah,
                          numberInSurah: ayahNo,
                          juz: 0,
                          manzil: 0,
                          page: 0,
                          ruku: 0,
                          hizbQuarter: 0,
                          sajda: false,
                        );

                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.sp(16),
                            vertical: responsive.sp(4),
                          ),
                          child: SearchResultCard(
                            ayah: searchAyah,
                            isDark: isDark,
                            onTap: () {
                              GlobalAudioManager().stopAll();
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute(
                                  builder: (_) => ModeSelectionScreen(
                                    surahNumber: surahNo,
                                    surahName:
                                        context.locale.languageCode == 'ar'
                                        ? ayahData.surahNameArabic
                                        : getSurahNameEnglish(surahNo),
                                    // initialAyahNumber is now 1-indexed
                                    initialAyahNumber: ayahNo,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      }, childCount: widget.topic.ayahs.length),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 100)),
                  ],
                ),
        ),
      ],
    );
  }
}
