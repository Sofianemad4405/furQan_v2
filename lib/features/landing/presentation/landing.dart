import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:flutter_animate/flutter_animate.dart';

import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/features/listening/data/datasources/reciters_data_source.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:gap/gap.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/ui/snackbar_helper.dart';

class LandingPage extends StatefulWidget {
  final VoidCallback onNext;
  final Function(bool) onThemeChanged;

  const LandingPage({
    super.key,
    required this.onNext,
    required this.onThemeChanged,
  });

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final PageController _pageController = PageController();
  int _currentStep = 0;
  final int _totalSteps = 3;

  // State
  String _selectedLang = 'en';
  bool _isDark = true;
  final TextEditingController _nameEnController = TextEditingController();
  final TextEditingController _nameArController = TextEditingController();

  final RecitersDataSource _dataSource = RecitersDataSource();
  List<Reciter> _reciters = [];
  List<Reciter> _filteredReciters = [];
  int _selectedReciterId = 1; // Default
  bool _isGridView = false; // Toggle between list and grid view

  // Colors
  final Color _slate950 = const Color(0xFF020617);
  final Color _slate50 = const Color(0xFFF8FAFC);
  final Color _emerald500 = const Color(0xFF10B981);
  final Color _slate400 = const Color(0xFF94A3B8);
  final Color _slate500 = const Color(0xFF64748B);

  @override
  void initState() {
    super.initState();
    _loadReciters();
    _isDark = sl<Prefs>().themeMode == "dark";

    // Initialize _selectedLang from saved prefs immediately so the first
    // build renders the correct toggle state before didChangeDependencies runs.
    final savedLocale = sl<Prefs>().locale;
    _selectedLang = savedLocale ?? 'en';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // FIX: Read the ACTUAL locale from EasyLocalization context
    // This is the single source of truth, avoiding sync issues with Intl
    final currentLocale = context.locale.languageCode;
    if (_selectedLang != currentLocale) {
      setState(() {
        _selectedLang = currentLocale;
      });
      // No need to reload reciters here as we now load all data once
      // The display logic will handle showing the correct language
    }
  }

  Future<void> _loadReciters() async {
    final reciters = await _dataSource.loadReciters();
    if (mounted) {
      setState(() {
        _reciters = reciters;
        _filteredReciters = reciters;
      });
    }
  }

  void _filterReciters(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredReciters = _reciters;
      } else {
        final lowerQuery = query.toLowerCase();
        _filteredReciters = _reciters.where((r) {
          return r.name.toLowerCase().contains(lowerQuery) ||
              r.nameAr.contains(query);
        }).toList();
      }
    });
  }

  Future<void> _saveAndNext() async {
    if (_currentStep < _totalSteps - 1) {
      // Check if on names step (step 1) and English name is empty
      if (_currentStep == 1) {
        // Validate English name is not empty
        if (_nameEnController.text.trim().isEmpty) {
          // Show error message
          SnackBarHelper.showSnackBarOnce(
            context,
            'landing_english_name_required'.tr(),
            content: Text(
              'landing_english_name_required'.tr(),
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans Arabic',
                color: Colors.white,
              ),
            ),
            backgroundColor: _isDark
                ? const Color(0xFF1E293B)
                : const Color(0xFF334155),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );
          return; // Don't proceed
        }

        // Validate English name contains only English characters
        final englishOnly = RegExp(r'^[a-zA-Z\s]+$');
        if (!englishOnly.hasMatch(_nameEnController.text)) {
          SnackBarHelper.showSnackBarOnce(
            context,
            'landing_english_name_validation'.tr(),
            content: Text(
              'landing_english_name_validation'.tr(),
              style: const TextStyle(
                fontFamily: 'IBM Plex Sans Arabic',
                color: Colors.white,
              ),
            ),
            backgroundColor: _isDark
                ? const Color(0xFF1E293B)
                : const Color(0xFF334155),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          );
          return; // Don't proceed
        }
      }

      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    } else {
      final prefs = sl<Prefs>();

      // Clear all previous data for integrity
      await prefs.clear(); // This will clear all SharedPreferences data

      // Now save the new user data
      await prefs.saveUserNameEn(_nameEnController.text);
      await prefs.saveUserNameAr(_nameArController.text);
      await prefs.saveListeningModeDefaultReciter(_selectedReciterId);
      await prefs.saveLanguage(_selectedLang == 'en' ? 'english' : 'arabic');
      await prefs.saveArabicFont('amiri'); // Force default
      await prefs.saveLandingShown(true); // Save landing shown flag LAST

      // Update LocaleCubit to sync locale immediately (saves to prefs and updates EasyLocalization)
      if (mounted) {
        await context.read<LocaleCubit>().changeLocale(context, _selectedLang);
      }

      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isDark ? _slate950 : _slate50;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final bottomPadding = isLandscape ? 12.0 : 24.0;
    final buttonVerticalPadding = isLandscape ? 10.0 : 16.0;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            LinearProgressIndicator(
              value: (_currentStep + 1) / _totalSteps,
              backgroundColor: _isDark ? Colors.white10 : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(_emerald500),
              minHeight: isLandscape ? 4 : 6,
            ).animate().fadeIn(duration: 600.ms),

            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) => setState(() => _currentStep = index),
                children: [
                  _buildPreferencesStep(),
                  _buildNamesStep(),
                  _buildReciterStep(),
                ],
              ),
            ),

            // Bottom Navigation - Responsive
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: bottomPadding,
                vertical: bottomPadding / 2,
              ),
              child: Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: OutlinedButton(
                          onPressed: () => _pageController.previousPage(
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeInOutCubic,
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: _emerald500),
                            foregroundColor: _emerald500,
                            padding: EdgeInsets.symmetric(
                              vertical: buttonVerticalPadding,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                isLandscape ? 12 : 16,
                              ),
                            ),
                          ),
                          child: Text(
                            "common_previous".tr(),
                            style: TextStyle(
                              fontFamily: 'IBM Plex Sans Arabic',
                              fontWeight: FontWeight.bold,
                              fontSize: isLandscape ? 14 : 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_currentStep > 0) const Gap(8),
                  Expanded(
                    flex: _currentStep > 0 ? 2 : 1,
                    child: ElevatedButton(
                      onPressed: _saveAndNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _emerald500,
                        foregroundColor: Colors.white,
                        elevation: 10,
                        shadowColor: _emerald500.withValues(alpha: 0.3),
                        padding: EdgeInsets.symmetric(
                          vertical: buttonVerticalPadding,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            isLandscape ? 12 : 16,
                          ),
                        ),
                      ),
                      child: Text(
                        _currentStep == _totalSteps - 1
                            ? "landing_finish".tr()
                            : "common_next".tr(),
                        style: TextStyle(
                          fontFamily: 'IBM Plex Sans Arabic',
                          fontWeight: FontWeight.bold,
                          fontSize: isLandscape ? 14 : 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().slideY(begin: 0.1, duration: 400.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesStep() {
    final subTextColor = _isDark ? _slate400 : _slate500;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _emerald500.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.tune_rounded, size: 40, color: _emerald500),
            ),
          ).animate().scale(delay: 200.ms),
          const SizedBox(height: 24),
          Text(
            "landing_header".tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'IBM Plex Sans Arabic',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDark ? Colors.white : Colors.black,
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
          Text(
            "landing_subheader".tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'IBM Plex Sans Arabic',
              fontSize: 14,
              color: subTextColor,
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 40),

          // Lang
          _buildCard(
            title: "landing_app_language".tr(),
            content: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _isDark ? Colors.black26 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildToggleOption(
                    text: "English",
                    isSelected: _selectedLang == 'en',
                    onTap: () {
                      setState(() => _selectedLang = 'en');
                      context.read<LocaleCubit>().changeLocale(context, 'en');
                      _loadReciters();
                    },
                  ),
                  _buildToggleOption(
                    text: "العربية",
                    isSelected: _selectedLang == 'ar',
                    onTap: () {
                      setState(() => _selectedLang = 'ar');
                      context.read<LocaleCubit>().changeLocale(context, 'ar');
                      _loadReciters();
                    },
                  ),
                ],
              ),
            ),
          ).animate().fadeIn(delay: 500.ms).slideX(begin: -0.1),

          const SizedBox(height: 24),

          // Theme
          _buildCard(
            title: "",
            content: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "landing_dark_mode".tr(),
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans Arabic',
                    fontWeight: FontWeight.bold,
                    color: _isDark ? Colors.white : Colors.black,
                  ),
                ),
                Switch(
                  value: _isDark,
                  onChanged: (val) {
                    setState(() => _isDark = val);
                    widget.onThemeChanged(val);
                  },
                  activeThumbColor: _emerald500,
                  activeTrackColor: _emerald500.withValues(alpha: 0.5),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1),

          const SizedBox(height: 24),

          // Theme
        ],
      ),
    );
  }

  Widget _buildNamesStep() {
    final subTextColor = _isDark ? _slate400 : _slate500;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Icon(Icons.person_pin_rounded, size: 80, color: _emerald500),
          ).animate().scale(),
          const SizedBox(height: 24),
          Text(
            "landing_welcome".tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'IBM Plex Sans Arabic',
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDark ? Colors.white : Colors.black,
            ),
          ),
          Text(
            "landing_welcome_sub".tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'IBM Plex Sans Arabic',
              fontSize: 14,
              color: subTextColor,
            ),
          ),
          const SizedBox(height: 40),
          _buildTextField(
            _nameEnController,
            "landing_name_en".tr(),
            Icons.language,
            hint: "Sofian Emad",
          ),
          const SizedBox(height: 20),
          _buildTextField(
            _nameArController,
            "landing_name_ar".tr(),
            Icons.edit_note,
            isAr: true,
            hint: "landing_optional".tr(),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildReciterStep() {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final isArabic = _selectedLang == 'ar';
    final textColor = _isDark ? Colors.white : Colors.black;
    final subTextColor = _isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(isLandscape ? 12.0 : 24.0),
          child: Column(
            children: [
              if (!isLandscape) ...[
                Text(
                  "landing_default_reciter".tr(),
                  style: TextStyle(
                    fontFamily: 'IBM Plex Sans Arabic',
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                onChanged: _filterReciters,
                style: TextStyle(color: _isDark ? Colors.white : Colors.black),
                decoration: InputDecoration(
                  hintText: "landing_search_reciter".tr(),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF10B981),
                  ),
                  filled: true,
                  fillColor: _isDark ? Colors.white10 : Colors.grey.shade100,
                  contentPadding: isLandscape
                      ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: isLandscape ? 8 : 12),
              // View toggle and count
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isArabic
                        ? "${_filteredReciters.length} قارئ"
                        : "${_filteredReciters.length} Reciters",
                    style: TextStyle(
                      color: subTextColor,
                      fontSize: 12,
                      fontFamily: "IBM Plex Sans Arabic",
                    ),
                  ),
                  // View toggle buttons
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildViewToggleButton(
                          icon: Icons.view_list_rounded,
                          isSelected: !_isGridView,
                          onTap: () => setState(() => _isGridView = false),
                          textColor: textColor,
                        ),
                        const SizedBox(width: 4),
                        _buildViewToggleButton(
                          icon: Icons.grid_view_rounded,
                          isSelected: _isGridView,
                          onTap: () => setState(() => _isGridView = true),
                          textColor: textColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: _isGridView
              ? _buildReciterGridView(
                  isArabic: isArabic,
                  textColor: textColor,
                  subTextColor: subTextColor,
                )
              : _buildReciterListView(
                  isArabic: isArabic,
                  textColor: textColor,
                  subTextColor: subTextColor,
                ),
        ),
      ],
    ).animate().fadeIn();
  }

  Widget _buildViewToggleButton({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color textColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? _emerald500 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isSelected ? Colors.white : textColor.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  List<Color> _getGradientColors(int id) {
    final gradients = [
      [const Color(0xFF667EEA), const Color(0xFF764BA2)],
      [const Color(0xFF11998E), const Color(0xFF38EF7D)],
      [const Color(0xFFFC466B), const Color(0xFF3F5EFB)],
      [const Color(0xFF834D9B), const Color(0xFFD04ED6)],
      [const Color(0xFF1A2980), const Color(0xFF26D0CE)],
      [const Color(0xFF4776E6), const Color(0xFF8E54E9)],
      [const Color(0xFFEB3349), const Color(0xFFF45C43)],
      [const Color(0xFF2C3E50), const Color(0xFF4CA1AF)],
      [const Color(0xFF8E2DE2), const Color(0xFF4A00E0)],
      [const Color(0xFF00B4DB), const Color(0xFF0083B0)],
    ];
    return gradients[id % gradients.length];
  }

  Widget _buildReciterListView({
    required bool isArabic,
    required Color textColor,
    required Color subTextColor,
  }) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: _filteredReciters.length,
      itemBuilder: (context, index) {
        final r = _filteredReciters[index];
        final isSelected = _selectedReciterId == r.id;
        final gradientColors = _getGradientColors(r.id);

        return GestureDetector(
          onTap: () => setState(() => _selectedReciterId = r.id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 90,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: gradientColors[0].withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Wave pattern
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    child: SizedBox(
                      width: 100,
                      child: CustomPaint(
                        size: const Size(100, 90),
                        painter: _WavePainter(
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                        child: Icon(
                          Icons.headphones_rounded,
                          size: 24,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          isArabic ? r.nameAr : r.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            fontFamily: "IBM Plex Sans Arabic",
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected)
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReciterGridView({
    required bool isArabic,
    required Color textColor,
    required Color subTextColor,
  }) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.85,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _filteredReciters.length,
      itemBuilder: (context, index) {
        final r = _filteredReciters[index];
        final isSelected = _selectedReciterId == r.id;
        final gradientColors = _getGradientColors(r.id);

        return GestureDetector(
          onTap: () => setState(() => _selectedReciterId = r.id),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: gradientColors[0].withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Wave pattern at bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    child: CustomPaint(
                      size: const Size(double.infinity, 60),
                      painter: _WavePainter(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Selection indicator
                      if (isSelected)
                        Align(
                          alignment: Alignment.topRight,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      const Spacer(),
                      // Headphone icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                        child: Icon(
                          Icons.headphones_rounded,
                          size: 24,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Name
                      Text(
                        isArabic ? r.nameAr : r.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          fontFamily: "IBM Plex Sans Arabic",
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard({required String title, required Widget content}) {
    final cardColor = _isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.white;
    final borderColor = _isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.grey.shade200;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: 'IBM Plex Sans Arabic',
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: _slate500,
              ),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: content,
        ),
      ],
    );
  }

  Widget _buildToggleOption({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? (_isDark ? Colors.white10 : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected && !_isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                    ),
                  ]
                : [],
          ),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: 'IBM Plex Sans Arabic',
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? (_isDark ? Colors.white : Colors.black)
                  : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool isAr = false,
    String? hint,
  }) {
    return TextField(
      controller: controller,
      textAlign: isAr ? TextAlign.right : TextAlign.left,
      textDirection: isAr ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      style: TextStyle(color: _isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: _slate500),
        hintText: hint ?? "",
        prefixIcon: Icon(icon, color: _emerald500),
        filled: true,
        fillColor: _isDark
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: _isDark ? Colors.white10 : Colors.grey.shade200,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: _isDark ? Colors.white10 : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: _emerald500, width: 2),
        ),
      ),
    );
  }
}

// Custom painter for wave decoration
class _WavePainter extends CustomPainter {
  final Color color;

  _WavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [color.withValues(alpha: 0), color],
      ).createShader(Offset.zero & size);

    final path = Path();
    path.moveTo(0, size.height * 0.6);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height * 0.4,
      size.width * 0.5,
      size.height * 0.6,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height * 0.8,
      size.width,
      size.height * 0.5,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);

    // Second wave
    final path2 = Path();
    path2.moveTo(0, size.height * 0.8);
    path2.quadraticBezierTo(
      size.width * 0.3,
      size.height * 0.6,
      size.width * 0.6,
      size.height * 0.8,
    );
    path2.quadraticBezierTo(
      size.width * 0.85,
      size.height,
      size.width,
      size.height * 0.7,
    );
    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    path2.close();

    canvas.drawPath(path2, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => color != oldDelegate.color;
}
