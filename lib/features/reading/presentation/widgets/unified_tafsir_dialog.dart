import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/utils/responsive_ui.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/reading/data/repos/reading_repo.dart';
import 'package:furqan/features/tafsir/presentation/entities/tafsir_provider_entity.dart';
import 'package:furqan/core/entities/tafsir_entity.dart';

/// Unified Tafsir Dialog Widget
/// Used across the entire app for consistent tafsir display
/// Layout: Tafsir Selector → Ayah Text → Tafsir Content
class UnifiedTafsirDialog extends StatefulWidget {
  final int surahNumber;
  final int ayahNumber;
  final String ayahText;
  final String? surahNameArabic;
  final String? surahNameEnglish;
  final bool isDark;

  const UnifiedTafsirDialog({
    super.key,
    required this.surahNumber,
    required this.ayahNumber,
    required this.ayahText,
    this.surahNameArabic,
    this.surahNameEnglish,
    required this.isDark,
  });

  @override
  State<UnifiedTafsirDialog> createState() => _UnifiedTafsirDialogState();
}

class _UnifiedTafsirDialogState extends State<UnifiedTafsirDialog> {
  List<TafsirProviderEntity> _availableTafsirs = [];
  int _selectedTafsirIndex = 0;
  bool _isLoading = false;
  VerseTafsirEntity? _currentTafsir;
  String? _errorMessage;
  late ReadingRepo _readingRepo;

  String get _selectedProviderDisplayName {
    if (_availableTafsirs.isEmpty) return '';
    final p = _availableTafsirs[_selectedTafsirIndex];
    if (_isArabicLocale()) return p.name ?? '';
    return (p.nameEn != null && p.nameEn!.isNotEmpty) ? p.nameEn! : (p.name ?? '');
  }

  bool _isArabicLocale() {
    return _availableTafsirs.isNotEmpty && (_availableTafsirs.first.language == 'ar');
  }

  @override
  void initState() {
    super.initState();
    _readingRepo = sl<ReadingRepo>();
    _initializeTafsir();
  }

  Future<void> _initializeTafsir() async {
    try {
      setState(() => _isLoading = true);

      // Get available tafsir providers
      final providers = await _readingRepo.getTafsirProviders();

      if (providers.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'tafsir_no_providers'.tr();
        });
        return;
      }

      setState(() {
        _availableTafsirs = providers;
        _selectedTafsirIndex = 0;
      });

      // Load tafsir for the first provider
      await _loadTafsir();
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'tafsir_error_loading'.tr();
      });
    }
  }

  Future<void> _loadTafsir() async {
    if (_availableTafsirs.isEmpty) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _currentTafsir = null;
    });

    try {
      final provider = _availableTafsirs[_selectedTafsirIndex];
      final tafsir = await _readingRepo.getVerseTafsir(
        provider.id,
        widget.surahNumber,
        widget.ayahNumber,
      );

      setState(() {
        _currentTafsir = tafsir;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'tafsir_error_loading_content'.tr();
      });
    }
  }

  void _onTafsirChanged(int? newIndex) {
    if (newIndex == null || newIndex == _selectedTafsirIndex) return;
    setState(() {
      _selectedTafsirIndex = newIndex;
    });
    _loadTafsir();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final isArabic = context.locale.languageCode == 'ar';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
          maxWidth: 700,
        ),
        decoration: BoxDecoration(
          color: widget.isDark ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(responsive.radius(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: widget.isDark ? 0.5 : 0.15),
              blurRadius: 20,
              spreadRadius: 0,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with close button
            Container(
              padding: EdgeInsets.all(responsive.sp(20)),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF10B981), Color(0xFF059669)],
                ),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(responsive.radius(24)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'reading_tafsir'.tr(),
                          style: TextStyle(
                            fontSize: responsive.fontSize(20),
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                        ),
                        SizedBox(height: responsive.sp(4)),
                        Text(
                          '${widget.surahNameEnglish ?? widget.surahNameArabic ?? ''} - ${isArabic ? 'آية' : 'Verse'} ${widget.ayahNumber}',
                          style: TextStyle(
                            fontSize: responsive.fontSize(14),
                            color: Colors.white.withValues(alpha: 0.9),
                            fontFamily: 'IBM Plex Sans Arabic',
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    iconSize: 28,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(responsive.sp(20)),
                child: Column(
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
                          borderRadius: BorderRadius.circular(
                            responsive.radius(12),
                          ),
                          border: Border.all(
                            color: const Color(
                              0xFF059669,
                            ).withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _selectedTafsirIndex,
                            isExpanded: true,
                            icon: Icon(
                              Icons.arrow_drop_down_rounded,
                              color: const Color(0xFF059669),
                            ),
                            dropdownColor: widget.isDark
                                ? const Color(0xFF1A1A2E)
                                : Colors.white,
                            style: TextStyle(
                              fontSize: responsive.fontSize(15),
                              fontWeight: FontWeight.w600,
                              color: widget.isDark
                                  ? Colors.white
                                  : Colors.black,
                              fontFamily: 'IBM Plex Sans Arabic',
                            ),
                            items: List.generate(_availableTafsirs.length, (
                              index,
                            ) {
                              final provider = _availableTafsirs[index];
                              final displayName = isArabic
                                  ? (provider.name ?? 'Unknown')
                                  : (provider.nameEn != null &&
                                            provider.nameEn!.isNotEmpty
                                        ? provider.nameEn!
                                        : (provider.name ?? 'Unknown'));
                              return DropdownMenuItem<int>(
                                value: index,
                                child: Text(
                                  displayName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }),
                            onChanged: _onTafsirChanged,
                          ),
                        ),
                      ),
                      SizedBox(height: responsive.sp(20)),
                    ],

                    // 2. Ayah Text
                    Container(
                      padding: EdgeInsets.all(responsive.sp(16)),
                      decoration: BoxDecoration(
                        color: widget.isDark
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.black.withValues(alpha: 0.03),
                        borderRadius: BorderRadius.circular(
                          responsive.radius(12),
                        ),
                      ),
                      child: Text(
                        widget.ayahText,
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

                    // 3. Tafsir Content or Error
                    if (_isLoading)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(responsive.sp(32)),
                          child: CircularProgressIndicator(
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF10B981),
                            ),
                          ),
                        ),
                      )
                    else if (_errorMessage != null)
                      Container(
                        padding: EdgeInsets.all(responsive.sp(20)),
                        margin: EdgeInsets.symmetric(
                          horizontal: responsive.sp(16),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                            responsive.radius(12),
                          ),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: Colors.orange,
                              size: 48,
                            ),
                            SizedBox(height: responsive.sp(12)),
                            Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: responsive.fontSize(14),
                                color: widget.isDark
                                    ? Colors.white.withValues(alpha: 0.85)
                                    : Colors.black87,
                                fontFamily: 'IBM Plex Sans Arabic',
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (_currentTafsir != null)
                      _currentTafsir!.text.trim().isNotEmpty
                          ? Container(
                              padding: EdgeInsets.all(responsive.sp(16)),
                              decoration: BoxDecoration(
                                color: widget.isDark
                                    ? const Color(0xFF1A1A2E)
                                    : const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(
                                  responsive.radius(12),
                                ),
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
                                textDirection: ui.TextDirection.rtl,
                                textAlign: TextAlign.justify,
                              ),
                            )
                          : _buildEmptyTafsirState(responsive, isArabic),
                  ],
                ),
              ),
            ),

            // Footer with close button
            Padding(
              padding: EdgeInsets.all(responsive.sp(16)),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: responsive.sp(12)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(responsive.radius(12)),
                  ),
                ),
                child: Text(
                  'common_cancel'.tr(),
                  style: TextStyle(
                    fontSize: responsive.fontSize(16),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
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
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.2),
        ),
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
              fontFamily: 'IBM Plex Sans Arabic',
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
                fontFamily: 'IBM Plex Sans Arabic',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
