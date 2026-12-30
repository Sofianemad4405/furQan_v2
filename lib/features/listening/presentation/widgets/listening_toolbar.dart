import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../domain/entities/moshaf.dart';
import '../../domain/entities/reciter.dart';
import 'package:furqan/core/services/surah_download_service.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:furqan/core/ui/snackbar_helper.dart';

class ListeningToolbar extends StatefulWidget {
  const ListeningToolbar({
    super.key,
    required this.number,
    required this.title,
    required this.reciter,
    required this.moshaf,
    required this.openLyrics,
    required this.openSurahs,
    required this.downloads,
  });
  final int number;
  final String title;
  final Reciter? reciter;
  final Moshaf? moshaf;
  final VoidCallback openLyrics;
  final VoidCallback openSurahs;
  final SurahDownloadService downloads;

  @override
  State<ListeningToolbar> createState() => _ListeningToolbarState();
}

class _ListeningToolbarState extends State<ListeningToolbar> {
  bool _isDownloading = false;
  double _downloadProgress = 0;
  bool _isCurrentSurahDownloaded = false;

  @override
  void initState() {
    super.initState();
    widget.downloads.singleState.addListener(_onSingleStateChanged);
    _onSingleStateChanged();
    _checkIfSurahDownloaded();
  }

  @override
  void dispose() {
    widget.downloads.singleState.removeListener(_onSingleStateChanged);
    super.dispose();
  }

  void _onSingleStateChanged() {
    if (!mounted) return;
    final state = widget.downloads.singleState.value;
    final previousIsDownloading = _isDownloading;

    final isCurrentSurahDownloading =
        state.isDownloading &&
        state.surahNumber == widget.number &&
        state.reciterId == widget.reciter?.id &&
        state.moshafId == widget.moshaf?.id;

    setState(() {
      _isDownloading = isCurrentSurahDownloading;
      _downloadProgress = isCurrentSurahDownloading ? state.progress : 0.0;
    });

    if (previousIsDownloading && !isCurrentSurahDownloading) {
      _checkIfSurahDownloaded();
    }
  }

  Future<void> _checkIfSurahDownloaded() async {
    if (widget.reciter == null || widget.moshaf == null) {
      if (mounted) {
        setState(() => _isCurrentSurahDownloaded = false);
      }
      return;
    }

    final isDownloaded = await widget.downloads.isSurahDownloaded(
      surahNumber: widget.number,
      reciterId: widget.reciter!.id,
      moshafId: widget.moshaf!.id,
    );

    if (mounted) {
      setState(() => _isCurrentSurahDownloaded = isDownloaded);
    }
  }

  /// Download current surah for offline listening
  Future<void> _downloadCurrentSurah() async {
    if (widget.reciter == null || widget.moshaf == null) {
      _showErrorSnackbar(
        context.locale.languageCode == 'ar'
            ? 'يرجى اختيار قارئ أولاً'
            : 'Please select a reciter first',
      );
      return;
    }

    if (_isDownloading) return;

    final audioUrl = widget.moshaf!.getSurahAudioUrl(widget.number);
    if (audioUrl == null) {
      _showErrorSnackbar(
        context.locale.languageCode == 'ar'
            ? 'هذه السورة غير متوفرة'
            : 'This surah is not available',
      );
      return;
    }

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    final filePath = await widget.downloads.downloadSurah(
      audioUrl: audioUrl,
      surahNumber: widget.number,
      reciterId: widget.reciter!.id,
      moshafId: widget.moshaf!.id,
      reciterName: widget.reciter!.name,
      surahName: widget.title,
      // onProgress relies on _onSingleStateChanged globally now
    );

    if (mounted) {
      if (filePath != null) {
        _showSuccessSnackbar(
          context.locale.languageCode == 'ar'
              ? 'تم تحميل السورة بنجاح'
              : 'Surah downloaded successfully',
        );
      } else {
        _showErrorSnackbar(
          context.locale.languageCode == 'ar'
              ? 'فشل التحميل، يرجى المحاولة مرة أخرى'
              : 'Download failed, please try again',
        );
      }
    }
  }

  void _showErrorSnackbar(String message) => SnackBarHelper.showSnackBarOnce(
    context,
    message,
    backgroundColor: Colors.redAccent,
  );
  void _showSuccessSnackbar(String message) => SnackBarHelper.showSnackBarOnce(
    context,
    message,
    backgroundColor: FurqanColors.emerald,
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = context.locale.languageCode == 'ar';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: isDark ? Colors.white : Colors.black,
            ),
            onPressed: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text(
                    isArabic ? "وضع الاستماع" : "Listen",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  Text(
                    isArabic ? "استمع للسورة كاملة" : "Complete Surah",
                    style: TextStyle(
                      fontSize: FurqanType.minimum,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Download button
              if (_isDownloading)
                GestureDetector(
                  onTap: () {
                    widget.downloads.cancelDownload(
                      surahNumber: widget.number,
                      reciterId: widget.reciter!.id,
                      moshafId: widget.moshaf!.id,
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: _downloadProgress,
                            strokeWidth: 2.5,
                            backgroundColor: isDark
                                ? Colors.white24
                                : Colors.black12,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          Text(
                            '${(_downloadProgress * 100).toInt()}',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          // Overlay 'X' when pressed? No, just tap to cancel.
                        ],
                      ),
                    ),
                  ),
                )
              else if (_isCurrentSurahDownloaded)
                IconButton(
                  padding: const EdgeInsets.all(12.0),
                  tooltip: isArabic ? 'حذف' : 'Delete',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.red.shade400,
                    size: 24,
                  ),
                  onPressed: () async {
                    await widget.downloads.deleteSurah(
                      surahNumber: widget.number,
                      reciterId: widget.reciter!.id,
                      moshafId: widget.moshaf!.id,
                    );
                    _checkIfSurahDownloaded();
                  },
                )
              else
                IconButton(
                  icon: Icon(
                    Icons.download_rounded,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  tooltip: isArabic ? 'خيارات التحميل' : 'Download options',
                  onPressed: _downloadCurrentSurah,
                ),
              // Share / Copy audio button
              if (widget.reciter != null && widget.moshaf != null)
                IconButton(
                  icon: Icon(
                    Icons.share_rounded,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  tooltip: isArabic ? 'مشاركة الصوت' : 'Share audio',
                  onPressed: () => _showShareAudioSheet(isDark, isArabic),
                ),
              // Lyrics button
              IconButton(
                icon: Icon(
                  Icons.lyrics_rounded,
                  color: isDark ? Colors.white : Colors.black,
                ),
                tooltip: isArabic ? 'نص السورة' : 'Surah Text',
                onPressed: widget.openLyrics,
              ),
              // Playlist button
              IconButton(
                icon: Icon(
                  Icons.playlist_play_rounded,
                  color: isDark ? Colors.white : Colors.black,
                ),
                tooltip: isArabic ? 'قائمة السور' : 'Surah List',
                onPressed: widget.openSurahs,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showShareAudioSheet(bool isDark, bool isArabic) {
    final reciter = widget.reciter;
    final moshaf = widget.moshaf;
    if (reciter == null || moshaf == null) return;
    final url = moshaf.getSurahAudioUrl(widget.number);
    if (url == null || url.isEmpty) return;
    final surahTitle = widget.title;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? FurqanColors.night : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: FurqanSpace.lg),
                ListTile(
                  leading: const Icon(
                    Icons.audio_file_rounded,
                    color: FurqanColors.emeraldBright,
                  ),
                  title: Text(
                    isArabic
                        ? 'مشاركة ملف الصوت (MP3)'
                        : 'Share MP3 Audio File',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    isArabic
                        ? 'للاستخدام في المونتاج ومشاركة المقاطع'
                        : 'Ready for video editors and sharing',
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await _shareCurrentSurahAudioFile(
                      reciter: reciter,
                      moshaf: moshaf,
                      surahTitle: surahTitle,
                      isArabic: isArabic,
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.link_rounded,
                    color: Color(0xFF0EA5E9),
                  ),
                  title: Text(
                    isArabic
                        ? 'نسخ رابط الصوت المباشر'
                        : 'Copy Direct Audio Link',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await Clipboard.setData(ClipboardData(text: url));
                    if (!mounted) return;
                    SnackBarHelper.showSnackBarOnce(
                      context,
                      'audio_link_copied',
                      content: Text(
                        isArabic
                            ? 'تم نسخ رابط التلاوة'
                            : 'Audio link copied to clipboard',
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _shareCurrentSurahAudioFile({
    required Reciter reciter,
    required Moshaf moshaf,
    required String surahTitle,
    required bool isArabic,
  }) async {
    String? path = await widget.downloads.getDownloadedSurahPath(
      surahNumber: widget.number,
      reciterId: reciter.id,
      moshafId: moshaf.id,
    );
    if (!mounted) return;
    if (path == null) {
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'preparing_audio_share',
          content: Text(
            isArabic
                ? 'جاري تجهيز ملف الصوت للمشاركة...'
                : 'Preparing MP3 audio file for sharing...',
          ),
        );
      }
      final audioUrl = moshaf.getSurahAudioUrl(widget.number);
      if (audioUrl == null || audioUrl.isEmpty) return;
      path = await widget.downloads.downloadSurah(
        audioUrl: audioUrl,
        surahNumber: widget.number,
        reciterId: reciter.id,
        reciterName: reciter.name,
        moshafId: moshaf.id,
        surahName: surahTitle,
      );
      if (!mounted) return;
      _checkIfSurahDownloaded();
    }

    if (!mounted) return;
    if (path == null) {
      if (mounted) {
        SnackBarHelper.showSnackBarOnce(
          context,
          'audio_share_failed',
          content: Text(
            isArabic
                ? 'تعذّر تجهيز ملف الصوت للمشاركة'
                : 'Could not download audio file to share',
          ),
        );
      }
      return;
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: 'audio/mpeg')],
        text: '$surahTitle - ${reciter.name}',
      ),
    );
  }
}
