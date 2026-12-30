import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:furqan/core/widgets/resume_journey_scope.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:furqan/core/widgets/app_back_button.dart';

import 'package:furqan/features/listening/presentation/screens/listening_session.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/screens/mushaf_text_view_screen.dart';
import 'package:furqan/features/reading/presentation/screens/qcf_lite_mushaf_screen.dart';
import 'package:furqan/features/reading/presentation/screens/reading_session.dart';
import 'package:gap/gap.dart';

class ResumeJourneyScreen extends StatefulWidget {
  const ResumeJourneyScreen({super.key});

  @override
  State<ResumeJourneyScreen> createState() => _ResumeJourneyScreenState();
}

class _ResumeJourneyScreenState extends State<ResumeJourneyScreen> {
  late final resumeService = ResumeJourneyScope.read(context);
  List<SurahMeta> _surahs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  Future<void> _loadSurahs() async {
    try {
      final getAllSurahMetaUseCase = context.read<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted) {
        setState(() {
          _surahs = surahs;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  SurahMeta? _getSurahMeta(int surahNumber) {
    if (_surahs.isEmpty || surahNumber < 1 || surahNumber > _surahs.length) {
      return null;
    }
    return _surahs[surahNumber - 1];
  }

  void _resumeReading() {
    final surah = resumeService.readingLastSurah;
    final ayah = resumeService.readingLastAyah;
    if (surah == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ReadingSessionScreen(surahIndex: surah, initialAyahNumber: ayah),
      ),
    );
  }

  void _resumeQcf() {
    final page = resumeService.qcfLastPage;
    final surah = resumeService.qcfLastSurah;
    final ayah = page == null ? resumeService.qcfLastAyah : null;
    if (page == null && surah == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QcfLiteMushafScreen(
          initialSurahNumber: surah ?? 1,
          initialAyahNumber: ayah,
          initialPage: page,
        ),
      ),
    );
  }

  void _resumeMushaf() {
    final surah = resumeService.mushafLastSurah;
    final ayah = resumeService.mushafLastAyah;
    final pageIndex = resumeService.mushafLastPageIndex;
    final scrollOffset = resumeService.mushafScrollOffset;
    if (surah == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider<MushafTextCubit>(
          create: (context) => context.read<MushafTextCubit Function()>()(),
          child: MushafTextViewScreen(
            initialSurahNumber: surah,
            initialAyahNumber: ayah,
            initialPageIndex: pageIndex,
            initialScrollOffset: scrollOffset,
          ),
        ),
      ),
    );
  }

  void _resumeListening() {
    final surah = resumeService.listeningLastSurah;
    if (surah == null) return;
    final meta = _getSurahMeta(surah);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ListeningSessionScreen(
          surahNumber: surah,
          surahName: meta?.title ?? 'Surah $surah',
          surahNameArabic: meta?.titleAr ?? 'Surah $surah',
          revelationPlace: meta?.place ?? 'Meccan',
          totalAyahs: meta?.count ?? 0,
          fromResume: true,
        ),
      ),
    );
  }

  String _formatProgressText(
    int? surah,
    int? ayah, {
    int? pageNumber,
    int? positionMs,
  }) {
    if (surah == null && pageNumber == null) return '';
    final meta = surah != null ? _getSurahMeta(surah) : null;
    final surahName = surah == null
        ? ''
        : (meta != null
              ? (context.locale.languageCode == 'ar'
                    ? meta.titleAr
                    : meta.title)
              : 'Surah $surah');
    // Listening mode: show saved playback position (mm:ss) instead of ayah
    if (positionMs != null && positionMs > 0) {
      final dur = Duration(milliseconds: positionMs);
      final m = dur.inMinutes.toString().padLeft(2, '0');
      final s = (dur.inSeconds % 60).toString().padLeft(2, '0');
      return '$surahName • $m:$s';
    }
    if (pageNumber != null) {
      final pageText = 'reading_page_of'.tr(namedArgs: {'page': '$pageNumber'});
      return surahName.isEmpty ? pageText : '$surahName • $pageText';
    }
    if (ayah != null) {
      return '$surahName, Ayah $ayah';
    }
    return surahName;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.sp(16),
                    vertical: responsive.sp(8),
                  ),
                  child: Row(
                    children: [
                      AppBackButton(
                        onPressed: () => Navigator.pop(context),
                        color: isDark ? Colors.white : Colors.black,
                      ),
                      Gap(responsive.sp(16)),
                      Expanded(
                        child: Text(
                          'resume_your_journey'.tr(),
                          style: TextStyle(
                            fontSize: responsive.fontSize(20),
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isLoading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: FurqanColors.emerald,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.all(responsive.sp(24)),
                      children: [
                        if (resumeService.readingLastSurah != null)
                          _buildJourneyCard(
                            isDark: isDark,
                            responsive: responsive,
                            title: 'reading_reading_mode'.tr(),
                            progress: _formatProgressText(
                              resumeService.readingLastSurah,
                              resumeService.readingLastAyah,
                            ),
                            icon: FlutterIslamicIcons.quran,
                            onTap: _resumeReading,
                          ),
                        if (resumeService.hasQcfProgress)
                          _buildJourneyCard(
                            isDark: isDark,
                            responsive: responsive,
                            title: 'reading_qcf_mushaf_mode'.tr(),
                            progress: _formatProgressText(
                              resumeService.qcfLastSurah,
                              resumeService.qcfLastAyah,
                              pageNumber: resumeService.qcfLastPage,
                            ),
                            icon: FlutterIslamicIcons.quran,
                            onTap: _resumeQcf,
                          ),
                        if (resumeService.mushafLastSurah != null)
                          _buildJourneyCard(
                            isDark: isDark,
                            responsive: responsive,
                            title: 'reading_mushaf_text_mode'.tr(),
                            progress: _formatProgressText(
                              resumeService.mushafLastSurah,
                              resumeService.mushafLastAyah,
                            ),
                            icon: Icons.format_align_justify_rounded,
                            onTap: _resumeMushaf,
                          ),
                        if (resumeService.listeningLastSurah != null)
                          _buildJourneyCard(
                            isDark: isDark,
                            responsive: responsive,
                            title: 'reading_listening_mode'.tr(),
                            progress: _formatProgressText(
                              resumeService.listeningLastSurah,
                              null, // ayah not tracked in listening mode
                              positionMs: resumeService.listeningPositionMs,
                            ),
                            icon: Icons.headset_rounded,
                            onTap: _resumeListening,
                          ),

                        if (resumeService.readingLastSurah == null &&
                            !resumeService.hasQcfProgress &&
                            resumeService.mushafLastSurah == null &&
                            resumeService.listeningLastSurah == null)
                          Center(
                            child: Padding(
                              padding: EdgeInsets.only(top: responsive.sp(60)),
                              child: Text(
                                'No saved progress found.',
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.black54,
                                  fontSize: responsive.fontSize(16),
                                ),
                              ),
                            ),
                          ),
                        Gap(responsive.sp(32)),
                        _buildSpiritualCard(isDark, responsive),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpiritualCard(bool isDark, Responsive responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.sp(24)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [FurqanColors.nightRaised, FurqanColors.night]
              : [const Color(0xFFF0FDF4), Colors.white],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(responsive.radius(8)),
        border: Border.all(
          color: isDark
              ? Colors.white10
              : FurqanColors.emerald.withValues(alpha: 0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black26
                : FurqanColors.emerald.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            FlutterIslamicIcons.quran2,
            size: responsive.iconSize(32),
            color: FurqanColors.emerald,
          ),
          Gap(responsive.sp(16)),
          Text(
            "وَأَنْ أَتْلُوَ الْقُرْآنَ ۖ فَمَنِ اهْتَدَىٰ فَإِنَّمَا يَهْتَدِي لِنَفْسِهِ ۖ وَمَن ضَلَّ فَقُلْ إِنَّمَا أَنَا مِنَ الْمُنذِرِينَ",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: responsive.fontSize(22),
              color: isDark ? const Color(0xFF34D399) : FurqanColors.emerald,
              height: 1.8,
            ),
          ),
          Gap(responsive.sp(12)),
          Text(
            context.locale.languageCode == 'ar'
                ? 'سورة النمل، الآية ٩٢'
                : 'Surah Al-Naml, Ayah 92',
            style: TextStyle(
              fontSize: responsive.fontSize(14),
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJourneyCard({
    required bool isDark,
    required Responsive responsive,
    required String title,
    required String progress,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: responsive.sp(16)),
      decoration: BoxDecoration(
        color: isDark ? FurqanColors.nightRaised : Colors.white,
        borderRadius: BorderRadius.circular(responsive.radius(8)),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(responsive.radius(8)),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(responsive.sp(20)),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(responsive.sp(12)),
                  decoration: BoxDecoration(
                    color: FurqanColors.emerald.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: FurqanColors.emerald,
                    size: responsive.iconSize(24),
                  ),
                ),
                Gap(responsive.sp(16)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: responsive.fontSize(16),
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      Gap(responsive.sp(4)),
                      Text(
                        progress,
                        style: TextStyle(
                          fontSize: responsive.fontSize(14),
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: isDark ? Colors.white54 : Colors.black54,
                  size: responsive.iconSize(16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
