import 'dart:async';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/bgs/bgs.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:furqan/features/home/presentation/cubit/cubit/home_cubit.dart';
import 'package:furqan/features/reading/domain/entities/surah_meta.dart';
import 'package:furqan/features/reading/domain/repo/use_cases/get_all_surah_meta_usecase.dart';
import 'package:furqan/features/reading/presentation/cubit/uthmani_cubit.dart';
import 'package:furqan/features/reading/presentation/cubit/uthmani_state.dart';
import 'package:furqan/features/reading/presentation/widgets/sheets/surah_selection_sheet.dart';
import 'package:furqan/core/user_progress/presentation/cubit/user_progress_cubit.dart';
import 'package:furqan/core/utils/arabic_letter_counter.dart';
import 'package:gap/gap.dart';

/// Screen for reading Quran in Uthmani script
/// Displays ayahs in a scrollable, continuous text format with proper Arabic typography
class UthmaniReadingScreen extends StatefulWidget {
  final int surahNumber;
  final int? initialAyahNumber;

  const UthmaniReadingScreen({
    super.key,
    required this.surahNumber,
    this.initialAyahNumber,
  });

  @override
  State<UthmaniReadingScreen> createState() => _UthmaniReadingScreenState();
}

class _UthmaniReadingScreenState extends State<UthmaniReadingScreen> {
  int _seconds = 0;
  Timer? _timer;
  late int _currentSurahNumber;
  List<SurahMeta> _surahs = [];
  final Set<int> _readAyahNumbers = {};
  int _lastReportedSeconds = 0;
  int _sessionAyahs = 0;
  bool _surahWasChanged = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _currentSurahNumber = widget.surahNumber;
    _startTimer();
    _loadSurahs();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UthmaniCubit>().loadSurah(
        surahNumber: widget.surahNumber,
        initialAyahNumber: widget.initialAyahNumber,
      );
    });
  }

  Future<void> _loadSurahs() async {
    try {
      final getAllSurahMetaUseCase = sl<GetAllSurahMetaUseCase>();
      final surahs = await getAllSurahMetaUseCase();
      if (mounted) {
        setState(() => _surahs = surahs);
      }
    } catch (e) {
      // Failed to load surahs
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _seconds++);
        _reportReadingTime();
      }
    });
  }

  void _reportReadingTime() {
    if (!mounted) return;
    final cubit = context.read<UthmaniCubit>();
    final surah = cubit.state.currentSurah;
    if (surah == null) return;

    final userProgressCubit = context.read<UserProgressCubit>();

    // Report reading time every second
    final currentTotalSeconds = _seconds;
    final secondsSinceLastReport = currentTotalSeconds - _lastReportedSeconds;

    if (secondsSinceLastReport >= 1) {
      _lastReportedSeconds = currentTotalSeconds;
      final minutesToAdd = secondsSinceLastReport / 60.0;
      userProgressCubit.recordReadingTime(minutes: minutesToAdd);
    }
  }

  void _reportAyahRead(int ayahNumber) {
    if (!mounted) return;
    if (_readAyahNumbers.contains(ayahNumber)) return;

    final cubit = context.read<UthmaniCubit>();
    final surah = cubit.state.currentSurah;
    if (surah == null) return;

    // Find the ayah
    final ayah = surah.ayahs.firstWhere(
      (a) => a.ayahNumber == ayahNumber,
      orElse: () => surah.ayahs.first,
    );

    _readAyahNumbers.add(ayahNumber);
    _sessionAyahs += 1;

    // Calculate hassanat based on Arabic letters
    final lettersCount = countArabicLetters(ayah.text);

    final userProgressCubit = context.read<UserProgressCubit>();
    userProgressCubit.readAyah(
      surahId: _currentSurahNumber,
      ayahId: ayahNumber,
      lettersCount: lettersCount,
    );

    // Refresh home screen
    context.read<HomeCubit>().loadHome();
  }

  void _resetSession() {
    setState(() {
      _seconds = 0;
      _lastReportedSeconds = 0;
      _sessionAyahs = 0;
      _readAyahNumbers.clear();
    });
  }

  Future<void> _openSurahSelectionSheet() async {
    if (_surahs.isEmpty) return;

    final selectedSurahIndex = await showSurahSelectionSheet(
      context: context,
      surahs: _surahs,
      currentSurahIndex: _currentSurahNumber,
    );

    if (selectedSurahIndex != null &&
        selectedSurahIndex != _currentSurahNumber) {
      setState(() {
        _currentSurahNumber = selectedSurahIndex;
        _surahWasChanged = true;
      });
      _resetSession();
      if (mounted) {
        context.read<UthmaniCubit>().loadSurah(surahNumber: selectedSurahIndex);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return "$m:$s";
  }

  String _localizeNumber(String input, BuildContext context) {
    if (context.locale.languageCode != 'ar') return input;
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    for (int i = 0; i < english.length; i++) {
      input = input.replaceAll(english[i], arabic[i]);
    }
    return input;
  }

  String _getLocalizedSurahName(String fallbackName) {
    if (_surahs.isEmpty ||
        _currentSurahNumber < 1 ||
        _currentSurahNumber > _surahs.length) {
      return fallbackName;
    }
    final surahMeta = _surahs[_currentSurahNumber - 1];
    final isArabic = context.locale.languageCode == 'ar';
    return isArabic ? surahMeta.titleAr : surahMeta.title;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final responsive = Responsive(context);
    final isLandscape = responsive.isLandscape;

    final horizontalPadding = isLandscape ? 12.0 : responsive.sp(20);
    final verticalPadding = isLandscape ? 6.0 : responsive.sp(10);
    final titleFontSize = isLandscape ? 10.0 : responsive.fontSize(12);
    final surahFontSize = isLandscape ? 14.0 : responsive.fontSize(16);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (_surahWasChanged) {
          Navigator.of(context).pop();
          Navigator.of(context).pop();
        } else {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: Stack(
          children: [
            const Positioned.fill(child: AnimatedBackground()),
            BlocBuilder<UthmaniCubit, UthmaniState>(
              builder: (context, state) {
                if (state.status == UthmaniStatus.loading) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF059669)),
                  );
                }

                if (state.status == UthmaniStatus.error) {
                  return Center(
                    child: Text(
                      'errors_general'.tr(),
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  );
                }

                if (state.currentSurah == null) {
                  return const SizedBox.expand();
                }

                final surah = state.currentSurah!;

                return SafeArea(
                  child: Column(
                    children: [
                      // Top Bar
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: verticalPadding,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AppBackButton(
                              onPressed: () {
                                if (_surahWasChanged) {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                } else {
                                  Navigator.of(context).pop();
                                }
                              },
                              contained: true,
                              containerSize: isLandscape
                                  ? 32
                                  : responsive.sp(40),
                              containerBorderRadius: isLandscape ? 16 : 20,
                              size: isLandscape ? 16 : responsive.iconSize(18),
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                            Flexible(
                              child: GestureDetector(
                                onTap: _openSurahSelectionSheet,
                                child: Column(
                                  children: [
                                    Text(
                                      'reading_uthmani_mode'.tr(),
                                      style: TextStyle(
                                        fontSize: titleFontSize,
                                        color: isDark
                                            ? Colors.white54
                                            : Colors.black54,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _getLocalizedSurahName(
                                            surah.nameEnglish,
                                          ),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: surahFontSize,
                                            color: isDark
                                                ? Colors.white
                                                : Colors.black,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const Gap(4),
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          size: surahFontSize,
                                          color: isDark
                                              ? Colors.white54
                                              : Colors.black54,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            _buildSettingsButton(
                              context,
                              isDark,
                              responsive,
                              isLandscape,
                            ),
                          ],
                        ),
                      ),

                      // Stats Row
                      if (!isLandscape)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.sp(20),
                            vertical: responsive.sp(10),
                          ),
                          child: Row(
                            children: [
                              _statChip(
                                Icons.timer_outlined,
                                _localizeNumber(_formattedTime, context),
                                'reading_stat_time'.tr(),
                                isDark,
                                responsive,
                                isLandscape: isLandscape,
                              ),
                              SizedBox(width: responsive.sp(10)),
                              _statChip(
                                Icons.menu_book_rounded,
                                _localizeNumber('$_sessionAyahs', context),
                                'reading_stat_ayahs'.tr(),
                                isDark,
                                responsive,
                                isLandscape: isLandscape,
                              ),
                              SizedBox(width: responsive.sp(10)),
                              _statChip(
                                Icons.numbers_rounded,
                                _localizeNumber('${surah.totalAyahs}', context),
                                'reading_total_ayahs'.tr(),
                                isDark,
                                responsive,
                                isLandscape: isLandscape,
                              ),
                            ],
                          ),
                        ),

                      const Gap(8),

                      // Main Content - Uthmani Text
                      Expanded(
                        child: _buildUthmaniText(
                          context,
                          state,
                          surah,
                          isDark,
                          responsive,
                        ),
                      ),

                      // Bottom controls
                      _buildBottomControls(
                        context,
                        state,
                        isDark,
                        responsive,
                        isLandscape,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsButton(
    BuildContext context,
    bool isDark,
    Responsive responsive,
    bool isLandscape,
  ) {
    final size = isLandscape ? 32.0 : responsive.sp(40);
    final iconSize = isLandscape ? 16.0 : responsive.sp(20);

    return GestureDetector(
      onTap: () => _showSettingsSheet(context, isDark),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(isLandscape ? 16 : 20),
        ),
        child: Icon(
          Icons.text_fields_rounded,
          size: iconSize,
          color: isDark ? Colors.white70 : Colors.black54,
        ),
      ),
    );
  }

  void _showSettingsSheet(BuildContext context, bool isDark) {
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => BlocBuilder<UthmaniCubit, UthmaniState>(
        builder: (context, state) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Gap(16),
                Text(
                  'settings_font_size'.tr(),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const Gap(20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: () {
                        context.read<UthmaniCubit>().decreaseFontSize();
                      },
                      icon: const Icon(Icons.remove_circle_outline),
                      iconSize: 32,
                      color: const Color(0xFF059669),
                    ),
                    const Gap(20),
                    Text(
                      '${state.fontSize.toInt()}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const Gap(20),
                    IconButton(
                      onPressed: () {
                        context.read<UthmaniCubit>().increaseFontSize();
                      },
                      icon: const Icon(Icons.add_circle_outline),
                      iconSize: 32,
                      color: const Color(0xFF059669),
                    ),
                  ],
                ),
                const Gap(20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUthmaniText(
    BuildContext context,
    UthmaniState state,
    dynamic surah,
    bool isDark,
    Responsive responsive,
  ) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: responsive.sp(16)),
      padding: EdgeInsets.all(responsive.sp(16)),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.3)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(responsive.radius(16)),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        child: Directionality(
          textDirection: ui.TextDirection.rtl,
          child: SelectableText.rich(
            TextSpan(
              children: surah.ayahs.map<InlineSpan>((ayah) {
                // Mark ayah as read when visible
                _reportAyahRead(ayah.ayahNumber);

                return TextSpan(
                  children: [
                    TextSpan(
                      text: ayah.text,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: state.fontSize,
                        height: 2.0,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    TextSpan(
                      text: ayah.ayahSeparator,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: state.fontSize * 0.8,
                        height: 2.0,
                        color: const Color(0xFF059669),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            textAlign: TextAlign.justify,
            onSelectionChanged: (selection, cause) {
              // Could track selection for copy/share
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(
    BuildContext context,
    UthmaniState state,
    bool isDark,
    Responsive responsive,
    bool isLandscape,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 20.0 : responsive.sp(40),
        vertical: isLandscape ? 8.0 : responsive.sp(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Surah
          _circleBtn(
            Icons.skip_previous_rounded,
            isDark,
            state.currentSurah?.surahNumber == 1
                ? null
                : () {
                    _resetSession();
                    context.read<UthmaniCubit>().loadPreviousSurah();
                  },
            responsive,
            isLandscape: isLandscape,
          ),
          // Surah info
          Flexible(
            child: Text(
              '${'reading_surah'.tr()} ${state.currentSurah?.surahNumber ?? 1} / 114',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: isLandscape ? 12.0 : responsive.fontSize(14),
                color: isDark ? Colors.white54 : Colors.black54,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Next Surah
          _circleBtn(
            Icons.skip_next_rounded,
            isDark,
            state.currentSurah?.surahNumber == 114
                ? null
                : () {
                    _resetSession();
                    context.read<UthmaniCubit>().loadNextSurah();
                  },
            responsive,
            isLandscape: isLandscape,
          ),
        ],
      ),
    );
  }

  Widget _circleBtn(
    IconData icon,
    bool isDark,
    VoidCallback? onTap,
    Responsive responsive, {
    bool isLandscape = false,
  }) {
    final size = isLandscape ? 36.0 : responsive.sp(48);
    final iconSize = isLandscape ? 20.0 : responsive.sp(24);
    final disabled = onTap == null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: disabled ? 0.05 : 0.1)
              : Colors.grey.shade200.withValues(alpha: disabled ? 0.5 : 1),
          borderRadius: BorderRadius.circular(size / 2),
        ),
        child: Icon(
          icon,
          size: iconSize,
          color: disabled
              ? (isDark ? Colors.white24 : Colors.grey.shade400)
              : (isDark ? Colors.white70 : Colors.black54),
        ),
      ),
    );
  }

  Widget _statChip(
    IconData icon,
    String value,
    String label,
    bool isDark,
    Responsive responsive, {
    bool isLandscape = false,
    bool useExpanded = true,
  }) {
    final padding = isLandscape ? 8.0 : responsive.sp(12);
    final iconSize = isLandscape ? 14.0 : responsive.sp(16);
    final valueFontSize = isLandscape ? 12.0 : responsive.fontSize(14);
    final labelFontSize = isLandscape ? 9.0 : responsive.fontSize(10);
    final borderRadius = isLandscape ? 8.0 : responsive.radius(12);

    final content = Container(
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: padding / 2),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: const Color(0xFF059669)),
          SizedBox(width: isLandscape ? 4 : responsive.sp(8)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: valueFontSize,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: labelFontSize,
                  color: isDark ? Colors.white54 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (useExpanded) {
      return Expanded(child: content);
    }
    return content;
  }
}
