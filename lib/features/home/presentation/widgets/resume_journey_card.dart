import 'dart:developer' as dev;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/features/khatmah/data/local/khatmah_local_storage.dart';
import 'package:furqan/features/khatmah/presentation/widgets/khatmah_page_viewer.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/screens/qcf_lite_mushaf_screen.dart';
import 'package:furqan/features/resume_journey/presentation/screens/resume_journey_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/features/khatmah/presentation/cubit/khatmah_cubit.dart';

class ResumeJourneyCard extends StatefulWidget {
  final bool isDark;

  const ResumeJourneyCard({super.key, required this.isDark});

  @override
  State<ResumeJourneyCard> createState() => _ResumeJourneyCardState();
}

class _ResumeJourneyCardState extends State<ResumeJourneyCard> {
  late final ResumeJourneyService _resumeService;
  ActiveMode? _lastMode;
  List<SurahMeta> _surahs = [];

  @override
  void initState() {
    super.initState();
    _resumeService = sl<ResumeJourneyService>();
    _resumeService.addListener(_onServiceUpdate);
    _loadSurahs();
    _refreshMode();
  }

  @override
  void dispose() {
    _resumeService.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) _refreshMode();
  }

  void _refreshMode() {
    if (mounted) {
      setState(() => _lastMode = _resumeService.lastActiveMode);
      dev.log('🏗️ ResumeJourneyCard mode: $_lastMode');
    }
  }

  Future<void> _loadSurahs() async {
    try {
      final list = await sl<GetAllSurahMetaUseCase>()();
      if (mounted) setState(() => _surahs = list);
    } catch (_) {}
  }

  SurahMeta? _getMetaFor(int? surahNumber) {
    if (surahNumber == null || _surahs.isEmpty) return null;
    final idx = surahNumber - 1;
    if (idx < 0 || idx >= _surahs.length) return null;
    return _surahs[idx];
  }

  String _surahName(int? surahNumber) {
    final meta = _getMetaFor(surahNumber);
    if (meta == null) return surahNumber?.toString() ?? '';
    return context.locale.languageCode == 'ar' ? meta.titleAr : meta.title;
  }

  /// The main sentence shown on the card, e.g.:
  ///   AR: "آخر ما استمعت كان سورة البقرة · ٠٣:٤٢"
  ///   EN: "Last read: Al-Baqarah · Ayah 15"
  String _buildSentence(ActiveMode mode) {
    final isAr = context.locale.languageCode == 'ar';

    switch (mode) {
      case ActiveMode.reading:
        final surah = _resumeService.readingLastSurah;
        final ayah = _resumeService.readingLastAyah;
        final name = _surahName(surah);
        if (name.isEmpty) return '';
        if (ayah != null) {
          return isAr
              ? 'آخر ما قرأت كانت سورة $name · الآية $ayah'
              : 'Last read: $name · Ayah $ayah';
        }
        return isAr ? 'آخر ما قرأت كانت سورة $name' : 'Last read: $name';

      case ActiveMode.qcf:
        final surah = _resumeService.qcfLastSurah;
        final page = _resumeService.qcfLastPage;
        final name = _surahName(surah);
        if (name.isEmpty && page == null) return '';
        if (page != null) {
          final pageStr = isAr ? _toArabicNumerals('$page') : '$page';
          if (name.isEmpty) {
            return isAr ? 'آخر صفحة قرأتها · صفحة $pageStr' : 'Last read · Page $pageStr';
          }
          return isAr
              ? 'آخر ما قرأت كانت سورة $name · صفحة $pageStr'
              : 'Last read: $name · Page $pageStr';
        }
        return isAr ? 'آخر ما قرأت كانت سورة $name' : 'Last read: $name';

      case ActiveMode.mushaf:
        final surah = _resumeService.mushafLastSurah;
        final name = _surahName(surah);
        if (name.isEmpty) return '';
        return isAr ? 'آخر ما قرأت كانت سورة $name' : 'Last read: $name';

      case ActiveMode.listening:
        final surah = _resumeService.listeningLastSurah;
        final posMs = _resumeService.listeningPositionMs;
        final name = _surahName(surah);
        if (name.isEmpty) return '';
        if (posMs != null && posMs > 0) {
          final dur = Duration(milliseconds: posMs);
          final m = dur.inMinutes.toString().padLeft(2, '0');
          final s = (dur.inSeconds % 60).toString().padLeft(2, '0');
          final time = isAr ? _toArabicNumerals('$m:$s') : '$m:$s';
          return isAr
              ? 'آخر ما استمعت كان سورة $name · $time'
              : 'Last listened: $name · $time';
        }
        return isAr ? 'آخر ما استمعت كان سورة $name' : 'Last listened: $name';
      case ActiveMode.khatmah:
        final count = sl<KhatmahLocalStorage>().getCompletedKhatmahCount() + 1;
        final countStr = isAr ? _toArabicNumerals('$count') : '$count';
        final page = _resumeService.khatmahCurrentPage;
        final start = _resumeService.khatmahStartPage;
        final end = _resumeService.khatmahEndPage;
        if (page == null || start == null || end == null) return '';
        return isAr
            ? 'ختمة $countStr · صفحة $page من $start – $end'
            : 'Khatmah $countStr · Page $page of $start–$end';
    }
  }

  String _toArabicNumerals(String s) {
    const map = {
      '0': '٠',
      '1': '١',
      '2': '٢',
      '3': '٣',
      '4': '٤',
      '5': '٥',
      '6': '٦',
      '7': '٧',
      '8': '٨',
      '9': '٩',
    };
    return s.split('').map((c) => map[c] ?? c).join();
  }

  IconData _modeIcon(ActiveMode mode) {
    switch (mode) {
      case ActiveMode.listening:
        return Icons.headset_rounded;
      case ActiveMode.reading:
      case ActiveMode.qcf:
      case ActiveMode.mushaf:
      case ActiveMode.khatmah:
        return FlutterIslamicIcons.quran;
    }
  }

  void _navigate() {
    final mode = _lastMode;
    if (mode == ActiveMode.qcf && _resumeService.hasQcfProgress) {
      final savedPage = _resumeService.qcfLastPage;
      final savedSurah = _resumeService.qcfLastSurah ?? 1;
      final savedAyah = savedPage == null ? _resumeService.qcfLastAyah : null;
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (_) => QcfLiteMushafScreen(
            initialSurahNumber: savedSurah,
            initialAyahNumber: savedAyah,
            initialPage: savedPage,
          ),
        ),
      );
      return;
    }
    if (mode == ActiveMode.khatmah) {
      final page = _resumeService.khatmahCurrentPage;
      final start = _resumeService.khatmahStartPage;
      final end = _resumeService.khatmahEndPage;
      if (page != null && start != null && end != null && start > 0 && end > 0) {
        Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute(
            builder: (_) => KhatmahPageViewer(
              startPage: start,
              endPage: end,
              showCompletionButton: false,
              onCompleted: () {
                final cubit = context.read<KhatmahCubit>();
                if (cubit.state is KhatmahActive) {
                  final plan = (cubit.state as KhatmahActive).plan;
                  final future = plan.isJuzBased
                      ? cubit.completeCurrentJuzs()
                      : cubit.completeToday();
                  future.then((_) {
                    final newState = cubit.state;
                    if (newState is KhatmahActive) {
                      sl<ResumeJourneyService>().saveKhatmahProgress(
                        currentPage: newState.plan.todayStartPage,
                        startPage: newState.plan.todayStartPage,
                        endPage: newState.plan.todayEndPage,
                      );
                    }
                  });
                }
              },
            ),
          ),
        );
        return;
      }
    }
    // Everything else → full ResumeJourneyScreen
    Navigator.of(
      context,
      rootNavigator: true,
    ).push(MaterialPageRoute(builder: (_) => const ResumeJourneyScreen()));
  }

  @override
  Widget build(BuildContext context) {
    if (_lastMode == null) return const SizedBox.shrink();

    final isDark = widget.isDark;
    final isAr = context.locale.languageCode == 'ar';
    final sentence = _buildSentence(_lastMode!);
    if (sentence.isEmpty) return const SizedBox.shrink();

    // ── Colours ───────────────────────────────────────────────────────────────
    const emerald = Color(0xFF059669);
    const emeraldDim = Color(0xFF047857);
    const gold = Color(0xFFD4AF37);
    const nightBlue = Color(0xFF1E3A5F);

    final cardBg = isDark
        ? const Color(0xFF0F2137).withValues(alpha: 0.92)
        : const Color(0xFFF0FDF4);

    final borderColor = isDark
        ? gold.withValues(alpha: 0.18)
        : emerald.withValues(alpha: 0.22);

    final iconBg = isDark
        ? emerald.withValues(alpha: 0.15)
        : emerald.withValues(alpha: 0.1);

    final iconColor = isDark ? const Color(0xFF34D399) : emeraldDim;

    final titleColor = isDark ? Colors.white : nightBlue;

    final subtitleColor = isDark
        ? Colors.white.withValues(alpha: 0.5)
        : nightBlue.withValues(alpha: 0.45);

    final ctaColor = isDark ? const Color(0xFF34D399) : emerald;

    final tapText = isAr ? 'اضغط للمتابعة' : 'Tap to continue';

    return GestureDetector(
      onTap: _navigate,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 0.8),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.2)
                  : emerald.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_modeIcon(_lastMode!), color: iconColor, size: 20),
            ),

            const SizedBox(width: 12),

            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    sentence,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFamily: isAr ? 'IBM Plex Sans Arabic' : null,
                      color: titleColor,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tapText,
                    style: TextStyle(
                      fontSize: 11,
                      fontFamily: isAr ? 'IBM Plex Sans Arabic' : null,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Arrow
            Icon(
              isAr
                  ? Icons.arrow_back_ios_rounded
                  : Icons.arrow_forward_ios_rounded,
              color: ctaColor,
              size: 14,
            ),
          ],
        ),
      ),
    );
  }
}
