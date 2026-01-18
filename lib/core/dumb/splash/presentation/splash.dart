import 'dart:math' as math;
import 'package:flutter/material.dart';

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
  }

  void _initializeAnimations() {
    // Main controller: 5 seconds total animation
    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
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
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );
  }

  void _startAnimation() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _patternController.repeat();
      _glowController.repeat(reverse: true);

      _mainController.forward().then((_) {
        Future.delayed(const Duration(milliseconds: 800), () {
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
      backgroundColor: isDark ? const Color(0xFF020617) : const Color(0xFFF1F5F9),
      body: AnimatedBuilder(
        animation: Listenable.merge([_mainController, _glowController, _patternController]),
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

                    const SizedBox(height: 24),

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
              painter: _IslamicPatternPainter(
                color: isDark
                    ? const Color(0xFF10B981)
                    : const Color(0xFF047857),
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
        painter: _LightRaysPainter(
          progress: _lightRays.value,
          glowIntensity: _glowPulse.value,
          color: isDark
              ? const Color(0xFF10B981)
              : const Color(0xFF059669),
        ),
      ),
    );
  }

  Widget _buildMushaf(bool isDark) {
    final baseColor = isDark
        ? const Color(0xFF10B981)
        : const Color(0xFF047857);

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
                        color: baseColor.withValues(alpha: 0.2 * _mushafOpening.value),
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
              painter: _MushafPainter(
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
        ? const Color(0xFF10B981)
        : const Color(0xFF059669);

    final textColor = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);

    final subtitleColor = isDark
        ? const Color(0xFF64748B)
        : const Color(0xFF475569);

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
                colors: [
                  textColor,
                  primaryColor,
                  textColor,
                ],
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

        const SizedBox(height: 12),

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
                  fontSize: 11,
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

/// Custom painter for the opening Mushaf - Realistic Quran book opening
class _MushafPainter extends CustomPainter {
  final double openingProgress;
  final double pagesProgress;
  final Color baseColor;
  final bool isDark;

  _MushafPainter({
    required this.openingProgress,
    required this.pagesProgress,
    required this.baseColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Colors
    final coverColor = isDark
        ? const Color(0xFF1A3652) // Deep blue-green for dark
        : const Color(0xFF1B4D3E); // Traditional green for light
    final pageColor = isDark
        ? const Color(0xFFF5F0E1)
        : const Color(0xFFFFFBF0);
    final pageShadow = isDark
        ? const Color(0xFFE8DFD0)
        : const Color(0xFFF0E6D3);
    const goldAccent = Color(0xFFD4AF37);
    const goldLight = Color(0xFFE8C252);

    // Book dimensions
    const double bookHeight = 120.0;
    const double coverWidth = 75.0;
    const double spineWidth = 12.0;

    // Opening progress affects the angle of pages
    final double maxOpenAngle = 0.85; // ~49 degrees max
    final double currentAngle = openingProgress * maxOpenAngle;

    // === LAYER 1: Draw shadow beneath the book ===
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.15 + (openingProgress * 0.1))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + bookHeight / 2 + 8),
        width: 100 + (openingProgress * 60),
        height: 20 + (openingProgress * 8),
      ),
      shadowPaint,
    );

    // === LAYER 2: Draw the spine (center binding) ===
    final spineGradient = LinearGradient(
      colors: [
        coverColor,
        Color.lerp(coverColor, Colors.black, 0.3)!,
        coverColor,
      ],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(Rect.fromCenter(
      center: center,
      width: spineWidth,
      height: bookHeight,
    ));

    final spinePath = Path();
    final spineTop = center.dy - bookHeight / 2;
    final spineBottom = center.dy + bookHeight / 2;
    
    // Curved spine shape
    spinePath.moveTo(center.dx - spineWidth / 2, spineTop + 3);
    spinePath.quadraticBezierTo(
      center.dx - spineWidth / 2 - 2, center.dy,
      center.dx - spineWidth / 2, spineBottom - 3,
    );
    spinePath.lineTo(center.dx + spineWidth / 2, spineBottom - 3);
    spinePath.quadraticBezierTo(
      center.dx + spineWidth / 2 + 2, center.dy,
      center.dx + spineWidth / 2, spineTop + 3,
    );
    spinePath.close();

    canvas.drawPath(spinePath, Paint()..shader = spineGradient);

    // Spine gold decorative lines
    if (openingProgress > 0.1) {
      final spineDecorPaint = Paint()
        ..color = goldAccent.withValues(alpha: 0.6 * openingProgress)
        ..strokeWidth = 0.8
        ..style = PaintingStyle.stroke;
      
      canvas.drawLine(
        Offset(center.dx, spineTop + 15),
        Offset(center.dx, spineTop + 25),
        spineDecorPaint,
      );
      canvas.drawLine(
        Offset(center.dx, spineBottom - 15),
        Offset(center.dx, spineBottom - 25),
        spineDecorPaint,
      );
    }

    // === LAYER 3: Draw LEFT page spread (multiple curved pages) ===
    _drawPageSpread(
      canvas: canvas,
      center: center,
      bookHeight: bookHeight,
      coverWidth: coverWidth,
      spineWidth: spineWidth,
      openingProgress: openingProgress,
      pagesProgress: pagesProgress,
      pageColor: pageColor,
      pageShadow: pageShadow,
      coverColor: coverColor,
      goldAccent: goldAccent,
      goldLight: goldLight,
      isLeft: true,
      angle: currentAngle,
      isDark: isDark,
    );

    // === LAYER 4: Draw RIGHT page spread ===
    _drawPageSpread(
      canvas: canvas,
      center: center,
      bookHeight: bookHeight,
      coverWidth: coverWidth,
      spineWidth: spineWidth,
      openingProgress: openingProgress,
      pagesProgress: pagesProgress,
      pageColor: pageColor,
      pageShadow: pageShadow,
      coverColor: coverColor,
      goldAccent: goldAccent,
      goldLight: goldLight,
      isLeft: false,
      angle: currentAngle,
      isDark: isDark,
    );

    // === LAYER 5: Central glow when opening ===
    if (openingProgress > 0.3) {
      final glowOpacity = ((openingProgress - 0.3) / 0.7) * 0.15;
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            baseColor.withValues(alpha: glowOpacity),
            baseColor.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: 60));
      
      canvas.drawCircle(center, 50, glowPaint);
    }
  }

  void _drawPageSpread({
    required Canvas canvas,
    required Offset center,
    required double bookHeight,
    required double coverWidth,
    required double spineWidth,
    required double openingProgress,
    required double pagesProgress,
    required Color pageColor,
    required Color pageShadow,
    required Color coverColor,
    required Color goldAccent,
    required Color goldLight,
    required bool isLeft,
    required double angle,
    required bool isDark,
  }) {
    final direction = isLeft ? -1.0 : 1.0;
    
    // Page dimensions change with opening
    final pageWidth = coverWidth * (0.3 + (openingProgress * 0.7));
    final pageCurve = 15.0 * openingProgress; // How much pages curve
    
    // Number of visible page layers
    const int pageCount = 5;

    // Draw pages from back to front
    for (int i = pageCount - 1; i >= 0; i--) {
      final pageOffset = i * 2.0;
      final pageOpacity = 1.0 - (i * 0.15);
      
      // Each page has slightly different curve
      final individualCurve = pageCurve * (1.0 - (i * 0.1));
      final individualWidth = pageWidth - pageOffset;
      
      // Create curved page path (like real Quran pages)
      final pagePath = Path();
      
      final pageStartX = center.dx + (direction * spineWidth / 2);
      final pageEndX = pageStartX + (direction * individualWidth);
      final pageTop = center.dy - bookHeight / 2 + 6 + pageOffset;
      final pageBottom = center.dy + bookHeight / 2 - 6 - pageOffset;
      
      // The curve control point - makes pages bow outward naturally
      final curveControlX = pageEndX + (direction * individualCurve);
      final curveControlY = center.dy;

      // Start at spine
      pagePath.moveTo(pageStartX, pageTop);
      
      // Top edge curves outward slightly
      pagePath.quadraticBezierTo(
        pageStartX + (direction * individualWidth * 0.5),
        pageTop - (2 * openingProgress),
        pageEndX,
        pageTop + 3,
      );
      
      // Outer edge curves like a real page
      pagePath.quadraticBezierTo(
        curveControlX,
        curveControlY,
        pageEndX,
        pageBottom - 3,
      );
      
      // Bottom edge
      pagePath.quadraticBezierTo(
        pageStartX + (direction * individualWidth * 0.5),
        pageBottom + (2 * openingProgress),
        pageStartX,
        pageBottom,
      );
      
      // Inner edge (along spine) - slight curve inward
      pagePath.quadraticBezierTo(
        pageStartX - (direction * 2),
        curveControlY,
        pageStartX,
        pageTop,
      );
      
      pagePath.close();

      // Page gradient - makes it look 3D
      final pageGradient = LinearGradient(
        begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
        end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
        colors: [
          pageColor.withValues(alpha: pageOpacity),
          pageShadow.withValues(alpha: pageOpacity * 0.9),
          pageColor.withValues(alpha: pageOpacity * 0.95),
        ],
        stops: const [0.0, 0.3, 1.0],
      ).createShader(Rect.fromLTRB(
        isLeft ? pageEndX : pageStartX,
        pageTop,
        isLeft ? pageStartX : pageEndX,
        pageBottom,
      ));

      canvas.drawPath(pagePath, Paint()..shader = pageGradient);

      // Page edge shadow
      if (i == 0) {
        final edgePaint = Paint()
          ..color = (isDark ? Colors.black26 : Colors.black12)
          ..strokeWidth = 0.5
          ..style = PaintingStyle.stroke;
        canvas.drawPath(pagePath, edgePaint);
      }
    }

    // Draw text lines on the front page (simulating Arabic Quran text)
    if (openingProgress > 0.4 && pagesProgress > 0.2) {
      final textOpacity = ((pagesProgress - 0.2) / 0.8).clamp(0.0, 1.0) * 0.4;
      
      _drawQuranTextLines(
        canvas: canvas,
        center: center,
        pageWidth: pageWidth,
        bookHeight: bookHeight,
        spineWidth: spineWidth,
        isLeft: isLeft,
        opacity: textOpacity,
        isDark: isDark,
      );
    }

    // Draw cover on top (rotated based on opening)
    canvas.save();
    
    // Rotation pivot point is at the spine edge
    final pivotX = center.dx + (direction * spineWidth / 2);
    canvas.translate(pivotX, center.dy);
    canvas.rotate(direction * angle);
    canvas.translate(-pivotX, -center.dy);

    // Cover path with rounded corners
    final coverPath = Path();
    final coverStartX = pivotX;
    final coverEndX = coverStartX + (direction * coverWidth);
    final coverTop = center.dy - bookHeight / 2;
    final coverBottom = center.dy + bookHeight / 2;
    const cornerRadius = 4.0;

    if (isLeft) {
      coverPath.moveTo(coverStartX, coverTop + cornerRadius);
      coverPath.lineTo(coverStartX, coverBottom - cornerRadius);
      coverPath.quadraticBezierTo(coverStartX, coverBottom, coverStartX - cornerRadius, coverBottom);
      coverPath.lineTo(coverEndX + cornerRadius, coverBottom);
      coverPath.quadraticBezierTo(coverEndX, coverBottom, coverEndX, coverBottom - cornerRadius);
      coverPath.lineTo(coverEndX, coverTop + cornerRadius);
      coverPath.quadraticBezierTo(coverEndX, coverTop, coverEndX + cornerRadius, coverTop);
      coverPath.lineTo(coverStartX - cornerRadius, coverTop);
      coverPath.quadraticBezierTo(coverStartX, coverTop, coverStartX, coverTop + cornerRadius);
    } else {
      coverPath.moveTo(coverStartX, coverTop + cornerRadius);
      coverPath.lineTo(coverStartX, coverBottom - cornerRadius);
      coverPath.quadraticBezierTo(coverStartX, coverBottom, coverStartX + cornerRadius, coverBottom);
      coverPath.lineTo(coverEndX - cornerRadius, coverBottom);
      coverPath.quadraticBezierTo(coverEndX, coverBottom, coverEndX, coverBottom - cornerRadius);
      coverPath.lineTo(coverEndX, coverTop + cornerRadius);
      coverPath.quadraticBezierTo(coverEndX, coverTop, coverEndX - cornerRadius, coverTop);
      coverPath.lineTo(coverStartX + cornerRadius, coverTop);
      coverPath.quadraticBezierTo(coverStartX, coverTop, coverStartX, coverTop + cornerRadius);
    }
    coverPath.close();

    // Cover gradient
    final coverGradient = LinearGradient(
      begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
      end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
      colors: [
        Color.lerp(coverColor, Colors.black, 0.1)!,
        coverColor,
        Color.lerp(coverColor, Colors.white, 0.05)!,
      ],
      stops: const [0.0, 0.4, 1.0],
    ).createShader(Rect.fromLTRB(
      math.min(coverStartX, coverEndX),
      coverTop,
      math.max(coverStartX, coverEndX),
      coverBottom,
    ));

    canvas.drawPath(coverPath, Paint()..shader = coverGradient);

    // Gold decorative frame on cover
    final frameMargin = 8.0;
    final framePath = Path();
    final frameLeft = math.min(coverStartX, coverEndX) + frameMargin;
    final frameRight = math.max(coverStartX, coverEndX) - frameMargin;
    final frameTop = coverTop + frameMargin;
    final frameBottom = coverBottom - frameMargin;

    framePath.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTRB(frameLeft, frameTop, frameRight, frameBottom),
      const Radius.circular(2),
    ));

    final framePaint = Paint()
      ..shader = LinearGradient(
        colors: [goldAccent, goldLight, goldAccent],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTRB(frameLeft, frameTop, frameRight, frameBottom))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    canvas.drawPath(framePath, framePaint);

    // Inner decorative pattern
    final innerFramePath = Path();
    innerFramePath.addRRect(RRect.fromRectAndRadius(
      Rect.fromLTRB(frameLeft + 6, frameTop + 6, frameRight - 6, frameBottom - 6),
      const Radius.circular(1),
    ));
    
    final innerFramePaint = Paint()
      ..color = goldAccent.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    
    canvas.drawPath(innerFramePath, innerFramePaint);

    // Central decorative element on cover
    final decorCenterX = (coverStartX + coverEndX) / 2;
    final decorCenterY = center.dy;
    
    // Diamond shape
    final decorPath = Path();
    decorPath.moveTo(decorCenterX, decorCenterY - 15);
    decorPath.lineTo(decorCenterX + 10, decorCenterY);
    decorPath.lineTo(decorCenterX, decorCenterY + 15);
    decorPath.lineTo(decorCenterX - 10, decorCenterY);
    decorPath.close();
    
    canvas.drawPath(decorPath, Paint()
      ..color = goldAccent.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0);

    // Small circle in center of diamond
    canvas.drawCircle(
      Offset(decorCenterX, decorCenterY),
      3,
      Paint()..color = goldAccent.withValues(alpha: 0.5),
    );

    canvas.restore();
  }

  void _drawQuranTextLines({
    required Canvas canvas,
    required Offset center,
    required double pageWidth,
    required double bookHeight,
    required double spineWidth,
    required bool isLeft,
    required double opacity,
    required bool isDark,
  }) {
    final direction = isLeft ? -1.0 : 1.0;
    final textColor = (isDark ? Colors.grey[700]! : Colors.grey[500]!)
        .withValues(alpha: opacity);
    
    final textPaint = Paint()
      ..color = textColor
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final startX = center.dx + (direction * (spineWidth / 2 + 10));
    final endX = center.dx + (direction * (spineWidth / 2 + pageWidth - 15));
    
    // Draw lines that simulate Arabic text (right-to-left feel)
    for (int line = 0; line < 8; line++) {
      final y = center.dy - 40 + (line * 11);
      
      // Vary line lengths to simulate text
      final lineVariation = (line % 3 == 0) ? 0.85 : (line % 3 == 1) ? 0.95 : 0.75;
      final actualEndX = startX + (direction * (endX - startX).abs() * lineVariation);
      
      // Draw slightly wavy line segments to simulate Arabic script
      final segmentCount = 3 + (line % 2);
      final segmentWidth = (actualEndX - startX).abs() / segmentCount;
      
      for (int seg = 0; seg < segmentCount; seg++) {
        final segStartX = startX + (direction * seg * segmentWidth);
        final segEndX = startX + (direction * (seg + 0.8) * segmentWidth);
        final waveY = y + (seg % 2 == 0 ? -0.5 : 0.5);
        
        canvas.drawLine(
          Offset(segStartX, waveY),
          Offset(segEndX, waveY),
          textPaint,
        );
      }
    }
    
    // Draw a decorative surah header area
    final headerY = center.dy - 50;
    final headerPaint = Paint()
      ..color = textColor.withValues(alpha: opacity * 0.6)
      ..strokeWidth = 0.8;
    
    // Header box
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset((startX + endX) / 2, headerY),
          width: (endX - startX).abs() * 0.6,
          height: 8,
        ),
        const Radius.circular(2),
      ),
      headerPaint..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _MushafPainter oldDelegate) =>
      openingProgress != oldDelegate.openingProgress ||
      pagesProgress != oldDelegate.pagesProgress;
}

/// Custom painter for subtle Islamic geometric pattern
class _IslamicPatternPainter extends CustomPainter {
  final Color color;

  _IslamicPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    const cellSize = 80.0;
    final cols = (size.width / cellSize).ceil() + 1;
    final rows = (size.height / cellSize).ceil() + 1;

    for (int i = -1; i < cols; i++) {
      for (int j = -1; j < rows; j++) {
        final cx = i * cellSize + cellSize / 2;
        final cy = j * cellSize + cellSize / 2;

        // Draw 8-pointed star pattern
        _drawEightPointStar(canvas, Offset(cx, cy), cellSize * 0.35, paint);
      }
    }
  }

  void _drawEightPointStar(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path();
    
    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi / 4) - math.pi / 2;
      final nextAngle = ((i + 1) * math.pi / 4) - math.pi / 2;
      
      final outerX = center.dx + radius * math.cos(angle);
      final outerY = center.dy + radius * math.sin(angle);
      
      final innerRadius = radius * 0.4;
      final midAngle = angle + math.pi / 8;
      final innerX = center.dx + innerRadius * math.cos(midAngle);
      final innerY = center.dy + innerRadius * math.sin(midAngle);
      
      final nextOuterX = center.dx + radius * math.cos(nextAngle);
      final nextOuterY = center.dy + radius * math.sin(nextAngle);

      if (i == 0) {
        path.moveTo(outerX, outerY);
      }
      path.lineTo(innerX, innerY);
      path.lineTo(nextOuterX, nextOuterY);
    }
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for light rays
class _LightRaysPainter extends CustomPainter {
  final double progress;
  final double glowIntensity;
  final Color color;

  _LightRaysPainter({
    required this.progress,
    required this.glowIntensity,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 - 40);
    final maxRadius = size.height * 0.8;

    // Draw soft radial rays
    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi / 6) + (progress * 0.1);
      final rayLength = maxRadius * progress * glowIntensity * 0.8;
      
      final gradient = RadialGradient(
        center: Alignment.center,
        radius: 0.5,
        colors: [
          color.withValues(alpha: 0.15 * progress),
          color.withValues(alpha: 0.0),
        ],
      );

      final path = Path();
      path.moveTo(center.dx, center.dy);
      path.lineTo(
        center.dx + rayLength * math.cos(angle - 0.05),
        center.dy + rayLength * math.sin(angle - 0.05),
      );
      path.lineTo(
        center.dx + rayLength * math.cos(angle + 0.05),
        center.dy + rayLength * math.sin(angle + 0.05),
      );
      path.close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = gradient.createShader(
            Rect.fromCircle(center: center, radius: rayLength),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LightRaysPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      glowIntensity != oldDelegate.glowIntensity;
}
