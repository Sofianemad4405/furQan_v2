import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/features/reading/domain/tafsir_downloads.dart';
import 'package:furqan/features/reading/domain/repo/verse_resources.dart';
import 'package:furqan/features/tafsir/domain/entities/tafsir_provider_entity.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';

/// Shared by the reader dialog and expanded search results.
class TafsirContent extends StatefulWidget {
  const TafsirContent({
    super.key,
    required this.surahNumber,
    required this.ayahNumber,
    required this.isDark,
    this.ayahText,
    this.initialProviderId,
  });

  final int surahNumber;
  final int ayahNumber;
  final bool isDark;
  final String? ayahText;
  final int? initialProviderId;

  @override
  State<TafsirContent> createState() => _TafsirContentState();
}

class _TafsirContentState extends State<TafsirContent> {
  int _revision = 0;
  List<TafsirProviderEntity> _availableTafsirs = [];
  int _selectedTafsirIndex = 0;
  bool _isLoading = false;
  VerseTafsirEntity? _currentTafsir;
  String? _errorMessage;

  // Download state
  late TafsirDownloads _localTafsirDataSource;
  late VerseResources _readingRepo;
  Map<int, bool> _downloadedStatus = {}; // index → is downloaded
  bool _isNotDownloaded = false;
  bool _isDownloading = false;
  double _downloadProgress = 0;

  String get _selectedProviderDisplayName {
    if (_availableTafsirs.isEmpty) return '';
    final p = _availableTafsirs[_selectedTafsirIndex];
    if (context.locale.languageCode == 'ar') return p.name ?? '';
    return (p.nameEn != null && p.nameEn!.isNotEmpty)
        ? p.nameEn!
        : (p.name ?? '');
  }

  @override
  void initState() {
    super.initState();
    _readingRepo = context.read<VerseResources>();
    _localTafsirDataSource = context.read<TafsirDownloads>();
    _initializeTafsir();
  }

  Future<void> _initializeTafsir() async {
    try {
      setState(() => _isLoading = true);

      final providers = await _readingRepo.getTafsirProviders();
      if (!mounted) return;

      if (providers.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'tafsir_no_providers'.tr();
        });
        return;
      }

      setState(() {
        _availableTafsirs = providers;
        final index = providers.indexWhere(
          (p) => p.id == widget.initialProviderId,
        );
        _selectedTafsirIndex = index < 0 ? 0 : index;
      });

      _loadDownloadedStatuses();

      await _loadTafsir();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'tafsir_error_loading'.tr();
      });
    }
  }

  Future<void> _loadDownloadedStatuses() async {
    final statuses = <int, bool>{};
    for (int i = 0; i < _availableTafsirs.length; i++) {
      if (!mounted) return;
      final info = _localTafsirDataSource.getTafsirInfoById(
        _availableTafsirs[i].id,
      );
      if (info != null) {
        try {
          statuses[i] = await _localTafsirDataSource.isTafsirDownloaded(
            info.fileName,
          );
        } on Exception {
          // An unavailable status icon should not prevent reading a book.
        }
      }
    }
    if (mounted) {
      setState(() => _downloadedStatus = {...statuses, ..._downloadedStatus});
    }
  }

  Future<void> _loadTafsir() async {
    if (_availableTafsirs.isEmpty) return;

    final revision = ++_revision;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentTafsir = null;
      _isNotDownloaded = false;
    });

    try {
      final provider = _availableTafsirs[_selectedTafsirIndex];
      final tafsir = await _readingRepo.getVerseTafsir(
        provider.id,
        widget.surahNumber,
        widget.ayahNumber,
      );

      if (!mounted || revision != _revision) return;
      setState(() {
        _currentTafsir = tafsir;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || revision != _revision) return;
      final notDownloaded = e is TafsirNotDownloaded;
      setState(() {
        _isLoading = false;
        _isNotDownloaded = notDownloaded;
        _errorMessage = notDownloaded
            ? null
            : 'tafsir_error_loading_content'.tr();
      });
    }
  }

  Future<void> _downloadCurrentTafsir() async {
    if (_availableTafsirs.isEmpty) return;
    final provider = _availableTafsirs[_selectedTafsirIndex];
    final info = _localTafsirDataSource.getTafsirInfoById(provider.id);
    if (info == null || _isDownloading) return;

    setState(() {
      _errorMessage = null;
      _isDownloading = true;
      _downloadProgress = 0;
      _isNotDownloaded = false;
    });

    try {
      await _localTafsirDataSource.downloadTafsir(
        info.id,
        onProgress: (p) {
          if (mounted) setState(() => _downloadProgress = p);
        },
      );
      if (!mounted) return;
      setState(() {
        _downloadedStatus[_selectedTafsirIndex] = true;
        _isDownloading = false;
      });
      await _loadTafsir();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isDownloading = false;
        _isNotDownloaded = true;
        _errorMessage = 'tafsir_download_failed'.tr();
      });
    }
  }

  void _onTafsirChanged(int? newIndex) {
    if (newIndex == null || newIndex == _selectedTafsirIndex) return;
    setState(() {
      _selectedTafsirIndex = newIndex;
      _isNotDownloaded = false;
      _isDownloading = false;
      _downloadProgress = 0;
    });
    _loadTafsir();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isArabic = context.locale.languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Tafsir Selector Dropdown
        if (_availableTafsirs.isNotEmpty) ...[
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.sp(16),
              vertical: responsive.sp(4),
            ),
            decoration: BoxDecoration(
              color: widget.isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(responsive.radius(12)),
              border: Border.all(
                color: FurqanColors.emerald.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedTafsirIndex,
                isExpanded: true,
                icon: const Icon(
                  Icons.arrow_drop_down_rounded,
                  color: FurqanColors.emerald,
                ),
                dropdownColor: widget.isDark
                    ? const Color(0xFF1A1A2E)
                    : Colors.white,
                style: TextStyle(
                  fontSize: responsive.fontSize(15),
                  fontWeight: FontWeight.w600,
                  color: widget.isDark ? Colors.white : Colors.black,
                  fontFamily: FurqanType.arabicFamily,
                ),
                items: List.generate(_availableTafsirs.length, (index) {
                  final provider = _availableTafsirs[index];
                  final displayName = isArabic
                      ? (provider.name ?? 'Unknown')
                      : (provider.nameEn != null && provider.nameEn!.isNotEmpty
                            ? provider.nameEn!
                            : (provider.name ?? 'Unknown'));
                  final isDownloaded = _downloadedStatus[index];
                  return DropdownMenuItem<int>(
                    value: index,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            displayName,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isDownloaded == false) ...[
                          SizedBox(width: responsive.sp(6)),
                          Icon(
                            Icons.cloud_download_outlined,
                            size: 16,
                            color: Colors.orange.shade400,
                          ),
                        ],
                      ],
                    ),
                  );
                }),
                onChanged: _isDownloading ? null : _onTafsirChanged,
              ),
            ),
          ),
          SizedBox(height: responsive.sp(20)),
        ],

        if (widget.ayahText != null) ...[
          Container(
            padding: EdgeInsets.all(responsive.sp(16)),
            decoration: BoxDecoration(
              color: widget.isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(responsive.radius(12)),
            ),
            child: Text(
              widget.ayahText!,
              style: TextStyle(
                fontSize: responsive.fontSize(20),
                height: 2.0,
                fontFamily: 'Amiri',
                color: widget.isDark ? Colors.white : Colors.black87,
              ),
              textDirection: ui.TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: responsive.sp(20)),
        ],
        if (_isLoading)
          Center(
            child: Padding(
              padding: EdgeInsets.all(responsive.sp(32)),
              child: const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(FurqanColors.emeraldBright),
              ),
            ),
          )
        else if (_isDownloading)
          _buildDownloadingState(responsive, isArabic)
        else if (_isNotDownloaded)
          _buildNotDownloadedState(responsive, isArabic)
        else if (_errorMessage != null)
          _buildErrorState(responsive)
        else if (_currentTafsir != null)
          _currentTafsir!.text.trim().isNotEmpty
              ? Container(
                  padding: EdgeInsets.all(responsive.sp(16)),
                  decoration: BoxDecoration(
                    color: widget.isDark
                        ? const Color(0xFF1A1A2E)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(responsive.radius(12)),
                    border: Border.all(
                      color: widget.isDark
                          ? Colors.white.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.05),
                    ),
                  ),
                  child: Text(
                    _currentTafsir!.text,
                    style: TextStyle(
                      fontSize: responsive.fontSize(16),
                      height: 2.0,
                      fontFamily: 'Amiri',
                      color: widget.isDark
                          ? Colors.white.withValues(alpha: 0.9)
                          : Colors.black87,
                    ),
                    textDirection:
                        _availableTafsirs[_selectedTafsirIndex].language == 'en'
                        ? ui.TextDirection.ltr
                        : ui.TextDirection.rtl,
                    textAlign: TextAlign.justify,
                  ),
                )
              : _buildEmptyTafsirState(responsive, isArabic),
      ],
    );
  }

  Widget _buildNotDownloadedState(Responsive responsive, bool isArabic) {
    return Container(
      padding: EdgeInsets.all(responsive.sp(24)),
      decoration: BoxDecoration(
        color: widget.isDark
            ? Colors.orange.withValues(alpha: 0.08)
            : Colors.orange.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(responsive.radius(16)),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.cloud_download_outlined,
            color: Colors.orange.shade400,
            size: 52,
          ),
          SizedBox(height: responsive.sp(12)),
          Text(
            'tafsir_not_downloaded'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: responsive.fontSize(16),
              fontWeight: FontWeight.bold,
              color: widget.isDark ? Colors.white : Colors.black87,
              fontFamily: FurqanType.arabicFamily,
            ),
          ),
          SizedBox(height: responsive.sp(6)),
          Text(
            _errorMessage ?? 'tafsir_not_downloaded_desc'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: responsive.fontSize(13),
              color: widget.isDark
                  ? Colors.white.withValues(alpha: 0.6)
                  : Colors.black54,
              fontFamily: FurqanType.arabicFamily,
            ),
          ),
          SizedBox(height: responsive.sp(20)),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _downloadCurrentTafsir,
              icon: const Icon(Icons.download_rounded, size: 20),
              label: Text(
                'tafsir_download_btn'.tr(),
                style: TextStyle(
                  fontSize: responsive.fontSize(15),
                  fontWeight: FontWeight.w600,
                  fontFamily: FurqanType.arabicFamily,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade600,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: responsive.sp(12)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(responsive.radius(12)),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadingState(Responsive responsive, bool isArabic) {
    return Container(
      padding: EdgeInsets.all(responsive.sp(24)),
      decoration: BoxDecoration(
        color: widget.isDark
            ? Colors.blue.withValues(alpha: 0.08)
            : Colors.blue.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(responsive.radius(16)),
        border: Border.all(color: Colors.blue.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.downloading_rounded,
            color: Colors.blue.shade400,
            size: 48,
          ),
          SizedBox(height: responsive.sp(12)),
          Text(
            'tafsir_lib_downloading'.tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: responsive.fontSize(15),
              fontWeight: FontWeight.w600,
              color: widget.isDark ? Colors.white : Colors.black87,
              fontFamily: FurqanType.arabicFamily,
            ),
          ),
          SizedBox(height: responsive.sp(16)),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _downloadProgress > 0 ? _downloadProgress : null,
              backgroundColor: widget.isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF3B82F6),
              ),
              minHeight: 6,
            ),
          ),
          if (_downloadProgress > 0) ...[
            SizedBox(height: responsive.sp(8)),
            Text(
              '${(_downloadProgress * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: responsive.fontSize(13),
                color: widget.isDark ? Colors.white54 : Colors.black45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorState(Responsive responsive) {
    return Container(
      padding: EdgeInsets.all(responsive.sp(20)),
      margin: EdgeInsets.symmetric(horizontal: responsive.sp(16)),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(responsive.radius(12)),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Colors.orange,
            size: 48,
          ),
          SizedBox(height: responsive.sp(12)),
          Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Responsive(context).fontSize(14),
              color: widget.isDark
                  ? Colors.white.withValues(alpha: 0.85)
                  : Colors.black87,
              fontFamily: FurqanType.arabicFamily,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTafsirState(Responsive responsive, bool isArabic) {
    final providerName = _selectedProviderDisplayName;
    return Container(
      padding: EdgeInsets.all(responsive.sp(24)),
      decoration: BoxDecoration(
        color: widget.isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(responsive.radius(12)),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.menu_book_rounded,
            color: widget.isDark ? Colors.white30 : Colors.black26,
            size: 48,
          ),
          SizedBox(height: responsive.sp(12)),
          Text(
            isArabic
                ? 'التفسير غير متوفر من هذا المصدر.'
                : 'Tafsir not available from this provider.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: responsive.fontSize(15),
              fontWeight: FontWeight.w600,
              color: widget.isDark
                  ? Colors.white.withValues(alpha: 0.7)
                  : Colors.black54,
              fontFamily: FurqanType.arabicFamily,
            ),
          ),
          if (providerName.isNotEmpty) ...[
            SizedBox(height: responsive.sp(6)),
            Text(
              providerName,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: responsive.fontSize(13),
                color: widget.isDark ? Colors.white38 : Colors.black38,
                fontFamily: FurqanType.arabicFamily,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
