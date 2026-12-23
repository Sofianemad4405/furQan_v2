import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/core/quran/quran_data_service.dart'
    as local_quran;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/warsh_ayah.dart';
import '../../domain/repo/verse_resources.dart';

/// Mushaf reader for Riwayat Warsh 'an Nafi' backed by [VerseResources]
/// with local per-surah caching for offline re-reads.
class WarshReaderScreen extends StatefulWidget {
  final int initialSurahNumber;

  const WarshReaderScreen({super.key, required this.initialSurahNumber});

  @override
  State<WarshReaderScreen> createState() => _WarshReaderScreenState();
}

class _WarshReaderScreenState extends State<WarshReaderScreen> {
  late int _surahNumber;
  double _fontSize = 26.0;
  Future<List<WarshAyah>>? _future;

  @override
  void initState() {
    super.initState();
    _surahNumber = widget.initialSurahNumber.clamp(1, 114);
    _load();
  }

  void _load() {
    setState(() {
      _future = context.read<VerseResources>().loadWarshSurah(_surahNumber);
    });
  }

  void _goToSurah(int next) {
    if (next < 1 || next > 114) return;
    _surahNumber = next;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    final surahName = isArabic
        ? local_quran.getSurahNameArabic(_surahNumber)
        : local_quran.getSurahNameEnglish(_surahNumber);

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0B1220)
          : const Color(0xFFFDF8EE),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  AppBackButton(
                    contained: true,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: FurqanSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          surahName,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? Colors.white
                                : FurqanColors.night,
                          ),
                        ),
                        Text(
                          isArabic
                              ? 'رواية ورش عن نافع'
                              : 'Riwayat Warsh \'an Nafi\'',
                          style: const TextStyle(
                            fontSize: FurqanType.caption,
                            fontWeight: FontWeight.w600,
                            color: FurqanColors.emerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isArabic ? 'تصغير الخط' : 'Decrease font size',
                    onPressed: _fontSize > 18
                        ? () => setState(() => _fontSize -= 2)
                        : null,
                    icon: const Icon(Icons.text_decrease_rounded, size: 20),
                  ),
                  IconButton(
                    tooltip: isArabic ? 'تكبير الخط' : 'Increase font size',
                    onPressed: _fontSize < 38
                        ? () => setState(() => _fontSize += 2)
                        : null,
                    icon: const Icon(Icons.text_increase_rounded, size: 20),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<WarshAyah>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: FurqanColors.emerald,
                      ),
                    );
                  }
                  if (snapshot.hasError ||
                      snapshot.data == null ||
                      snapshot.data!.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(FurqanSpace.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              size: 48,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: FurqanSpace.md),
                            Text(
                              isArabic
                                  ? 'تعذّر تحميل نص سورة $surahName برواية ورش. تحقق من الاتصال بالإنترنت ثم أعد المحاولة.'
                                  : 'Could not load Warsh text for $surahName. Check your connection and retry.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isDark ? Colors.white70 : Colors.black54,
                              ),
                            ),
                            const SizedBox(height: FurqanSpace.lg),
                            ElevatedButton(
                              onPressed: _load,
                              child: Text(isArabic ? 'إعادة المحاولة' : 'Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final ayahs = snapshot.data!;
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    itemCount: ayahs.length,
                    separatorBuilder: (_, __) => Divider(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.06)
                          : Colors.black.withValues(alpha: 0.06),
                    ),
                    itemBuilder: (context, index) {
                      final ayah = ayahs[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          '${ayah.text.trim()} ﴿${ayah.numberInSurah}﴾',
                          textAlign: TextAlign.right,
                          textDirection: ui.TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: 'AmiriQuran',
                            fontSize: _fontSize,
                            height: 2.0,
                            color: isDark
                                ? Colors.white
                                : FurqanColors.nightRaised,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.03),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _surahNumber > 1
                        ? () => _goToSurah(_surahNumber - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    label: Text(isArabic ? 'السورة السابقة' : 'Previous'),
                  ),
                  Text(
                    '$_surahNumber / 114',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _surahNumber < 114
                        ? () => _goToSurah(_surahNumber + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    label: Text(isArabic ? 'السورة التالية' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
