import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

enum ModeType { reading, listening, pages }

class ModeSelectionScreen extends StatefulWidget {
  final int surahNumber;
  final String surahName;
  final int? initialAyahIndex;

  const ModeSelectionScreen({
    super.key,
    required this.surahNumber,
    required this.surahName,
    this.initialAyahIndex,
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
    final prefs = await SharedPreferences.getInstance();
    // Use the correct key that matches what landing page saves
    final defaultReciterId = prefs.getInt('reading_mode_default_reciter');

    if (defaultReciterId != null) {
      // Default reciter is set, load it and navigate to RecitationSelectionPage
      final dataSource = RecitersDataSource();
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

                // final surah = state.surah!; // No longer needed directly here

                return SafeArea(
                  child: SingleChildScrollView(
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
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[700],
                                  ),
                                ),
                                SizedBox(height: responsive.sp(8)),
                                Text(
                                  _surahMeta != null
                                      ? (context.locale.languageCode == 'ar'
                                          ? _surahMeta!.titleAr
                                          : _surahMeta!.title) // Use transliteration (Yunus) not translation (Jonah)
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

                          // Centered mode cards
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: responsive.sp(24)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildModeCard(
                                  context: context,
                                  mode: ModeType.reading,
                                  title: 'reading_reading_mode'.tr(),
                                  subtitle: 'reading_mode_read_subtitle'.tr(),
                                  icon: Icons.menu_book_rounded,
                                  highlight: false,
                                  isDark: isDark,
                                  responsive: responsive,
                                ),
                                SizedBox(height: responsive.sp(16)),
                                _buildModeCard(
                                  context: context,
                                  mode: ModeType.listening,
                                  title: 'reading_listening_mode'.tr(),
                                  subtitle: 'reading_mode_listen_subtitle'.tr(),
                                  icon: Icons.headphones_rounded,
                                  highlight: false,
                                  isDark: isDark,
                                  responsive: responsive,
                                ),
                                SizedBox(height: responsive.sp(16)),
                                _buildModeCard(
                                  context: context,
                                  mode: ModeType.pages,
                                  title: 'reading_pages_mode'.tr(),
                                  subtitle: 'reading_mode_pages_subtitle'.tr(),
                                  icon: Icons.auto_stories_rounded,
                                  highlight: false,
                                  isDark: isDark,
                                  responsive: responsive,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: responsive.sp(40)),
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
  }) {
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
                initialAyahIndex: widget.initialAyahIndex,
              ),
            ),
          );
        } else if (mode == ModeType.listening) {
          final surah = state.surah!;
          // Check if default reciter is set
          await _navigateToListening(
            context,
            surah.count,
            isDark,
          );
        } else if (mode == ModeType.pages) {
          // Navigate to Mushaf Text View
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider<MushafTextCubit>(
                create: (_) => sl<MushafTextCubit>(),
                child: MushafTextViewScreen(
                  initialSurahNumber: widget.surahNumber,
                  initialAyahNumber: widget.initialAyahIndex,
                ),
              ),
            ),
          );
        }
      },
      child: Container(
        padding: EdgeInsets.all(responsive.sp(20)),
        decoration: BoxDecoration(
          color: isDark
              ? (highlight
                    ? const Color(0xFF059669).withValues(alpha: 0.1)
                    : Colors.white.withValues(alpha: 0.05))
              : (highlight
                    ? const Color(0xFF059669).withValues(alpha: 0.05)
                    : Colors.white),
          borderRadius: BorderRadius.circular(responsive.radius(20)),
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
              padding: EdgeInsets.all(responsive.sp(12)),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(responsive.radius(12)),
              ),
              child: Icon(
                icon,
                size: responsive.iconSize(24),
                color: highlight
                    ? const Color(0xFF059669)
                    : (isDark ? Colors.white54 : Colors.black54),
              ),
            ),
            SizedBox(width: responsive.sp(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: responsive.fontSize(16),
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: responsive.fontSize(12),
                      color: isDark
                          ? Colors.blueGrey[300]
                          : Colors.blueGrey[500],
                    ),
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
