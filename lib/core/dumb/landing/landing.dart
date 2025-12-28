import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  // State
  String _selectedLang = 'en';
  String _selectedFont = 'Amiri';
  bool _isDark = true; // Default state matching the provided HTML

  // Colors (Matching Tailwind config)
  final Color _slate950 = const Color(0xFF020617);
  final Color _slate50 = const Color(0xFFF8FAFC);
  final Color _emerald500 = const Color(0xFF10B981);
  final Color _slate400 = const Color(0xFF94A3B8);
  final Color _slate500 = const Color(0xFF64748B);

  @override
  Widget build(BuildContext context) {
    final bgColor = _isDark ? _slate950 : _slate50;
    final textColor = _isDark ? Colors.white : const Color(0xFF0F172A);
    final subTextColor = _isDark ? _slate400 : _slate500;
    final cardColor = _isDark ? Colors.white.withOpacity(0.05) : Colors.white;
    final borderColor = _isDark
        ? Colors.white.withOpacity(0.05)
        : Colors.grey.shade200;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            LinearProgressIndicator(
              value: 0.5, // Step 1 of 2
              backgroundColor: _isDark ? Colors.white10 : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(_emerald500),
              minHeight: 6,
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 48,
                ),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- Header ---
                    Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: _emerald500.withOpacity(0.1),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _emerald500.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          size: 40,
                          color: _emerald500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      "Customize Experience",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Tailor the app to your reading comfort",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: subTextColor,
                      ),
                    ),
                    const SizedBox(height: 40),

                    // --- Language Section ---
                    _buildSectionContainer(
                      title: "APP LANGUAGE",
                      isDark: _isDark,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      textColor: subTextColor,
                      content: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: _isDark
                              ? Colors.black.withOpacity(0.2)
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            _buildToggleOption(
                              text: "English",
                              isSelected: _selectedLang == 'en',
                              onTap: () => setState(() => _selectedLang = 'en'),
                              isDark: _isDark,
                            ),
                            _buildToggleOption(
                              text: "العربية",
                              isSelected: _selectedLang == 'ar',
                              onTap: () => setState(() => _selectedLang = 'ar'),
                              isDark: _isDark,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Theme Section ---
                    _buildSectionContainer(
                      title: "",
                      isDark: _isDark,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      textColor: subTextColor,
                      content: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Dark Mode",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() => _isDark = !_isDark);
                              widget.onThemeChanged(_isDark);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 52,
                              height: 30,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: _isDark
                                    ? _emerald500
                                    : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Align(
                                alignment: _isDark
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- Font Section ---
                    _buildSectionContainer(
                      title: "QURAN FONT",
                      isDark: _isDark,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      textColor: subTextColor,
                      content: Row(
                        children: [
                          Expanded(
                            child: _buildFontOption(
                              label: "Amiri",
                              fontFamily: 'Amiri',
                              isSelected: _selectedFont == 'Amiri',
                              onTap: () =>
                                  setState(() => _selectedFont = 'Amiri'),
                              isDark: _isDark,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFontOption(
                              label: "Modern",
                              fontFamily: 'Inter', // Fallback or another font
                              isSelected: _selectedFont == 'Modern',
                              onTap: () =>
                                  setState(() => _selectedFont = 'Modern'),
                              isDark: _isDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // --- Bottom Button ---
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: widget.onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _emerald500,
                    foregroundColor: Colors.white,
                    elevation: 10,
                    shadowColor: _emerald500.withOpacity(0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    "Next",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widget for Section Containers
  Widget _buildSectionContainer({
    required String title,
    required bool isDark,
    required Color cardColor,
    required Color borderColor,
    required Color textColor,
    required Widget content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12, left: 4),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: textColor,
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

  // Helper Widget for Toggle Options (Language)
  Widget _buildToggleOption({
    required String text,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark
                      ? Colors.transparent
                      : Colors.white) // Adjust for visual depth
                : Colors.transparent,
            // If selected in light mode, give it a card look inside the switch
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected && !isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                    ),
                  ]
                : [],
            // Custom highlight for dark mode selection
            border: isSelected && isDark
                ? Border.all(color: Colors.white24)
                : Border.all(color: Colors.transparent),
          ),
          child: Text(
            text,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isSelected
                  ? (isDark ? Colors.white : const Color(0xFF0F172A))
                  : (isDark ? Colors.white54 : Colors.grey),
            ),
          ),
        ),
      ),
    );
  }

  // Helper Widget for Font Selection Cards
  Widget _buildFontOption({
    required String label,
    required String fontFamily,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? _emerald500.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? _emerald500
                : (isDark ? Colors.white10 : Colors.grey.shade200),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: isSelected || fontFamily == 'Amiri'
              ? GoogleFonts.getFont(
                  fontFamily == 'Amiri' ? 'Amiri' : 'Inter',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? _emerald500
                      : (isDark ? Colors.white60 : Colors.grey.shade600),
                )
              : GoogleFonts.inter(
                  // Fallback
                  fontSize: 16,
                  color: isDark ? Colors.white60 : Colors.grey.shade600,
                ),
        ),
      ),
    );
  }
}
