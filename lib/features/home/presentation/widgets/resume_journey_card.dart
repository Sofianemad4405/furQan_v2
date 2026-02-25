import 'dart:developer' as dev;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/resume_journey_service.dart';
import 'package:furqan/core/utils/responsive_ui.dart' hide Gap;
import 'package:gap/gap.dart';
import 'package:furqan/features/resume_journey/presentation/screens/resume_journey_screen.dart';
import 'package:furqan/features/reading/presentation/screens/reading_session.dart';

class ResumeJourneyCard extends StatefulWidget {
  final bool isDark;

  const ResumeJourneyCard({super.key, required this.isDark});

  @override
  State<ResumeJourneyCard> createState() => _ResumeJourneyCardState();
}

class _ResumeJourneyCardState extends State<ResumeJourneyCard> {
  late final ResumeJourneyService _resumeService;
  ActiveMode? _lastMode;

  @override
  void initState() {
    super.initState();
    _resumeService = sl<ResumeJourneyService>();
    _resumeService.addListener(_loadProgress);
    _loadProgress();
  }

  @override
  void dispose() {
    _resumeService.removeListener(_loadProgress);
    super.dispose();
  }

  void _loadProgress() {
    if (mounted) {
      setState(() {
        _lastMode = _resumeService.lastActiveMode;
      });
    }
  }

  void _onNavigateToDetailedScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ResumeJourneyScreen()),
    );
  }

  String _getModeName(ActiveMode mode) {
    switch (mode) {
      case ActiveMode.reading:
        return 'reading_reading_mode'.tr();
      case ActiveMode.qcf:
        return 'reading_qcf_mushaf_mode'.tr();
      case ActiveMode.mushaf:
        return 'reading_mushaf_text_mode'.tr();
      case ActiveMode.listening:
        return 'reading_listening_mode'.tr();
    }
  }

  String _getProgressText(ActiveMode mode) {
    if (mode == ActiveMode.reading) {
      final surah = _resumeService.readingLastSurah;
      final ayah = _resumeService.readingLastAyah;
      if (surah == null || ayah == null) return '';
      return 'reading_ayah_of'.tr(
        namedArgs: {'ayah': ayah.toString(), 'total': '-'},
      ); // Quick placeholder
    } else if (mode == ActiveMode.qcf) {
      final surah = _resumeService.qcfLastSurah;
      if (surah == null) return '';
      return 'Surah $surah'; // Better formatted in localizer, but fallback for now
    } else if (mode == ActiveMode.mushaf) {
      final surah = _resumeService.mushafLastSurah;
      if (surah == null) return '';
      return 'Surah $surah';
    } else if (mode == ActiveMode.listening) {
      final surah = _resumeService.listeningLastSurah;
      final ayah = _resumeService.listeningLastAyah;
      if (surah == null) return '';
      return 'Surah $surah, Ayah $ayah';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    dev.log('🏗️ Building ResumeJourneyCard with lastMode: $_lastMode');

    if (_lastMode == null) {
      // Small debug indicator instead of full invisibility to help user identify it's there
      return const SizedBox.shrink(); // Reverting to hide for production-like feel but I'll add a log
    }

    final responsive = Responsive(context);
    final isDark = widget.isDark;

    return GestureDetector(
      onTap: _onNavigateToDetailedScreen,
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: responsive.sp(0)),
        padding: EdgeInsets.all(responsive.sp(20)),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                : [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(responsive.radius(24)),
          border: Border.all(
            color: isDark ? Colors.white10 : const Color(0xFF81C784),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black26
                  : const Color(0xFF81C784).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(responsive.sp(12)),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF059669).withOpacity(0.2)
                    : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _lastMode == ActiveMode.listening
                    ? Icons.headset_rounded
                    : FlutterIslamicIcons.quran,
                color: const Color(0xFF059669),
                size: responsive.iconSize(24),
              ),
            ),
            Gap(responsive.sp(16)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'resume_your_journey'.tr(),
                    style: TextStyle(
                      fontSize: responsive.fontSize(18),
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF2E7D32),
                    ),
                  ),
                  Gap(responsive.sp(4)),
                  Text(
                    '${_getModeName(_lastMode!)} • ${_getProgressText(_lastMode!)}',
                    style: TextStyle(
                      fontSize: responsive.fontSize(14),
                      color: isDark
                          ? Colors.grey[400]
                          : const Color(0xFF388E3C),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: isDark ? Colors.white54 : const Color(0xFF2E7D32),
              size: responsive.iconSize(16),
            ),
          ],
        ),
      ),
    );
  }
}
