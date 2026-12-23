import 'package:furqan/core/design/furqan_tokens.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'package:furqan/core/services/update_service.dart';

import 'splash_painters.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _glowController;
  late AnimationController _patternController;

  // Phase 1: Background & Pattern fade in
  late Animation<double> _backgroundFade;
  late Animation<double> _patternOpacity;

  // Phase 2: Mushaf opening
  late Animation<double> _mushafScale;
  late Animation<double> _mushafOpening;
  late Animation<double> _pagesSpread;
  late Animation<double> _lightRays;

  // Phase 3: Logo & Title appearance
  late Animation<double> _titleOpacity;
  late Animation<double> _titleSlide;
  late Animation<double> _subtitleOpacity;
  late Animation<double> _subtitleSlide;

  // Continuous glow animation
  late Animation<double> _glowPulse;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();

    _startAnimation();

    // Check for app updates
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<UpdateService>().checkForUpdate(context);
    });
  }

  void _initializeAnimations() {
    // Main controller: 5 seconds total animation
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Continuous glow pulse
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    // Pattern rotation
    _patternController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    );

    // Phase 1: Background (0.0 - 0.15)
    _backgroundFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.15, curve: Curves.easeOut),
      ),
    );

    _patternOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.05, 0.25, curve: Curves.easeOut),
      ),
    );

    // Phase 2: Mushaf (0.1 - 0.55)
    _mushafScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.1, 0.35, curve: Curves.easeOutCubic),
      ),
    );

    _mushafOpening = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.2, 0.55, curve: Curves.easeInOutCubic),
      ),
    );

    _pagesSpread = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeOutQuart),
      ),
    );

    _lightRays = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.4, 0.7, curve: Curves.easeOut),
      ),
    );

    // Phase 3: Title (0.5 - 1.0)
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.6, 0.8, curve: Curves.easeOut),
      ),
    );

    _titleSlide = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.6, 0.85, curve: Curves.easeOutCubic),
      ),
    );

    _subtitleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.7, 0.9, curve: Curves.easeOut),
      ),
    );

    _subtitleSlide = Tween<double>(begin: 15.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.7, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    // Glow pulse
    _glowPulse = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  void _startAnimation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _patternController.repeat();
      _glowController.repeat(reverse: true);

      _mainController.forward().then((_) {
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) widget.onComplete();
        });
      });
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _glowController.dispose();
    _patternController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF020617)
          : const Color(0xFFF1F5F9),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _mainController,
          _glowController,
          _patternController,
        ]),
        builder: (context, child) {
          return Stack(
            children: [
              // Layer 1: Gradient Background
              _buildGradientBackground(isDark),

              // Layer 2: Subtle Islamic Pattern
              _buildIslamicPattern(isDark),

              // Layer 3: Light Rays emanating from center
              _buildLightRays(isDark),

              // Layer 4: Main Content
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Mushaf with opening animation
                    _buildMushaf(isDark),

                    const SizedBox(height: FurqanSpace.xl),

                    // Logo & Title
                    _buildLogoAndTitle(isDark),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGradientBackground(bool isDark) {
    return Opacity(
      opacity: _backgroundFade.value,
      child: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: isDark
                ? [
                    const Color(0xFF0A1628),
                    const Color(0xFF050D1A),
                    const Color(0xFF020617),
                  ]
                : [
                    const Color(0xFFFFFDF7),
                    const Color(0xFFF5F0E6),
                    const Color(0xFFE8E4D9),
                  ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
      ),
    );
  }

  Widget _buildIslamicPattern(bool isDark) {
    return Opacity(
      opacity: _patternOpacity.value * 0.08,
      child: AnimatedBuilder(
        animation: _patternController,
        builder: (context, child) {
          return Transform.rotate(
            angle: _patternController.value * 2 * math.pi * 0.02,
            child: CustomPaint(
              size: MediaQuery.of(context).size,
              painter: IslamicPatternPainter(
                color: isDark
                    ? FurqanColors.emeraldBright
                    : FurqanColors.emeraldInk,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLightRays(bool isDark) {
    if (_lightRays.value == 0) return const SizedBox.shrink();

    return Opacity(
      opacity: _lightRays.value * 0.3,
      child: CustomPaint(
        size: MediaQuery.of(context).size,
        painter: LightRaysPainter(
          progress: _lightRays.value,
          glowIntensity: _glowPulse.value,
          color: isDark ? FurqanColors.emeraldBright : FurqanColors.emerald,
        ),
      ),
    );
  }

  Widget _buildMushaf(bool isDark) {
    final baseColor = isDark
        ? FurqanColors.emeraldBright
        : FurqanColors.emeraldInk;

    return Transform.scale(
      scale: _mushafScale.value,
      child: SizedBox(
        width: 220,
        height: 180,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Glow behind Mushaf
            AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                return Container(
                  width: 160 * _glowPulse.value,
                  height: 160 * _glowPulse.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: baseColor.withValues(
                          alpha: 0.2 * _mushafOpening.value,
                        ),
                        blurRadius: 80,
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                );
              },
            ),

            // The Mushaf itself
            CustomPaint(
              size: const Size(200, 160),
              painter: MushafPainter(
                openingProgress: _mushafOpening.value,
                pagesProgress: _pagesSpread.value,
                baseColor: baseColor,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoAndTitle(bool isDark) {
    final primaryColor = isDark
        ? FurqanColors.emeraldBright
        : FurqanColors.emerald;

    final textColor = isDark
        ? const Color(0xFFF8FAFC)
        : FurqanColors.night;

    final subtitleColor = isDark
        ? FurqanColors.inkSubtle
        : FurqanColors.inkMuted;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // FurQan Title with gradient effect
        Opacity(
          opacity: _titleOpacity.value,
          child: Transform.translate(
            offset: Offset(0, _titleSlide.value),
            child: ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [textColor, primaryColor, textColor],
                stops: const [0.0, 0.5, 1.0],
              ).createShader(bounds),
              child: Text(
                'FurQan',
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: 48,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 6,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: primaryColor.withValues(alpha: 0.5),
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: FurqanSpace.md),

        // Subtitle - Tagline
        Opacity(
          opacity: _subtitleOpacity.value,
          child: Transform.translate(
            offset: Offset(0, _subtitleSlide.value),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: primaryColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
              ),
              child: Text(
                'THE CRITERION OF TRUTH',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Montserrat',
                  fontSize: FurqanType.minimum,
                  letterSpacing: 4,
                  fontWeight: FontWeight.w500,
                  color: subtitleColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
