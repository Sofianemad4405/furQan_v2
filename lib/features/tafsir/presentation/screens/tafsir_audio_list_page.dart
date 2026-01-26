import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:gap/gap.dart';
import '../../domain/models/tafsir_models.dart';
import 'tafsir_listen_page.dart';

class TafsirAudioListPage extends StatelessWidget {
  final GroupedSurahTafsir groupedSurah;

  const TafsirAudioListPage({super.key, required this.groupedSurah});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          CustomScrollView(
            slivers: [
              SliverAppBar(
                backgroundColor: Colors.transparent,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    backgroundColor: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.white.withValues(alpha: 0.8),
                    child: BackButton(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ),
                expandedHeight: 140,
                pinned: true,
                stretch: true,
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  expandedTitleScale: 1.5,
                  titlePadding: const EdgeInsets.only(bottom: 16),
                  title: Text(
                    isArabic
                        ? groupedSurah.suraNameArabic
                        : groupedSurah.suraName,
                    style: TextStyle(
                      fontFamily: isArabic ? 'Amiri' : null,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                      fontSize: 18, // Scales up
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          isDark
                              ? Colors.black.withValues(alpha: 0.7)
                              : Colors.white.withValues(alpha: 0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Text(
                        'tafsir_audio_list'.tr(),
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.white54 : Colors.black54,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Gap(16),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final audio = groupedSurah.audios[index];
                    return _buildAudioTile(context, audio, isDark, index + 1);
                  }, childCount: groupedSurah.audios.length),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAudioTile(
    BuildContext context,
    TafsirAudio audio,
    bool isDark,
    int index,
  ) {
    final title = _localizeAudioTitle(context, audio.name);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TafsirListenPage(
              audio: audio,
              surahName: groupedSurah.suraName,
              surahNameArabic: groupedSurah.suraNameArabic,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFF059669).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  index.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF059669),
                  ),
                ),
              ),
            ),
            const Gap(16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF059669).withValues(alpha: 0.1),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Color(0xFF059669),
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _localizeAudioTitle(BuildContext context, String arabicTitle) {
    if (context.locale.languageCode == 'ar') return arabicTitle;

    // "سورة ... كاملة" -> "Complete Surah"
    if (arabicTitle.contains('كاملة')) {
      return "Complete Surah";
    }

    // "سورة ... الايات من X الى Y" -> "Verses X - Y"
    final rangeRegex = RegExp(r'(\d+)\s+الى\s+(\d+)');
    final match = rangeRegex.firstMatch(arabicTitle);
    if (match != null) {
      return "Verses ${match.group(1)} - ${match.group(2)}";
    }

    // Fallback?
    // "سورة البقرة" in arabicTitle -> groupedSurah.suraName (English)
    // But arabicTitle has "الايات..." too.
    // If I couldn't parse range or "Complete", I return original.
    return arabicTitle;
  }
}
