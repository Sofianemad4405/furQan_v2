import 'package:furqan/core/design/furqan_tokens.dart';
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, isDark),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    itemCount: groupedSurah.audios.length,
                    itemBuilder: (context, index) {
                      final audio = groupedSurah.audios[index];
                      return _buildAudioTile(context, audio, isDark, index + 1);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const Gap(FurqanSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  groupedSurah.suraNameArabic,
                  style: const TextStyle(
                    fontFamily: 'Amiri',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: FurqanColors.emerald,
                  ),
                ),
                Text(
                  'tafsir_audio_list'.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white54 : Colors.black54,
                  ),
                ),
              ],
            ),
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
    return GestureDetector(
      onTap: () {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => TafsirListenPage(
              audio: audio,
              surahName: groupedSurah.suraName,
              surahNameArabic: groupedSurah.suraNameArabic,
            ),
          ),
          (route) => route.isFirst,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(FurqanSpace.lg),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: FurqanColors.emerald.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(FurqanRadius.md),
              ),
              child: Center(
                child: Text(
                  index.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: FurqanColors.emerald,
                  ),
                ),
              ),
            ),
            const Gap(FurqanSpace.lg),
            Expanded(
              child: Text(
                audio.name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ),
            const Icon(
              Icons.play_circle_fill_rounded,
              color: FurqanColors.emerald,
              size: 32,
            ),
          ],
        ),
      ),
    );
  }
}
