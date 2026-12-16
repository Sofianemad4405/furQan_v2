import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/features/listening/presentation/screens/recitation_selection.dart';
import 'package:furqan/features/listening/presentation/screens/reciter_selection.dart';
import 'package:furqan/features/reading/data/enums/enums.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/cubit/mushaf_text_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/reading_state.dart';
import 'package:furqan/features/reading/presentation/screens/mushaf_text_view_screen.dart';
import 'package:furqan/features/reading/presentation/screens/reading_session.dart';
import 'package:furqan/features/reading/presentation/screens/qcf_lite_mushaf_screen.dart';
import 'package:furqan/features/reading/presentation/screens/tajweed_viewer_screen.dart';
import 'package:furqan/features/reading/presentation/screens/warsh_reader_screen.dart';
import 'package:furqan/features/reading/presentation/cubit/tajweed_cubit.dart';

enum ModeType {
  reading,
  listening,
  pages,
  qcfMushaf,
  tajweed,
  warsh,
  mushafText,
}

class ModeSelectionScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final int? initialAyahNumber;

  const ModeSelectionScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
    this.initialAyahNumber,
  });

  @override
  State<ModeSelectionScreen> createState() => _ModeSelectionScreenState();
}

class _ModeSelectionScreenState extends State<ModeSelectionScreen> {
  SurahMeta? _surahMeta;

  @override
  void initState() {
    super.initState();

    final surahIndex = widget.surahNumber.toString().padLeft(3, '0');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReadingCubit>().loadSurah(surahIndex);
      _loadSurahMeta();
    });
  }

  Future<void> _loadSurahMeta() async {
    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted && surahs.isNotEmpty && widget.surahNumber <= surahs.length) {
        setState(() {
          _surahMeta = surahs[widget.surahNumber - 1];
        });
      }
    } catch (e) {
      log('Error loading surah meta: $e');
    }
  }

  Future<void> _navigateToListening(
    BuildContext context,
    int totalAyahs,
    bool isDark,
  ) async {
    // final prefs = await SharedPreferences.getInstance();
    final prefs = sl<Prefs>();
    // Use the correct key that matches what landing page saves
    final defaultReciterId = prefs.listeningModeDefaultReciter;

    final dataSource = sl<RecitersDataSource>();
    final reciter = await dataSource.getReciterById(defaultReciterId);

    if (reciter != null && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RecitationSelectionPage(
            reciter: reciter,
            currentSurahNumber: widget.surahNumber,
            surahName: _surahMeta?.title ?? widget.surahName,
            surahNameArabic: _surahMeta?.titleAr ?? widget.surahName,
            revelationPlace: _surahMeta?.place ?? 'Meccan',
            totalAyahs: totalAyahs,
            isDark: isDark,
          ),
        ),
      );
      return;
    }

    // No default reciter set, navigate to ReciterSelectionPage
    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ReciterSelectionPage(
            currentSurahNumber: widget.surahNumber,
            surahName: _surahMeta?.title ?? widget.surahName,
            surahNameArabic: _surahMeta?.titleAr ?? widget.surahName,
            revelationPlace: _surahMeta?.place ?? 'Meccan',
            totalAyahs: totalAyahs,
            isDark: isDark,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          Positioned.fill(
            child: BlocBuilder<ReadingCubit, ReadingState>(
              builder: (context, state) {
                if (state.status == ReadingStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF059669)),
                  );
                }

                if (state.status == ReadingStatus.error) {
                  log("error ${state.errorMessage}");
                  return Center(
                    child: Text(
                      'Error: ${state.errorMessage}',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  );
                }

                if (state.status != ReadingStatus.loaded ||
                    state.surah == null) {
                  return const SizedBox.expand();
                }

                return SafeArea(
                  child: isLandscape
                      ? _buildLandscapeLayout(
                          context,
                          state,
                          isDark,
                          responsive,
                        )
                      : _buildPortraitLayout(
                          context,
                          state,
                          isDark,
                          responsive,
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    ReadingState state,
    bool isDark,
    Responsive responsive,
  ) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: responsive.sp(24)),
        child: Column(
          children: [
            SizedBox(height: responsive.sp(60)),
            // Question prompt
            Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
              child: Column(
                children: [
                  Text(
                    'reading_mode_question'.tr(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: responsive.fontSize(24),
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.grey[400] : Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: responsive.sp(8)),
                  Text(
                    _surahMeta != null
                        ? (context.locale.languageCode == 'ar'
                              ? _surahMeta!.titleAr
                              : _surahMeta!.title)
                        : widget.surahName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: responsive.fontSize(32),
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: responsive.sp(48)),
            // Mode cards
            Padding(
              padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildModeCard(
                    context: context,
                    mode: ModeType.qcfMushaf,
                    title: 'reading_qcf_mushaf_mode'.tr(),
                    subtitle: 'reading_mode_qcf_mushaf_subtitle'.tr(),
                    icon: FlutterIslamicIcons.quran,
                    highlight: false,
                    isDark: isDark,
                    responsive: responsive,
                    isLandscape: false,
                  ),
                  SizedBox(height: responsive.sp(16)),
                  _buildModeCard(
                    context: context,
                    mode: ModeType.mushafText,
                    title: 'reading_mushaf_text_mode'.tr(),
                    subtitle: 'reading_mode_mushaf_text_subtitle'.tr(),
                    icon: FlutterIslamicIcons.quran2,
                    highlight: false,
                    isDark: isDark,
                    responsive: responsive,
                    isLandscape: false,
                  ),
                  SizedBox(height: responsive.sp(16)),
                  _buildModeCard(
                    context: context,
                    mode: ModeType.tajweed,
                    title: context.locale.languageCode == 'ar'
                        ? 'مصحف التجويد الملوّن'
                        : 'Coloured Tajweed Mushaf',
                    subtitle: context.locale.languageCode == 'ar'
                        ? 'أحكام التجويد بألوان دار المعرفة'
                        : 'Dar al-Ma\'rifa colour-coded tajweed rules',
                    icon: Icons.auto_awesome_rounded,
                    highlight: false,
                    isDark: isDark,
                    responsive: responsive,
                    isLandscape: false,
                  ),
                  SizedBox(height: responsive.sp(16)),
                  _buildModeCard(
                    context: context,
                    mode: ModeType.warsh,
                    title: context.locale.languageCode == 'ar'
                        ? 'رواية ورش عن نافع'
                        : 'Warsh \'an Nafi\' Mushaf',
                    subtitle: context.locale.languageCode == 'ar'
                        ? 'قراءة السورة برواية ورش مع الحفظ المحلي'
                        : 'Read in Warsh \'an Nafi\' with offline cache',
                    icon: Icons.menu_book_rounded,
                    highlight: false,
                    isDark: isDark,
                    responsive: responsive,
                    isLandscape: false,
                  ),
                  SizedBox(height: responsive.sp(16)),
                  _buildModeCard(
                    context: context,
                    mode: ModeType.listening,
                    title: 'reading_listening_mode'.tr(),
                    subtitle: 'reading_mode_listen_subtitle'.tr(),
                    icon: Icons.headphones_outlined,
                    highlight: false,
                    isDark: isDark,
                    responsive: responsive,
                    isLandscape: false,
                  ),
                  SizedBox(height: responsive.sp(16)),
                  _buildModeCard(
                    context: context,
                    mode: ModeType.reading,
                    title: 'reading_reading_mode'.tr(),
                    subtitle: 'reading_mode_read_subtitle'.tr(),
                    icon: FlutterIslamicIcons.solidQuran,
                    highlight: false,
                    isDark: isDark,
                    responsive: responsive,
                    isLandscape: false,
                  ),
                  //SizedBox(height: responsive.sp(16)),
                  //_buildModeCard(
                  //  context: context,
                  //  mode: ModeType.uthmani,
                  //  title: 'reading_uthmani_mode'.tr(),
                  //  subtitle: 'reading_mode_uthmani_subtitle'.tr(),
                  //  icon: Icons.text_format_rounded,
                  //  highlight: false,
                  //  isDark: isDark,
                  //  responsive: responsive,
                  //  isLandscape: false,
                  //),
                ],
              ),
            ),
            SizedBox(height: responsive.sp(40)),
          ],
        ),
      ),
    );
  }

  Widget _buildLandscapeLayout(
    BuildContext context,
    ReadingState state,
    bool isDark,
    Responsive responsive,
  ) {
    return Row(
      children: [
        // Left side: Title
        Expanded(
          flex: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'reading_mode_question'.tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.grey[400] : Colors.grey[700],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  _surahMeta != null
                      ? (context.locale.languageCode == 'ar'
                            ? _surahMeta!.titleAr
                            : _surahMeta!.title)
                      : widget.surahName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        // Right side: Mode cards (scrollable)
        Expanded(
          flex: 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildModeCard(
                  context: context,
                  mode: ModeType.qcfMushaf,
                  title: 'reading_qcf_mushaf_mode'.tr(),
                  subtitle: 'reading_mode_qcf_mushaf_subtitle'.tr(),
                  icon: FlutterIslamicIcons.quran,
                  highlight: false,
                  isDark: isDark,
                  responsive: responsive,
                  isLandscape: true,
                ),
                const SizedBox(height: 8),
                _buildModeCard(
                  context: context,
                  mode: ModeType.mushafText,
                  title: 'reading_mushaf_text_mode'.tr(),
                  subtitle: 'reading_mode_mushaf_text_subtitle'.tr(),
                  icon: FlutterIslamicIcons.quran2,
                  highlight: false,
                  isDark: isDark,
                  responsive: responsive,
                  isLandscape: true,
                ),
                const SizedBox(height: 8),
                _buildModeCard(
                  context: context,
                  mode: ModeType.tajweed,
                  title: context.locale.languageCode == 'ar'
                      ? 'مصحف التجويد الملوّن'
                      : 'Coloured Tajweed Mushaf',
                  subtitle: context.locale.languageCode == 'ar'
                      ? 'أحكام التجويد بألوان دار المعرفة'
                      : 'Dar al-Ma\'rifa colour-coded tajweed rules',
                  icon: Icons.auto_awesome_rounded,
                  highlight: false,
                  isDark: isDark,
                  responsive: responsive,
                  isLandscape: true,
                ),
                const SizedBox(height: 8),
                _buildModeCard(
                  context: context,
                  mode: ModeType.warsh,
                  title: context.locale.languageCode == 'ar'
                      ? 'رواية ورش عن نافع'
                      : 'Warsh \'an Nafi\' Mushaf',
                  subtitle: context.locale.languageCode == 'ar'
                      ? 'قراءة السورة برواية ورش مع الحفظ المحلي'
                      : 'Read in Warsh \'an Nafi\' with offline cache',
                  icon: Icons.menu_book_rounded,
                  highlight: false,
                  isDark: isDark,
                  responsive: responsive,
                  isLandscape: true,
                ),
                const SizedBox(height: 8),
                _buildModeCard(
                  context: context,
                  mode: ModeType.listening,
                  title: 'reading_listening_mode'.tr(),
                  subtitle: 'reading_mode_listen_subtitle'.tr(),
                  icon: Icons.headphones_outlined,
                  highlight: false,
                  isDark: isDark,
                  responsive: responsive,
                  isLandscape: true,
                ),
                const SizedBox(height: 8),
                _buildModeCard(
                  context: context,
                  mode: ModeType.reading,
                  title: 'reading_reading_mode'.tr(),
                  subtitle: 'reading_mode_read_subtitle'.tr(),
                  icon: FlutterIslamicIcons.solidQuran,
                  highlight: false,
                  isDark: isDark,
                  responsive: responsive,
                  isLandscape: true,
                ),
                // const SizedBox(height: 8),
                // _buildModeCard(
                //   context: context,
                //   mode: ModeType.uthmani,
                //   title: 'reading_uthmani_mode'.tr(),
                //   subtitle: 'reading_mode_uthmani_subtitle'.tr(),
                //   icon: Icons.text_format_rounded,
                //   highlight: false,
                //   isDark: isDark,
                //   responsive: responsive,
                //   isLandscape: true,
                // ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeCard({
    required BuildContext context,
    required ModeType mode,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool highlight,
    required bool isDark,
    required Responsive responsive,
    required bool isLandscape,
  }) {
    // Use fixed smaller sizes in landscape to prevent scaling
    final padding = isLandscape ? 12.0 : responsive.sp(20);
    final iconPadding = isLandscape ? 8.0 : responsive.sp(12);
    final iconSize = isLandscape ? 20.0 : responsive.iconSize(24);
    final titleFontSize = isLandscape ? 14.0 : responsive.fontSize(16);
    final subtitleFontSize = isLandscape ? 11.0 : responsive.fontSize(12);
    final borderRadius = isLandscape ? 12.0 : responsive.radius(20);
    final iconBorderRadius = isLandscape ? 8.0 : responsive.radius(12);
    final spacing = isLandscape ? 10.0 : responsive.sp(16);

    return InkWell(
      onTap: () async {
        final state = context.read<ReadingCubit>().state;
        if (state.surah == null) return;

        if (mode == ModeType.reading) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ReadingSessionScreen(
                surahIndex: widget.surahNumber,
                initialAyahNumber: widget.initialAyahNumber,
              ),
            ),
          );
        } else if (mode == ModeType.listening) {
          final surah = state.surah!;
          // Check if default reciter is set
          await _navigateToListening(context, surah.count, isDark);
        } else if (mode == ModeType.pages) {
          // Navigate to Mushaf Text View
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider<MushafTextCubit>(
                create: (_) => sl<MushafTextCubit>(),
                child: MushafTextViewScreen(
                  initialSurahNumber: widget.surahNumber,
                  // initialAyahNumber is passed as 1-indexed ayah number
                  initialAyahNumber: widget.initialAyahNumber,
                ),
              ),
            ),
          );
        } else if (mode == ModeType.mushafText) {
          // Navigate to Mushaf Text View
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider<MushafTextCubit>(
                create: (_) => sl<MushafTextCubit>(),
                child: MushafTextViewScreen(
                  initialSurahNumber: widget.surahNumber,
                  initialAyahNumber: widget.initialAyahNumber,
                ),
              ),
            ),
          );
        } else if (mode == ModeType.qcfMushaf) {
          // Navigate to QCF Mushaf Viewer
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QcfLiteMushafScreen(
                initialSurahNumber: widget.surahNumber,
                initialAyahNumber: widget.initialAyahNumber,
              ),
            ),
          );
        } else if (mode == ModeType.tajweed) {
          // Navigate to Tajweed Viewer
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider<TajweedCubit>(
                create: (_) => sl<TajweedCubit>()
                  ..loadSurah(
                    surahNumber: widget.surahNumber,
                    initialAyahNumber: widget.initialAyahNumber,
                  ),
                child: TajweedViewerScreen(
                  initialSurahNumber: widget.surahNumber,
                  initialAyahNumber: widget.initialAyahNumber,
                ),
              ),
            ),
          );
        } else if (mode == ModeType.warsh) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WarshReaderScreen(
                initialSurahNumber: widget.surahNumber,
              ),
            ),
          );
        }
        // else if (mode == ModeType.uthmani) {
        //   // Navigate to Uthmani Reading Screen
        //   Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //       builder: (_) => BlocProvider<UthmaniCubit>(
        //         create: (_) => sl<UthmaniCubit>(),
        //         child: UthmaniReadingScreen(
        //           surahNumber: widget.surahNumber,
        //           initialAyahNumber: widget.initialAyahIndex,
        //         ),
        //       ),
        //     ),
        //   );
        // }
      },
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: isDark
              ? (highlight
                    ? const Color(0xFF059669).withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.05))
              : (highlight
                    ? const Color(0xFF059669).withValues(alpha: 0.05)
                    : Colors.white),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: highlight
                ? const Color(0xFF059669)
                : (isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.2)),
            width: highlight ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(iconPadding),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(iconBorderRadius),
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: highlight
                    ? const Color(0xFF059669)
                    : (isDark ? Colors.white54 : Colors.black54),
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: titleFontSize,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: subtitleFontSize,
                      color: isDark
                          ? Colors.blueGrey[300]
                          : Colors.blueGrey[500],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (highlight)
              const Icon(Icons.check_circle_rounded, color: Color(0xFF059669)),
          ],
        ),
      ),
    );
  }
}
