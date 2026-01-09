import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:furqan/core/themes/cubit/theme_cubit.dart';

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
  Size get preferredSize => const Size.fromHeight(80);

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
        return Padding(
          padding: const EdgeInsets.only(top: 32),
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
              height: 80,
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
                      _buildContent(isDark),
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

  Widget _buildContent(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                  _buildLogo(),
                  const SizedBox(width: 16),

                  // Title
                  _buildTitle(isDark),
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

  Widget _buildLogo() {
    return GestureDetector(
      onTap: widget.onMenuClick,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          'assets/images/logoo-removebg-preview.png',
          width: 60,
          height: 60,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildTitle(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'home_app_bar_title'.tr(),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDark
                ? const Color(0xFFE5E7EB) // gray-200
                : const Color(0xFF1F2937), // gray-800
          ),
        ),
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

    return GestureDetector(
      onTap: () {
        final newLang = isArabic ? 'en' : 'ar';
        widget.onLanguageChanged?.call(newLang);
      },
      child: Container(
        height: 40,
        width: 84,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.05),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.05),
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.2)
                  : Colors.grey.withValues(alpha: 0.1),
              blurRadius: 4,
            ),
          ],
        ),
        child: Stack(
          children: [
            // Glass Highlight
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 20,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.1),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
              ),
            ),
            // Sliding Indicator
            AnimatedPositioned(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutBack,
              left: isArabic ? 44 : 4,
              top: 4,
              child: Container(
                width: 36,
                height: 32,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF10B981), // Emerald
                      Color(0xFF0EA5E9), // Sky
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1,
                  ),
                ),
              ),
            ),
            // Text Labels
            Row(
              children: [
                Expanded(
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: !isArabic
                            ? Colors.white
                            : (isDark
                                  ? Colors.white.withValues(alpha: 0.5)
                                  : Colors.black.withValues(alpha: 0.5)),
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
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'IBM Plex Sans Arabic',
                        color: isArabic
                            ? Colors.white
                            : (isDark
                                  ? Colors.white.withValues(alpha: 0.5)
                                  : Colors.black.withValues(alpha: 0.5)),
                      ),
                      child: const Text('ع'),
                    ),
                  ),
                ),
              ],
            ),
          ],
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
                      : Icon(
                          Icons.wb_sunny_rounded,
                          key: const ValueKey('sun'),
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
