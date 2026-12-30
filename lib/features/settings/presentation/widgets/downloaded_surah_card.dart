import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/services/surah_download_service.dart';
import 'package:furqan/core/services/audio_cubit.dart';
import 'package:furqan/core/utils/localization_utils.dart';

class DownloadedSurahCard extends StatefulWidget {
  final DownloadedSurah surah;
  final bool isDark;
  final VoidCallback? onDelete;

  const DownloadedSurahCard({
    super.key,
    required this.surah,
    required this.isDark,
    this.onDelete,
  });

  @override
  State<DownloadedSurahCard> createState() => _DownloadedSurahCardState();
}

class _DownloadedSurahCardState extends State<DownloadedSurahCard> {
  static const _arabicNames = [
    'الفاتحة',
    'البقرة',
    'آل عمران',
    'النساء',
    'المائدة',
    'الأنعام',
    'الأعراف',
    'الأنفال',
    'التوبة',
    'يونس',
    'هود',
    'يوسف',
    'الرعد',
    'إبراهيم',
    'الحجر',
    'النحل',
    'الإسراء',
    'الكهف',
    'مريم',
    'طه',
    'الأنبياء',
    'الحج',
    'المؤمنون',
    'النور',
    'الفرقان',
    'الشعراء',
    'النمل',
    'القصص',
    'العنكبوت',
    'الروم',
    'لقمان',
    'السجدة',
    'الأحزاب',
    'سبإ',
    'فاطر',
    'يس',
    'الصافات',
    'ص',
    'الزمر',
    'غافر',
    'فصلت',
    'الشورى',
    'الزخرف',
    'الدخان',
    'الجاثية',
    'الأحقاف',
    'محمد',
    'الفتح',
    'الحجرات',
    'ق',
    'الذاريات',
    'الطور',
    'النجم',
    'القمر',
    'الرحمن',
    'الواقعة',
    'الحديد',
    'المجادلة',
    'الحشر',
    'الممتحنة',
    'الصف',
    'الجمعة',
    'المنافقون',
    'التغابن',
    'الطلاق',
    'التحريم',
    'الملك',
    'القلم',
    'الحاقة',
    'المعارج',
    'نوح',
    'الجن',
    'المزمل',
    'المدثر',
    'القيامة',
    'الإنسان',
    'المرسلات',
    'النبأ',
    'النازعات',
    'عبس',
    'التكوير',
    'الانفطار',
    'المطففين',
    'الانشقاق',
    'البروج',
    'الطارق',
    'الأعلى',
    'الغاشية',
    'الفجر',
    'البلد',
    'الشمس',
    'الليل',
    'الضحى',
    'الشرح',
    'التين',
    'العلق',
    'القدر',
    'البينة',
    'الزلزلة',
    'العاديات',
    'القارعة',
    'التكاثر',
    'العصر',
    'الهمزة',
    'الفيل',
    'قريش',
    'الماعون',
    'الكوثر',
    'الكافرون',
    'النصر',
    'المسد',
    'الإخلاص',
    'الفلق',
    'الناس',
  ];

  String _getSurahNameArabic(int surahNumber) {
    if (surahNumber >= 1 && surahNumber <= 114) {
      return _arabicNames[surahNumber - 1];
    }
    return '';
  }

  String _getFileSizeString() {
    try {
      final file = File(widget.surah.filePath);
      if (file.existsSync()) {
        final bytes = file.lengthSync();
        if (bytes < 1024) {
          return '$bytes B';
        }
        if (bytes < 1024 * 1024) {
          return '${(bytes / 1024).toStringAsFixed(1)} KB';
        }
        return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
      }
    } catch (_) {}
    return '';
  }

  void _togglePlayback() {
    final audioCubit = context.read<AudioCubit>();
    final currentState = audioCubit.state;

    // Check if this surah is currently playing
    final isThisSurahPlaying =
        currentState.currentSurahNumber == widget.surah.surahNumber &&
        currentState.audioType == AudioType.quran;

    if (isThisSurahPlaying && currentState.isPlaying) {
      // Pause if already playing
      audioCubit.pause();
    } else if (isThisSurahPlaying && !currentState.isPlaying) {
      // Resume if paused
      audioCubit.play();
    } else {
      // Load and play new surah from local file
      audioCubit.loadSurah(
        audioUrl: widget.surah.filePath,
        surahNumber: widget.surah.surahNumber,
        surahName: widget.surah.surahName,
        surahNameArabic: _getSurahNameArabic(widget.surah.surahNumber),
        reciterName: widget.surah.reciterName,
        autoPlay: true,
        isLocalFile: true,
      );
    }
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.locale.languageCode == 'ar';
    final surahNameArabic = _getSurahNameArabic(widget.surah.surahNumber);
    final fileSize = _getFileSizeString();

    return BlocBuilder<AudioCubit, AudioState>(
      builder: (context, audioState) {
        // Check if this surah is currently playing
        final isThisSurahPlaying =
            audioState.currentSurahNumber == widget.surah.surahNumber &&
            audioState.audioType == AudioType.quran;
        final isPlaying = isThisSurahPlaying && audioState.isPlaying;
        final isLoading = isThisSurahPlaying && audioState.isLoading;
        final position = isThisSurahPlaying
            ? audioState.position
            : Duration.zero;
        final duration = isThisSurahPlaying
            ? (audioState.duration ?? Duration.zero)
            : Duration.zero;
        final progress = duration.inMilliseconds > 0
            ? position.inMilliseconds / duration.inMilliseconds
            : 0.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(FurqanRadius.xl),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                decoration: BoxDecoration(
                  gradient: widget.isDark
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            const Color(0xFF6366F1).withValues(alpha: 0.15),
                            FurqanColors.night.withValues(alpha: 0.6),
                          ],
                        )
                      : LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white.withValues(alpha: 0.9),
                            Colors.white.withValues(alpha: 0.6),
                          ],
                        ),
                  borderRadius: BorderRadius.circular(FurqanRadius.xl),
                  border: Border.all(
                    color: widget.isDark
                        ? Colors.white.withValues(alpha: 0.15)
                        : Colors.black.withValues(alpha: 0.05),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.isDark
                          ? const Color(0xFF6366F1).withValues(alpha: 0.15)
                          : Colors.black.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(FurqanSpace.lg),
                      child: Row(
                        children: [
                          _buildSurahNumberBadge(context),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'سورة $surahNameArabic',
                                  style: TextStyle(
                                    fontFamily: 'Amiri',
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: widget.isDark
                                        ? Colors.white
                                        : FurqanColors.nightRaised,
                                    height: 1.3,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(FurqanSpace.xs),
                                      decoration: BoxDecoration(
                                        color: const Color(
                                          0xFF10B981,
                                        ).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: const Icon(
                                        Icons.mic_rounded,
                                        size: 12,
                                        color: FurqanColors.emeraldBright,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        widget.surah.reciterName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: FurqanType.caption,
                                          fontWeight: FontWeight.w500,
                                          color: widget.isDark
                                              ? Colors.white70
                                              : Colors.black54,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: FurqanSpace.sm),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    _buildStatusBadge(
                                      icon: Icons.cloud_done_rounded,
                                      label: isArabic ? 'محمّل' : 'Offline',
                                      color: FurqanColors.emeraldBright,
                                    ),
                                    if (fileSize.isNotEmpty)
                                      _buildStatusBadge(
                                        icon: Icons.storage_rounded,
                                        label: fileSize,
                                        color: widget.isDark
                                            ? Colors.blueGrey
                                            : Colors.blueGrey.shade600,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: FurqanSpace.md),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildPlayButton(isPlaying, isLoading),
                              const SizedBox(height: FurqanSpace.sm),
                              _buildDeleteButton(),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isThisSurahPlaying)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Column(
                          children: [
                            SliderTheme(
                              data: SliderThemeData(
                                trackHeight: 4,
                                thumbShape: const RoundSliderThumbShape(
                                  enabledThumbRadius: 6,
                                ),
                                overlayShape: const RoundSliderOverlayShape(
                                  overlayRadius: 12,
                                ),
                                activeTrackColor: FurqanColors.emeraldBright,
                                inactiveTrackColor: widget.isDark
                                    ? Colors.white.withValues(alpha: 0.1)
                                    : Colors.black.withValues(alpha: 0.08),
                                thumbColor: FurqanColors.emeraldBright,
                                overlayColor: const Color(
                                  0xFF10B981,
                                ).withValues(alpha: 0.2),
                              ),
                              child: Slider(
                                value: progress.clamp(0.0, 1.0),
                                onChanged: (value) {
                                  final newPosition = Duration(
                                    milliseconds:
                                        (value * duration.inMilliseconds)
                                            .round(),
                                  );
                                  context.read<AudioCubit>().seek(newPosition);
                                },
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(position),
                                  style: TextStyle(
                                    fontSize: FurqanType.minimum,
                                    fontWeight: FontWeight.w500,
                                    color: widget.isDark
                                        ? Colors.white54
                                        : Colors.black45,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  _formatDuration(duration),
                                  style: TextStyle(
                                    fontSize: FurqanType.minimum,
                                    fontWeight: FontWeight.w500,
                                    color: widget.isDark
                                        ? Colors.white54
                                        : Colors.black45,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSurahNumberBadge(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [FurqanColors.emeraldBright, FurqanColors.emerald],
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: FurqanColors.emeraldBright.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          localizeNumber(widget.surah.surahNumber, context),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(FurqanRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: FurqanSpace.xs),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayButton(bool isPlaying, bool isLoading) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [FurqanColors.emeraldBright, FurqanColors.emerald],
        ),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: FurqanColors.emeraldBright.withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _togglePlayback,
          borderRadius: BorderRadius.circular(21),
          child: Icon(
            isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteButton() {
    return GestureDetector(
      onTap: widget.onDelete,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: widget.isDark ? 0.15 : 0.08),
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.red.withValues(alpha: 0.2),
            width: 0.5,
          ),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: Colors.red.shade400,
          size: 16,
        ),
      ),
    );
  }
}
