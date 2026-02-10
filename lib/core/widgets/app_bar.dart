import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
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
                  filter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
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
    const activeColor = Color(0xFF059669);

    return GestureDetector(
      onTap: () {
        final newLang = isArabic ? 'en' : 'ar';
        widget.onLanguageChanged?.call(newLang);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        height: 36,
        width: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
          border: Border.all(
            color: activeColor.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            // Sliding indicator
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              left: isArabic ? 30 : 2,
              top: 2,
              child: Container(
                width: 24,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  color: activeColor,
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withValues(alpha: 0.35),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
            // Labels - EN always on left, ع always on right
            Positioned.fill(
              child: Row(
                textDirection: ui.TextDirection.ltr,
                children: [
                  Expanded(
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                          color: !isArabic
                              ? Colors.white
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.45)
                                    : Colors.black.withValues(alpha: 0.4)),
                        ),
                        child: const Text('EN'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'IBM Plex Sans Arabic',
                          color: isArabic
                              ? Colors.white
                              : (isDark
                                    ? Colors.white.withValues(alpha: 0.45)
                                    : Colors.black.withValues(alpha: 0.4)),
                        ),
                        child: const Text('ع'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeButton(bool isDark) {
    const activeColor = Color(0xFF059669);

    return GestureDetector(
      onTap: _handleThemeToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        width: 40,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.04),
          border: Border.all(
            color: activeColor.withValues(alpha: 0.25),
            width: 1,
          ),
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return RotationTransition(
                turns: Tween(begin: 0.0, end: 0.5).animate(animation),
                child: ScaleTransition(
                  scale: animation,
                  child: FadeTransition(opacity: animation, child: child),
                ),
              );
            },
            child: isDark
                ? Icon(
                    Icons.dark_mode_rounded,
                    key: const ValueKey('dark'),
                    size: 20,
                    color: activeColor.withValues(alpha: 0.9),
                  )
                : Icon(
                    Icons.light_mode_rounded,
                    key: const ValueKey('light'),
                    size: 20,
                    color: activeColor.withValues(alpha: 0.9),
                  ),
          ),
        ),
      ),
    );
  }
}
