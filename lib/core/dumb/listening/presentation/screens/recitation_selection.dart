import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/dumb/listening/domain/entities/reciter.dart';
import 'package:furqan/core/dumb/listening/presentation/screens/listening_session.dart';
import 'package:furqan/core/dumb/listening/presentation/screens/reciter_selection.dart';
import 'package:google_fonts/google_fonts.dart';

class RecitationSelectionPage extends StatelessWidget {
  final Reciter reciter;
  final int currentSurahNumber;
  final String surahName;
  final String surahNameArabic;
  final String revelationPlace;
  final int totalAyahs;
  final bool isDark;

  const RecitationSelectionPage({
    super.key,
    required this.reciter,
    required this.currentSurahNumber,
    required this.surahName,
    required this.surahNameArabic,
    required this.revelationPlace,
    required this.totalAyahs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';

    final bgColor = isDark ? const Color(0xFF020617) : const Color(0xFFF8FAFC);
    final cardColor = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final borderColor = isDark ? Colors.white10 : Colors.grey.shade200;

    final displayName = reciter.getLocalizedName(context.locale.languageCode);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isArabic ? "اختر القراءة" : "Select Recitation",
          style: GoogleFonts.inter(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Selected Reciter Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF10B981).withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      reciter.letter,
                      style: GoogleFonts.amiri(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReciterSelectionPage(
                                  currentSurahNumber: currentSurahNumber,
                                  surahName: surahName,
                                  surahNameArabic: surahNameArabic,
                                  revelationPlace: revelationPlace,
                                  totalAyahs: totalAyahs,
                                  isDark: isDark,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            isArabic ? "تغيير القارئ" : "Change Reciter",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF10B981),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
            Text(
              isArabic ? "القراءات المتاحة" : "AVAILABLE RECITATIONS",
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: subTextColor,
              ),
            ),
            const SizedBox(height: 12),

            // Recitations List
            Expanded(
              child: ListView.separated(
                itemCount: reciter.moshafList.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final moshaf = reciter.moshafList[index];
                  final isAvailable = moshaf.isSurahAvailable(
                    currentSurahNumber,
                  );

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isAvailable
                          ? () {
                              // Navigate to ListeningSessionScreen with selected reciter and moshaf
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ListeningSessionScreen(
                                    surahNumber: currentSurahNumber,
                                    surahName: surahName,
                                    surahNameArabic: surahNameArabic,
                                    revelationPlace: revelationPlace,
                                    totalAyahs: totalAyahs,
                                    initialReciter: reciter,
                                    initialMoshaf: moshaf,
                                  ),
                                ),
                              );
                            }
                          : null,
                      borderRadius: BorderRadius.circular(16),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? cardColor
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.02)
                                    : Colors.grey.shade100),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isAvailable
                                ? borderColor
                                : (isDark
                                      ? Colors.white10
                                      : Colors.grey.shade200),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    moshaf.name,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isAvailable
                                          ? textColor
                                          : subTextColor.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    isAvailable
                                        ? (isArabic
                                              ? "${moshaf.surahTotal} سورة متاحة"
                                              : "${moshaf.surahTotal} Surahs Available")
                                        : (isArabic
                                              ? "غير متاح لهذه السورة"
                                              : "Not available for this Surah"),
                                    style: GoogleFonts.inter(
                                      fontSize: 10,
                                      color: isAvailable
                                          ? subTextColor
                                          : Colors.redAccent.withValues(
                                              alpha: 0.7,
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isAvailable
                                  ? Icons.arrow_forward_ios_rounded
                                  : Icons.block_rounded,
                              size: 16,
                              color: isAvailable
                                  ? const Color(0xFF10B981)
                                  : subTextColor.withValues(alpha: 0.3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
