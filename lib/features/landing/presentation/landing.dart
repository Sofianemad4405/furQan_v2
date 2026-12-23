import 'package:furqan/core/design/furqan_tokens.dart';
import 'reciter_wave.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'package:flutter_animate/flutter_animate.dart';

import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:furqan/features/listening/domain/reciter_catalog.dart';
import 'package:furqan/features/listening/domain/entities/reciter.dart';
import 'package:gap/gap.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:ui' as ui;
import 'package:furqan/core/ui/snackbar_helper.dart';

part 'landing_reciters.dart';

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

  late final _dataSource = context.read<ReciterCatalog>();
  List<Reciter> _reciters = [];
  List<Reciter> _filteredReciters = [];
  int _selectedReciterId = 1; // Default
  bool _isGridView = false; // Toggle between list and grid view

  // Colors
  final Color _slate950 = const Color(0xFF020617);
  final Color _slate50 = const Color(0xFFF8FAFC);
  final Color _emerald500 = FurqanColors.emeraldBright;
  final Color _slate400 = FurqanColors.mist;
  final Color _slate500 = FurqanColors.inkSubtle;

  void _updateState(VoidCallback change) {
    if (mounted) setState(change);
  }

  @override
  void initState() {
    super.initState();
    _loadReciters();
    _isDark = context.read<Prefs>().themeMode == "dark";

    // Initialize _selectedLang from saved prefs immediately so the first
    // build renders the correct toggle state before didChangeDependencies runs.
    final savedLocale = context.read<Prefs>().locale;
    _selectedLang = savedLocale ?? 'en';
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameEnController.dispose();
    _nameArController.dispose();
    super.dispose();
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
                fontFamily: FurqanType.arabicFamily,
                color: Colors.white,
              ),
            ),
            backgroundColor: _isDark
                ? FurqanColors.nightRaised
                : const Color(0xFF334155),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(FurqanRadius.md),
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
                fontFamily: FurqanType.arabicFamily,
                color: Colors.white,
              ),
            ),
            backgroundColor: _isDark
                ? FurqanColors.nightRaised
                : const Color(0xFF334155),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(FurqanRadius.md),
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
      final prefs = context.read<Prefs>();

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
                              fontFamily: FurqanType.arabicFamily,
                              fontWeight: FontWeight.bold,
                              fontSize: isLandscape ? 14 : 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (_currentStep > 0) const Gap(FurqanSpace.sm),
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
                          fontFamily: FurqanType.arabicFamily,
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
      padding: const EdgeInsets.all(FurqanSpace.xl),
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
          const SizedBox(height: FurqanSpace.xl),
          Text(
            "landing_header".tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FurqanType.arabicFamily,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDark ? Colors.white : Colors.black,
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),
          Text(
            "landing_subheader".tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FurqanType.arabicFamily,
              fontSize: 14,
              color: subTextColor,
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 40),

          // Lang
          _buildCard(
            title: "landing_app_language".tr(),
            content: Container(
              padding: const EdgeInsets.all(FurqanSpace.xs),
              decoration: BoxDecoration(
                color: _isDark ? Colors.black26 : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(FurqanRadius.md),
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

          const SizedBox(height: FurqanSpace.xl),

          // Theme
          _buildCard(
            title: "",
            content: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "landing_dark_mode".tr(),
                  style: TextStyle(
                    fontFamily: FurqanType.arabicFamily,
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

          const SizedBox(height: FurqanSpace.xl),

          // Theme
        ],
      ),
    );
  }

  Widget _buildNamesStep() {
    final subTextColor = _isDark ? _slate400 : _slate500;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(FurqanSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Icon(Icons.person_pin_rounded, size: 80, color: _emerald500),
          ).animate().scale(),
          const SizedBox(height: FurqanSpace.xl),
          Text(
            "landing_welcome".tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FurqanType.arabicFamily,
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _isDark ? Colors.white : Colors.black,
            ),
          ),
          Text(
            "landing_welcome_sub".tr(),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FurqanType.arabicFamily,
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
                fontFamily: FurqanType.arabicFamily,
                fontSize: FurqanType.minimum,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: _slate500,
              ),
            ),
          ),
        Container(
          padding: const EdgeInsets.all(FurqanSpace.lg),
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
              fontFamily: FurqanType.arabicFamily,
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
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          borderSide: BorderSide(
            color: _isDark ? Colors.white10 : Colors.grey.shade200,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          borderSide: BorderSide(
            color: _isDark ? Colors.white10 : Colors.grey.shade200,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(FurqanRadius.lg),
          borderSide: BorderSide(color: _emerald500, width: 2),
        ),
      ),
    );
  }
}
