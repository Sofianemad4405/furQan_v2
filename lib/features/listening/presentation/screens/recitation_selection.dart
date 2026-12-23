import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';
import 'package:furqan/core/widgets/app_back_button.dart';
import 'package:furqan/core/services/surah_download_service.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:furqan/features/listening/domain/entities/moshaf.dart';
import 'package:furqan/features/listening/presentation/screens/listening_session.dart';
import 'package:furqan/features/listening/presentation/screens/reciter_selection.dart';

class RecitationSelectionPage extends StatefulWidget {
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
  State<RecitationSelectionPage> createState() =>
      _RecitationSelectionPageState();
}

class _RecitationSelectionPageState extends State<RecitationSelectionPage> {
  final _downloadService = SurahDownloadService.instance;
  bool _isBulkDownloading = false;
  int _bulkDownloadCurrent = 0;
  int _bulkDownloadTotal = 0;
  int? _downloadingMoshafId;
  Map<int, int> _downloadedMoshafSurahCounts = {};

  Future<void> _fetchDownloadedMoshafs() async {
    final downloads = await _downloadService.getDownloadedSurahs();
    final counts = <int, int>{};
    for (final d in downloads.where((d) => d.reciterId == widget.reciter.id)) {
      counts[d.moshafId] = (counts[d.moshafId] ?? 0) + 1;
    }
    
    if (mounted) {
      setState(() {
        _downloadedMoshafSurahCounts = counts;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _downloadService.bulkState.addListener(_onBulkStateChanged);
    _onBulkStateChanged();
    _fetchDownloadedMoshafs();
  }

  @override
  void dispose() {
    _downloadService.bulkState.removeListener(_onBulkStateChanged);
    super.dispose();
  }

  void _onBulkStateChanged() {
    if (!mounted) return;
    final state = _downloadService.bulkState.value;
    setState(() {
      _isBulkDownloading = state.isDownloading;
      _bulkDownloadCurrent = state.current;
      _bulkDownloadTotal = state.total;
      if (!state.isDownloading) {
        _downloadingMoshafId = null;
      }
    });
  }

  Future<void> _confirmDeleteAllSurahs(Moshaf moshaf) async {
    final isArabic = context.locale.languageCode == 'ar';
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: widget.isDark ? FurqanColors.night : Colors.white,
        title: Text(
          isArabic ? "حذف التلاوة" : "Delete Recitation",
          style: TextStyle(
            color: widget.isDark ? Colors.white : Colors.black,
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
          ),
        ),
        content: Text(
          isArabic
              ? "هل أنت متأكد من حذف جميع السور المحملة لهذا المصحف؟"
              : "Are you sure you want to delete all downloaded surahs for this recitation?",
          style: TextStyle(
            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
            fontFamily: isArabic ? FurqanType.arabicFamily : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(isArabic ? "إلغاء" : "Cancel", style: const TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(isArabic ? "حذف" : "Delete", style: const TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (result == true) {
      for (final s in moshaf.availableSurahs) {
        final num = int.tryParse(s);
        if (num != null) {
          await _downloadService.deleteSurah(
            surahNumber: num,
            reciterId: widget.reciter.id,
            moshafId: moshaf.id,
          );
        }
      }
      _fetchDownloadedMoshafs();
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          isArabic ? 'تم حذف التلاوة محليا' : 'Recitation deleted locally',
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        );
      }
    }
  }

  Future<void> _downloadAllSurahs(int moshafId) async {
    if (_isBulkDownloading) return;

    final isArabic = context.locale.languageCode == 'ar';
    final moshaf = widget.reciter.moshafList.firstWhere(
      (m) => m.id == moshafId,
    );

    setState(() {
      _downloadingMoshafId = moshafId;
    });

    // Build list of surahs that are available but not yet downloaded.
    final List<int> toDownload = [];
    for (final s in moshaf.availableSurahs) {
      final num = int.tryParse(s);
      if (num == null) continue;
      final already = await _downloadService.isSurahDownloaded(
        surahNumber: num,
        reciterId: widget.reciter.id,
        moshafId: moshaf.id,
      );
      if (!already) toDownload.add(num);
    }

    if (toDownload.isEmpty) {
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          isArabic
              ? 'جميع السور محملة بالفعل'
              : 'All surahs are already downloaded',
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        );
      }
      setState(() {
        _downloadingMoshafId = null;
      });
      return;
    }

    // load all surah meta dynamically or static map
    final surahNamesMap = <int, String>{};
    for (int i = 1; i <= 114; i++) {
      surahNamesMap[i] = "Surah $i"; // Default fallback
    }

    _downloadService.downloadAllSurahs(
      surahsToDownload: toDownload,
      reciterId: widget.reciter.id,
      moshafId: moshaf.id,
      reciterName: widget.reciter.name,
      surahNames: surahNamesMap,
      getAudioUrl: moshaf.getSurahAudioUrl,
      isArabic: isArabic,
      moshafName: moshaf.name,
      moshafNameAr: moshaf.nameAr,
      onComplete: (successCount) {
        if (mounted) {
          final cancelled =
              _downloadService.bulkState.value.isDownloading == false &&
              successCount < toDownload.length;
          if (cancelled) {
            SnackBarHelper.showSnackBarOnce(
              context,
              isArabic
                  ? 'تم إلغاء التحميل ($successCount محملة)'
                  : 'Download cancelled ($successCount downloaded)',
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            );
          } else {
            SnackBarHelper.showSnackBarOnce(
              context,
              isArabic
                  ? 'تم تحميل $successCount سورة بنجاح'
                  : '$successCount surahs downloaded successfully',
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            );
          }
          _fetchDownloadedMoshafs();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isDark
        ? const Color(0xFF020617)
        : const Color(0xFFF8FAFC);
    final cardColor = widget.isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white;
    final textColor = widget.isDark ? Colors.white : FurqanColors.night;
    final subTextColor = widget.isDark
        ? FurqanColors.mist
        : FurqanColors.inkSubtle;
    final borderColor = widget.isDark ? Colors.white10 : Colors.grey.shade200;

    final displayName = widget.reciter.getLocalizedName(
      context.locale.languageCode,
    );

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: AppBackButton(color: textColor),
        title: Text(
          "listening_select_recitation".tr(),
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontFamily: FurqanType.arabicFamily,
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
              padding: const EdgeInsets.all(FurqanSpace.lg),
              decoration: BoxDecoration(
                color: FurqanColors.emeraldBright.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: FurqanColors.emeraldBright.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: FurqanColors.emeraldBright,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      widget.reciter.letter,
                      style: const TextStyle(
                        fontSize: FurqanType.stat,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: FurqanSpace.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: TextStyle(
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
                                  currentSurahNumber: widget.currentSurahNumber,
                                  surahName: widget.surahName,
                                  surahNameArabic: widget.surahNameArabic,
                                  revelationPlace: widget.revelationPlace,
                                  totalAyahs: widget.totalAyahs,
                                  isDark: widget.isDark,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            "listening_change_reciter".tr(),
                            style: const TextStyle(
                              fontSize: FurqanType.caption,
                              fontWeight: FontWeight.w600,
                              color: FurqanColors.emeraldBright,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: FurqanSpace.xxl),
            if (_isBulkDownloading) ...[
              Text(
                context.locale.languageCode == 'ar'
                    ? "جاري التحميل... ($_bulkDownloadCurrent/$_bulkDownloadTotal)"
                    : "Downloading... ($_bulkDownloadCurrent/$_bulkDownloadTotal)",
                style: const TextStyle(
                  fontSize: FurqanType.caption,
                  fontWeight: FontWeight.bold,
                  color: FurqanColors.emerald,
                ),
              ),
              const SizedBox(height: FurqanSpace.md),
            ] else ...[
              Text(
                "listening_available_recitations".tr().toUpperCase(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: subTextColor,
                ),
              ),
              const SizedBox(height: FurqanSpace.md),
            ],

            // Recitations List
            Expanded(
              child: ListView.separated(
                itemCount: widget.reciter.moshafList.length,
                separatorBuilder: (ctx, i) => const SizedBox(height: FurqanSpace.md),
                itemBuilder: (context, index) {
                  final moshaf = widget.reciter.moshafList[index];
                  final isAvailable = moshaf.isSurahAvailable(
                    widget.currentSurahNumber,
                  );
                  final isThisDownloading = _downloadingMoshafId == moshaf.id;
                  final downloadedCount = _downloadedMoshafSurahCounts[moshaf.id] ?? 0;
                  final isFullyDownloaded = downloadedCount > 0 && downloadedCount >= moshaf.availableSurahs.length;
                  final isPartiallyDownloaded = downloadedCount > 0 && !isFullyDownloaded;

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isAvailable
                          ? () {
                              // Navigate to ListeningSessionScreen with selected reciter and moshaf
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ListeningSessionScreen(
                                    surahNumber: widget.currentSurahNumber,
                                    surahName: widget.surahName,
                                    surahNameArabic: widget.surahNameArabic,
                                    revelationPlace: widget.revelationPlace,
                                    totalAyahs: widget.totalAyahs,
                                    initialReciter: widget.reciter,
                                    initialMoshaf: moshaf,
                                  ),
                                ),
                                (route) => route.isFirst,
                              );
                            }
                          : null,
                      borderRadius: BorderRadius.circular(FurqanRadius.lg),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isAvailable
                              ? cardColor
                              : (widget.isDark
                                    ? Colors.white.withValues(alpha: 0.02)
                                    : Colors.grey.shade100),
                          borderRadius: BorderRadius.circular(FurqanRadius.lg),
                          border: Border.all(
                            color: isAvailable
                                ? borderColor
                                : (widget.isDark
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
                                    moshaf.getLocalizedName(
                                      context.locale.languageCode,
                                    ),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isAvailable
                                          ? textColor
                                          : subTextColor.withValues(alpha: 0.5),
                                    ),
                                  ),
                                  const SizedBox(height: FurqanSpace.xs),
                                  Text(
                                    isAvailable
                                        ? "listening_surahs_available".tr(
                                            namedArgs: {
                                              'count': moshaf.surahTotal
                                                  .toString(),
                                            },
                                          )
                                        : "listening_not_available_surah".tr(),
                                    style: TextStyle(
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
                            if (isAvailable && !_isBulkDownloading)
                              IconButton(
                                icon: Icon(
                                  isFullyDownloaded
                                      ? Icons.delete_outline_rounded
                                      : (isPartiallyDownloaded ? Icons.cloud_sync_rounded : Icons.cloud_download_rounded),
                                ),
                                onPressed: isFullyDownloaded
                                    ? () => _confirmDeleteAllSurahs(moshaf)
                                    : () => _downloadAllSurahs(moshaf.id),
                                color: isFullyDownloaded ? Colors.redAccent : FurqanColors.emerald,
                              ),
                            if (isThisDownloading && _isBulkDownloading)
                              Padding(
                                padding: const EdgeInsets.only(right: 12.0),
                                child: GestureDetector(
                                  onTap: () {
                                    _downloadService.cancelBulkDownload();
                                  },
                                  child: const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: FurqanColors.emerald,
                                    ),
                                  ),
                                ),
                              ),
                            Icon(
                              isAvailable
                                  ? Icons.arrow_forward_ios_rounded
                                  : Icons.block_rounded,
                              size: 16,
                              color: isAvailable
                                  ? FurqanColors.emeraldBright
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
