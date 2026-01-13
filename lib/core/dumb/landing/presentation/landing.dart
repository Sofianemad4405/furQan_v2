import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/core/themes/cubit/locale_cubit.dart';
import 'package:gap/gap.dart';
import 'package:provider/provider.dart';
import 'dart:ui' as ui;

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

  List<dynamic> _reciters = [];
  List<dynamic> _filteredReciters = [];
  int _selectedReciterId = 1; // Default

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
    _selectedLang = Intl.getCurrentLocale().split('_')[0];
  }

  Future<void> _loadReciters() async {
    final String response = await rootBundle.loadString(
      _selectedLang == 'ar'
          ? 'assets/quran/reciters_ar.json'
          : 'assets/quran/reciters_en.json',
    );
    final data = json.decode(response);
    setState(() {
      _reciters = data['reciters'];
      _filteredReciters = _reciters;
    });
  }

  void _filterReciters(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredReciters = _reciters;
      } else {
        _filteredReciters = _reciters
            .where(
              (r) => r['name'].toString().toLowerCase().contains(
                query.toLowerCase(),
              ),
            )
            .toList();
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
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
            ),
          );
          return; // Don't proceed
        }

        // Validate English name contains only English characters
        final englishOnly = RegExp(r'^[a-zA-Z\s]+$');
        if (!englishOnly.hasMatch(_nameEnController.text)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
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
      await prefs.saveReadingModeDefaultReciter(_selectedReciterId);
      await prefs.saveLocale(_selectedLang);
      await prefs.saveLanguage(_selectedLang == 'en' ? 'english' : 'arabic');
      await prefs.saveArabicFont('amiri'); // Force default
      await prefs.saveLandingShown(true); // Save landing shown flag LAST

      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isDark ? _slate950 : _slate50;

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
              minHeight: 6,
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

            // Bottom Navigation
            Padding(
              padding: const EdgeInsets.all(24),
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
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            "common_previous".tr(),
                            style: const TextStyle(
                              fontFamily: 'IBM Plex Sans Arabic',
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  const Gap(8),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _saveAndNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _emerald500,
                        foregroundColor: Colors.white,
                        elevation: 10,
                        shadowColor: _emerald500.withValues(alpha: 0.3),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _currentStep == _totalSteps - 1
                            ? "landing_finish".tr()
                            : "common_next".tr(),
                        style: const TextStyle(
                          fontFamily: 'IBM Plex Sans Arabic',
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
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
                  activeColor: _emerald500,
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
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
              TextField(
                onChanged: _filterReciters,
                style: TextStyle(color: _isDark ? Colors.white : Colors.black),
                decoration: InputDecoration(
                  hintText: "landing_search_reciter".tr(),
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: _isDark ? Colors.white10 : Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _filteredReciters.length,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemBuilder: (context, index) {
              final r = _filteredReciters[index];
              final isSelected = _selectedReciterId == r['id'];
              return GestureDetector(
                onTap: () => setState(() => _selectedReciterId = r['id']),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _emerald500.withValues(alpha: 0.1)
                        : (_isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.white),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? _emerald500 : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: _emerald500.withValues(alpha: 0.2),
                        child: Text(
                          r['letter'] ?? "",
                          style: TextStyle(color: _emerald500),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          r['name'],
                          style: TextStyle(
                            fontFamily: 'IBM Plex Sans Arabic',
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: _isDark ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(Icons.check_circle, color: _emerald500),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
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
