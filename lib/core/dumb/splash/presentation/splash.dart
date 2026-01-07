import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/bgs/bgs.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const SplashScreen({super.key, required this.onComplete});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Animation values
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _beamVertical;
  late Animation<double> _beamHeight;
  late Animation<double> _pillarSlide;
  late Animation<double> _textOpacity;
  late Animation<double> _textSlide;
  late Animation<double> _textLetterSpacing;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    // Initial logo pop/scale
    _logoScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 0.6,
          end: 1.05,
        ).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween: Tween<double>(
          begin: 1.05,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 40,
      ),
    ]).animate(_controller);

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );

    // The Beam dropping and shrinking
    _beamVertical = Tween<double>(begin: -150.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.6, curve: Curves.easeOutQuart),
      ),
    );

    _beamHeight = Tween<double>(begin: 220.0, end: 90.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.8, curve: Curves.easeInOutQuart),
      ),
    );

    // Pillars emerging
    _pillarSlide = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.55, 0.85, curve: Curves.elasticOut),
      ),
    );

    // Text appearance
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 0.95, curve: Curves.easeIn),
      ),
    );

    _textSlide = Tween<double>(begin: 40.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _textLetterSpacing = Tween<double>(begin: 20.0, end: 10.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOutExpo),
      ),
    );

    // Execute animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.forward().then((_) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (mounted) widget.onComplete();
        });
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Theme adapted colors
    final colorGold = isDark
        ? const Color(0xFFCFB53B)
        : const Color(0xFFB8860B);
    final colorText = isDark
        ? const Color(0xFFF2F0E9)
        : const Color(0xFF0F172A);
    final colorSubText = isDark
        ? const Color(0xFF4A6D6D)
        : const Color(0xFF64748B);
    final colorBackground = isDark
        ? const Color(0xFF020617)
        : const Color(0xFFF8FAFC);

    return Scaffold(
      backgroundColor: colorBackground,
      body: Stack(
        children: [
          // Background components
          Positioned.fill(child: AnimatedBackground()),

          // Center content
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- Animated Logo Section ---
                    Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: SizedBox(
                          width: 220,
                          height: 220,
                          child: CustomPaint(
                            painter: PremiumLogoPainter(
                              beamY: _beamVertical.value,
                              beamH: _beamHeight.value,
                              pillarProgress: _pillarSlide.value,
                              goldColor: colorGold,
                              isDark: isDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 60),

                    // --- Animated Text Section ---
                    Opacity(
                      opacity: _textOpacity.value,
                      child: Transform.translate(
                        offset: Offset(0, _textSlide.value),
                        child: Column(
                          children: [
                            RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 46,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: _textLetterSpacing.value,
                                  color: colorText,
                                ),
                                children: [
                                  const TextSpan(text: 'FUR'),
                                  TextSpan(
                                    text: 'Q',
                                    style: TextStyle(color: colorGold),
                                  ),
                                  const TextSpan(text: 'AN'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                              ),
                              child: Text(
                                'splash_subtitle'.tr(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 15,
                                  letterSpacing: 2.0,
                                  color: colorSubText,
                                  fontWeight: FontWeight.w400,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumLogoPainter extends CustomPainter {
  final double beamY;
  final double beamH;
  final double pillarProgress;
  final Color goldColor;
  final bool isDark;

  PremiumLogoPainter({
    required this.beamY,
    required this.beamH,
    required this.pillarProgress,
    required this.goldColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final double pW = 55.0;
    final double pH = 90.0;

    // --- 1. Draw Central Axis (The Light Beam) ---
    final beamPaint = Paint()
      ..color = pillarProgress > 0.9
          ? goldColor
          : (isDark ? Colors.white : Colors.black).withValues(alpha: 0.9)
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final beamRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + beamY),
      width: 3.5,
      height: beamH,
    );

    // Beam Glow (Dynamic based on progress)
    if (pillarProgress < 0.95) {
      final glowPaint = Paint()
        ..color = (isDark ? Colors.white : goldColor).withValues(alpha: 0.15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRect(beamRect.inflate(6), glowPaint);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(beamRect, const Radius.circular(3)),
      beamPaint,
    );

    // --- 2. Draw Islamic Pillars ---
    if (pillarProgress > 0) {
      final pillarPaint = Paint()
        ..color = goldColor.withValues(alpha: pillarProgress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      final double spacing = 14.0 + (15 * (1 - pillarProgress));
      final double xOffset = (pW / 2 + spacing) * pillarProgress;

      void drawArch(double x, bool left) {
        final path = Path();
        final dir = left ? -1 : 1;

        // Base
        path.moveTo(x, pH / 2);
        path.lineTo(x + (dir * pW), pH / 2);

        // Side
        path.lineTo(x + (dir * pW), -pH / 2 + 30);

        // Ogee/Islamic Curve Architecture
        path.cubicTo(
          x + (dir * pW),
          -pH / 2,
          x + (dir * pW * 0.4),
          -pH / 2 - 20,
          x,
          -pH / 2 + 15,
        );
        path.lineTo(x, pH / 2);

        canvas.drawPath(path, pillarPaint);

        // Decorative Inner Line
        final innerPath = Path();
        final inset = 10.0;
        innerPath.moveTo(x + (dir * inset), pH / 2 - inset);
        innerPath.lineTo(x + (dir * (pW - inset)), pH / 2 - inset);
        innerPath.lineTo(x + (dir * (pW - inset)), -pH / 2 + 30 + inset);
        innerPath.cubicTo(
          x + (dir * (pW - inset)),
          -pH / 2 + inset,
          x + (dir * pW * 0.4),
          -pH / 2 - 20 + inset + 10,
          x + (dir * inset),
          -pH / 2 + 15 + inset,
        );
        innerPath.close();

        final detailPaint = Paint()
          ..color = goldColor.withValues(alpha: pillarProgress * 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawPath(innerPath, detailPaint);
      }

      canvas.save();
      canvas.translate(center.dx, center.dy);
      drawArch(-xOffset, true);
      drawArch(xOffset, false);
      canvas.restore();
    }

    // --- 3. Draw The Nuqtah (Sacred Dot) ---
    if (pillarProgress > 0.85) {
      final dotOpacity = (pillarProgress - 0.85) * 6.6;
      final dotScale = Curves.elasticOut.transform(dotOpacity.clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(center.dx, center.dy - pH / 2 - 25);
      canvas.rotate(math.pi / 4);
      canvas.scale(dotScale);

      final dotPaint = Paint()
        ..color = goldColor
        ..style = PaintingStyle.fill;

      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 16, height: 16),
        dotPaint,
      );

      // Secondary glow for the dot
      final dotGlow = Paint()
        ..color = goldColor.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 20, height: 20),
        dotGlow,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant PremiumLogoPainter oldDelegate) => true;
}
