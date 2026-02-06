import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

/// Modern Glassmorphic App Bar for Quran App
/// Matches the exact design from React/Tailwind ModernAppBar component
///
/// Features:
/// - Glassmorphism effect with backdrop blur
/// - Theme toggle (Light/Dark)
/// - Language selector with 5 languages
/// - Animated sparkle effects
/// - Gradient overlay
/// - Professional logo with Arabic letter
class ModernAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final bool showLanguageToggle;
  final VoidCallback? onMenuClick;
  final ValueChanged<bool>? onThemeChanged;
  final ValueChanged<String>? onLanguageChanged;
  final bool isDarkMode;
  final String currentLanguage;

  const ModernAppBar({
    super.key,
    this.title = 'FurQan',
    this.showLanguageToggle = true,
    this.onMenuClick,
    this.onThemeChanged,
    this.onLanguageChanged,
    this.isDarkMode = false,
    this.currentLanguage = 'en',
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  State<ModernAppBar> createState() => _ModernAppBarState();
}

class _ModernAppBarState extends State<ModernAppBar>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late AnimationController _sparkle1Controller;
  late AnimationController _sparkle2Controller;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }

  void _initAnimations() {
    _gradientController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _sparkle1Controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _sparkle2Controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _sparkle1Controller.dispose();
    _sparkle2Controller.dispose();
    super.dispose();
  }

  void _handleThemeToggle() {
    context.read<ThemeCubit>().toggleTheme();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, state) {
        final isDark = state == ThemeMode.dark;
        // Assuming Responsive class is available
        final responsive = Responsive(context);
        final topPadding = responsive.isLandscape ? 8.0 : 32.0;
        final appBarHeight = responsive.isLandscape ? 60.0 : 70.0;

        return Padding(
          padding: EdgeInsets.only(top: topPadding),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 500),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, -50 * (1 - value)),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: Container(
              height: appBarHeight,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isDark
                        ? const Color(0x1AFFFFFF) // white/10
                        : const Color(0x4DFFFFFF), // white/30
                    width: 1,
                  ),
                ),
              ),
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                  child: Stack(
                    children: [
                      // Animated Gradient Overlay
                      _buildGradientOverlay(),

                      // Sparkle Effects
                      _buildSparkles(),

                      // Main Content
                      _buildContent(isDark, responsive),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGradientOverlay() {
    return AnimatedBuilder(
      animation: _gradientController,
      builder: (context, child) {
        return Container(
          // decoration: BoxDecoration(
          //   gradient: LinearGradient(
          //     begin: Alignment(-1 + (_gradientController.value * 2), 0),
          //     end: Alignment(1 + (_gradientController.value * 2), 0),
          //     colors: widget.isDarkMode
          //         ? [
          //             const Color(0x0D10B981), // emerald-300/5
          //             const Color(0x0D14B8A6), // teal-300/5
          //             const Color(0x0D06B6D4), // cyan-300/5
          //           ]
          //         : [
          //             const Color(0x1A10B981), // emerald-400/10
          //             const Color(0x0D14B8A6), // teal-400/5
          //             const Color(0x1A06B6D4), // cyan-400/10
          //           ],
          //   ),
          // ),
        );
      },
    );
  }

  Widget _buildSparkles() {
    return Stack(
      children: [
        // Sparkle 1
        AnimatedBuilder(
          animation: _sparkle1Controller,
          builder: (context, child) {
            final scale =
                1.0 + 0.5 * math.sin(_sparkle1Controller.value * 2 * math.pi);
            final opacity =
                (0.6 + 0.4 * math.sin(_sparkle1Controller.value * 2 * math.pi))
                    .clamp(0.0, 1.0);

            return Positioned(
              top: 8,
              right: 64,
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: Color(0xFF10B981), // emerald-400
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          },
        ),

        // Sparkle 2
        AnimatedBuilder(
          animation: _sparkle2Controller,
          builder: (context, child) {
            final scale =
                1.0 + 1.0 * math.sin(_sparkle2Controller.value * 2 * math.pi);
            final opacity =
                (0.4 + 0.4 * math.sin(_sparkle2Controller.value * 2 * math.pi))
                    .clamp(0.0, 1.0);

            return Positioned(
              top: 16,
              left: 80,
              child: Opacity(
                opacity: opacity,
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 2,
                    height: 2,
                    decoration: const BoxDecoration(
                      color: Color(0xFF14B8A6), // teal-400
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildContent(bool isDark, Responsive responsive) {
    final isLandscape = responsive.isLandscape;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isLandscape ? 4 : 12,
      ),
      child: Row(
        children: [
          // Logo Section
          Expanded(
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 600),
              tween: Tween(begin: 0.0, end: 1.0),
              curve: Curves.easeOut,
              builder: (context, value, child) {
                return Transform.translate(
                  offset: Offset(-20 * (1 - value), 0),
                  child: Opacity(opacity: value, child: child),
                );
              },
              child: Row(
                children: [
                  // Logo
                  _buildLogo(isLandscape),
                  const SizedBox(width: 16),

                  // Title
                  _buildTitle(isDark, isLandscape),
                ],
              ),
            ),
          ),

          // Controls Section
          TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 600),
            tween: Tween(begin: 0.0, end: 1.0),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(20 * (1 - value), 0),
                child: Opacity(opacity: value, child: child),
              );
            },
            child: Row(
              children: [
                // Language Selector
                if (widget.showLanguageToggle) ...[
                  _buildLanguageButton(isDark),
                  const SizedBox(width: 12),
                ],

                // Theme Toggle
                _buildThemeButton(isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo(bool isLandscape) {
    final size = isLandscape ? 36.0 : 46.0;
    return GestureDetector(
      onTap: widget.onMenuClick,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          // boxShadow: [
          //   // BoxShadow(
          //   //   color: const Color(0xFF059669).withValues(alpha: 0.15),
          //   //   blurRadius: 6,
          //   //   offset: const Offset(0, 2),
          //   // ),
          // ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.asset(
            'assets/images/logo.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(bool isDark, bool isLandscape) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'home_app_bar_title'.tr(),
          style: TextStyle(
            fontSize: isLandscape ? 16 : 18,
            fontWeight: FontWeight.bold,
            color: isDark
                ? const Color(0xFFE5E7EB) // gray-200
                : const Color(0xFF1F2937), // gray-800
          ),
        ),
        if (!isLandscape)
          Text(
            'home_app_bar_subtitle'.tr(),
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? const Color(0xFF9CA3AF) // gray-400
                  : const Color(0xFF4B5563), // gray-600
            ),
          ),
      ],
    );
  }

  Widget _buildLanguageButton(bool isDark) {
    final isArabic = widget.currentLanguage == 'ar';
    const activeColor = Color(0xFF10B981); // Emerald green

    return GestureDetector(
      onTap: () {
        final newLang = isArabic ? 'en' : 'ar';
        widget.onLanguageChanged?.call(newLang);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.04),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.12)
                : Colors.black.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // English Option
            _buildLanguageOption(
              label: 'EN',
              isSelected: !isArabic,
              isDark: isDark,
              activeColor: activeColor,
            ),
            const SizedBox(width: 2),
            // Arabic Option
            _buildLanguageOption(
              label: 'ع',
              isSelected: isArabic,
              isDark: isDark,
              activeColor: activeColor,
              isArabic: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption({
    required String label,
    required bool isSelected,
    required bool isDark,
    required Color activeColor,
    bool isArabic = false,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      width: 36,
      height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: isSelected ? activeColor : Colors.transparent,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: activeColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Center(
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontSize: isArabic ? 14 : 12,
            fontWeight: FontWeight.w600,
            fontFamily: isArabic ? 'IBM Plex Sans Arabic' : null,
            color: isSelected
                ? Colors.white
                : (isDark
                      ? Colors.white.withValues(alpha: 0.5)
                      : Colors.black.withValues(alpha: 0.5)),
          ),
          child: Text(label),
        ),
      ),
    );
  }

  Widget _buildThemeButton(bool isDark) {
    return GestureDetector(
      onTap: _handleThemeToggle,
      child: Container(
        width: 50,
        height: 40,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.05),
          border: Border.all(
            color: isDark
                ? Colors.cyanAccent.withValues(alpha: 0.3)
                : Colors.orangeAccent.withValues(alpha: 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.cyanAccent.withValues(alpha: 0.1)
                  : Colors.orange.withValues(alpha: 0.1),
              blurRadius: 8,
              spreadRadius: 1,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Cosmic Background Effect
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              Colors.purple.withValues(alpha: 0.2),
                              Colors.blue.withValues(alpha: 0.2),
                            ]
                          : [
                              Colors.orange.withValues(alpha: 0.1),
                              Colors.yellow.withValues(alpha: 0.1),
                            ],
                    ),
                  ),
                ),
              ),

              // Stars/Sparkles for Dark Mode
              if (isDark) ...[
                Positioned(
                  top: 8,
                  left: 10,
                  child: _buildSimpleSparkle(2, 0.8),
                ),
                Positioned(
                  bottom: 10,
                  right: 12,
                  child: _buildSimpleSparkle(3, 0.6),
                ),
              ],

              // Icon with Scale/Rotate transition
              Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    );
                  },
                  child: isDark
                      ? Icon(
                          Icons.nightlight_round,
                          key: const ValueKey('moon'),
                          size: 20,
                          color: Colors.cyanAccent.withValues(alpha: 0.9),
                        )
                      : const Icon(
                          Icons.wb_sunny_rounded,
                          key: ValueKey('sun'),
                          size: 20,
                          color: Colors.orangeAccent,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSimpleSparkle(double size, double opacity) {
    return AnimatedBuilder(
      animation: _sparkle1Controller,
      builder: (context, child) {
        final glow =
            (opacity + 0.2 * math.sin(_sparkle1Controller.value * 2 * math.pi))
                .clamp(0.0, 1.0);
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: glow),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withValues(alpha: glow),
                blurRadius: 4,
              ),
            ],
          ),
        );
      },
    );
  }
}
