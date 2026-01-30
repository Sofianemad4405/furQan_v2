import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/entities/surah_entity.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/discover/domain/entities/topic_entity.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/features/reading/presentation/screens/mushaf_text_view_screen.dart';
import 'package:furqan/features/reading/presentation/screens/reading_session.dart';

class TopicDetailsScreen extends StatefulWidget {
  final TopicEntity topic;
  const TopicDetailsScreen({super.key, required this.topic});

  @override
  State<TopicDetailsScreen> createState() => _TopicDetailsScreenState();
}

class _TopicDetailsScreenState extends State<TopicDetailsScreen> {
  final Map<int, SurahEntity> _surahCache = {};
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAllSurahs();
  }

  Future<void> _loadAllSurahs() async {
    try {
      final Set<int> surahNumbers = widget.topic.ayahs
          .map((e) => int.parse(e.split(':').first))
          .toSet();

      final readingRepo = sl<ReadingRepo>();
      for (final surahNo in surahNumbers) {
        final surah = await readingRepo.getSurahWithAudioAndTranslation(
          surahNo,
        );
        _surahCache[surahNo] = surah;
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'discover_topic_details'.tr(),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF10B981)),
            )
          : _error != null
          ? Center(child: Text(_error!))
          : CustomScrollView(
              slivers: [
                // Topic Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(responsive.sp(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.topic.name,
                          style: TextStyle(
                            fontSize: responsive.fontSize(32),
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Amiri',
                            color: const Color(0xFF10B981),
                          ),
                        ),
                        if (widget.topic.arabicName != null) ...[
                          SizedBox(height: responsive.sp(8)),
                          Text(
                            widget.topic.arabicName!,
                            style: TextStyle(
                              fontSize: responsive.fontSize(24),
                              fontFamily: 'Amiri',
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ],
                        if (widget.topic.description != null &&
                            widget.topic.description!.isNotEmpty) ...[
                          SizedBox(height: responsive.sp(20)),
                          Text(
                            // Description might contain HTML tags as seen in DB
                            widget.topic.description!.replaceAll(
                              RegExp(r'<[^>]*>'),
                              '',
                            ),
                            style: TextStyle(
                              fontSize: responsive.fontSize(16),
                              height: 1.6,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ],
                        SizedBox(height: responsive.sp(32)),
                        Divider(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.1)
                              : Colors.black.withValues(alpha: 0.05),
                        ),
                      ],
                    ),
                  ),
                ),
                // Ayahs List
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final ayahRef = widget.topic.ayahs[index];
                    final parts = ayahRef.split(':');
                    final surahNo = int.parse(parts[0]);
                    final ayahNo = int.parse(parts[1]);
                    final surah = _surahCache[surahNo];

                    if (surah == null) return const SizedBox.shrink();

                    // Safeguard against empty or null ayah lists
                    String arabicText = '...';
                    String translationText = '...';

                    if (surah.arabic1 != null &&
                        surah.arabic1!.length >= ayahNo) {
                      arabicText = surah.arabic1![ayahNo - 1];
                    }

                    if (surah.english != null &&
                        surah.english!.length >= ayahNo) {
                      translationText = surah.english![ayahNo - 1];
                    }

                    return _AyahDiscoveryCard(
                      surah: surah,
                      ayahNo: ayahNo,
                      arabicText: arabicText,
                      translationText: translationText,
                      isDark: isDark,
                      responsive: responsive,
                    );
                  }, childCount: widget.topic.ayahs.length),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
    );
  }
}

class _AyahDiscoveryCard extends StatelessWidget {
  final SurahEntity surah;
  final int ayahNo;
  final String arabicText;
  final String translationText;
  final bool isDark;
  final Responsive responsive;

  const _AyahDiscoveryCard({
    required this.surah,
    required this.ayahNo,
    required this.arabicText,
    required this.translationText,
    required this.isDark,
    required this.responsive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: responsive.sp(16),
        vertical: responsive.sp(8),
      ),
      padding: EdgeInsets.all(responsive.sp(20)),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
        borderRadius: BorderRadius.circular(responsive.radius(20)),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${surah.surahName} ($ayahNo)',
                style: TextStyle(
                  fontSize: responsive.fontSize(14),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF10B981),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.menu_book_rounded, size: 20),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (context) => ReadingSessionScreen(
                            surahIndex: surah.surahNo,
                            initialAyahIndex: ayahNo - 1,
                          ),
                        ),
                      );
                    },
                    tooltip: 'Read Mode',
                  ),
                  IconButton(
                    icon: const Icon(Icons.auto_stories_rounded, size: 20),
                    onPressed: () {
                      Navigator.of(context, rootNavigator: true).push(
                        MaterialPageRoute(
                          builder: (context) => MushafTextViewScreen(
                            initialSurahNumber: surah.surahNo,
                            initialAyahNumber: ayahNo,
                          ),
                        ),
                      );
                    },
                    tooltip: 'Mushaf Mode',
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: responsive.sp(12)),
          Text(
            arabicText,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: responsive.fontSize(22),
              fontFamily: 'Amiri',
              height: 1.8,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          SizedBox(height: responsive.sp(16)),
          Text(
            translationText,
            style: TextStyle(
              fontSize: responsive.fontSize(15),
              height: 1.5,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
