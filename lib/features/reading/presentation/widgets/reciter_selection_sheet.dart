import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:furqan/features/reading/data/data_source/local/recitation_local_data_source.dart';

/// Shows a bottom sheet for reciter selection with download status indicators.
/// Returns the selected [LocalReciterInfo] or null if dismissed.
Future<LocalReciterInfo?> showReciterSelectionSheet(
  BuildContext context,
) async {
  late final recitationDataSource = context.read<RecitationLocalDataSource>();
  final isArabic = context.locale.languageCode == 'ar';
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final savedId = await recitationDataSource.getSavedReciterId();

  if (!context.mounted) return null;
  return showModalBottomSheet<LocalReciterInfo>(
    context: context,
    backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return _ReciterSelectionContent(
        recitationDataSource: recitationDataSource,
        isArabic: isArabic,
        isDark: isDark,
        savedReciterId: savedId,
      );
    },
  );
}

/// Resolves the reciter to use for playback:
/// - If a reciter is already saved, returns it directly.
/// - Otherwise shows the selection sheet.
/// Returns null if user dismisses without selecting.
Future<LocalReciterInfo?> getOrSelectReciter(BuildContext context) async {
  late final recitationDataSource = context.read<RecitationLocalDataSource>();
  final savedId = await recitationDataSource.getSavedReciterId();

  if (savedId != null) {
    final reciter = recitationDataSource.getReciterById(savedId);
    if (reciter != null) return reciter;
  }

  if (!context.mounted) return null;
  return showReciterSelectionSheet(context);
}

class _ReciterSelectionContent extends StatefulWidget {
  final RecitationLocalDataSource recitationDataSource;
  final bool isArabic;
  final bool isDark;
  final String? savedReciterId;

  const _ReciterSelectionContent({
    required this.recitationDataSource,
    required this.isArabic,
    required this.isDark,
    this.savedReciterId,
  });

  @override
  State<_ReciterSelectionContent> createState() =>
      _ReciterSelectionContentState();
}

class _ReciterSelectionContentState extends State<_ReciterSelectionContent> {
  Map<String, bool> _downloadStatus = {};

  /// null = idle, 0.0–1.0 = in-progress
  final Map<String, double> _downloadProgress = {};

  String _avatarLetter(LocalReciterInfo reciter) {
    final label = (widget.isArabic ? reciter.nameAr : reciter.nameEn).trim();
    if (label.isEmpty) return '?';
    return label.characters.first.toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    _loadDownloadStatus();
  }

  Future<void> _loadDownloadStatus() async {
    final status = <String, bool>{};
    for (final reciter in RecitationLocalDataSource.availableReciters) {
      status[reciter.id] = await widget.recitationDataSource
          .isReciterDownloaded(reciter.id);
    }
    if (mounted) {
      setState(() => _downloadStatus = status);
    }
  }

  Future<void> _selectReciter(LocalReciterInfo reciter) async {
    final isDownloaded = _downloadStatus[reciter.id] ?? false;

    if (!isDownloaded) {
      setState(() => _downloadProgress[reciter.id] = 0.0);
      try {
        await widget.recitationDataSource.downloadReciter(
          reciter.id,
          onProgress: (progress) {
            if (mounted) {
              setState(() => _downloadProgress[reciter.id] = progress);
            }
          },
        );
        if (mounted) {
          setState(() {
            _downloadStatus[reciter.id] = true;
            _downloadProgress.remove(reciter.id);
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() => _downloadProgress.remove(reciter.id));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.isArabic
                    ? 'فشل تحميل قاعدة بيانات القارئ'
                    : 'Failed to download reciter database',
              ),
            ),
          );
          return;
        }
      }
    }

    // Save selection and return
    await widget.recitationDataSource.saveSelectedReciter(reciter.id);
    if (mounted) {
      Navigator.pop(context, reciter);
    }
  }

  @override
  Widget build(BuildContext context) {
    const reciters = RecitationLocalDataSource.availableReciters;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: widget.isDark ? Colors.grey[600] : Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.isArabic ? 'اختر القارئ' : 'Select Reciter',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: widget.isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: reciters.length,
              itemBuilder: (context, index) {
                final reciter = reciters[index];
                final isDownloaded = _downloadStatus[reciter.id] ?? false;
                final isDownloading = _downloadProgress.containsKey(reciter.id);
                final isSaved = widget.savedReciterId == reciter.id;
                final progress = _downloadProgress[reciter.id];

                return Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSaved
                        ? const Color(0xFF059669).withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSaved
                          ? const Color(0xFF059669)
                          : Colors.transparent,
                      width: 1.4,
                    ),
                  ),
                  child: ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    leading: CircleAvatar(
                      backgroundColor: isSaved
                          ? const Color(0xFF059669)
                          : (widget.isDark
                                ? const Color(0xFF374151)
                                : const Color(0xFFE5E7EB)),
                      child: Text(
                        _avatarLetter(reciter),
                        style: TextStyle(
                          color: isSaved
                              ? Colors.white
                              : (widget.isDark
                                    ? Colors.white70
                                    : Colors.black54),
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    title: Text(
                      widget.isArabic ? reciter.nameAr : reciter.nameEn,
                      style: TextStyle(
                        color: widget.isDark ? Colors.white : Colors.black,
                        fontWeight: isSaved ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                    trailing: isDownloading
                        ? SizedBox(
                            width: 88,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: Colors.grey.withValues(
                                    alpha: 0.2,
                                  ),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                        Color(0xFF059669),
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${((progress ?? 0) * 100).toInt()}%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: widget.isDark
                                        ? Colors.white54
                                        : Colors.black45,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : isDownloaded
                        ? const Icon(
                            Icons.check_circle,
                            color: Color(0xFF059669),
                            size: 20,
                          )
                        : Icon(
                            Icons.cloud_download_outlined,
                            color: widget.isDark
                                ? Colors.white54
                                : Colors.black45,
                            size: 20,
                          ),
                    enabled: !isDownloading,
                    onTap: isDownloading ? null : () => _selectReciter(reciter),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
