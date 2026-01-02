import 'dart:math' as math;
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

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 3000,
      ), // Slightly longer for a premium feel
    );

    // Initial logo pop/scale
    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    // The Beam dropping and shrinking
    _beamVertical = Tween<double>(begin: -100.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.5, curve: Curves.easeOutCubic),
      ),
    );

    _beamHeight = Tween<double>(begin: 180.0, end: 80.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 0.7, curve: Curves.easeInOut),
      ),
    );

    // Pillars emerging
    _pillarSlide = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.8, curve: Curves.easeOutExpo),
      ),
    );

    // Text appearance
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
      ),
    );

    _textSlide = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    // Execute animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _controller.forward().then((_) {
            Future.delayed(const Duration(milliseconds: 1000), () {
              if (mounted) widget.onComplete();
            });
          });
        }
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
    const colorGold = Color(0xFFCFB53B);
    const colorWhite = Color(0xFFF2F0E9);
    const colorSlate = Color(0xFF4A6D6D);
    const colorBackground = Color(0xFF020617); // Matches bg-slate-950

    return Scaffold(
      backgroundColor: colorBackground,
      body: Stack(
        children: [
          // Background (Matches AnimatedBackground dark mode)
          Positioned.fill(child: AnimatedBackground()),

          // Main Animation Container
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(
                    scale: _logoScale.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Animated Logo
                        SizedBox(
                          width: 200,
                          height: 200,
                          child: CustomPaint(
                            painter: PremiumLogoPainter(
                              beamY: _beamVertical.value,
                              beamH: _beamHeight.value,
                              pillarProgress: _pillarSlide.value,
                              goldColor: colorGold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),
                        // Animated Text
                        Opacity(
                          opacity: _textOpacity.value,
                          child: Transform.translate(
                            offset: Offset(0, _textSlide.value),
                            child: Column(
                              children: [
                                RichText(
                                  text: const TextSpan(
                                    style: TextStyle(
                                      fontFamily: 'Montserrat',
                                      fontSize: 42,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 10.0,
                                      color: colorWhite,
                                    ),
                                    children: [
                                      TextSpan(text: 'FUR'),
                                      TextSpan(
                                        text: 'Q',
                                        style: TextStyle(color: colorGold),
                                      ),
                                      TextSpan(text: 'AN'),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "THE CRITERION",
                                  style: TextStyle(
                                    fontFamily: 'Montserrat',
                                    fontSize: 14,
                                    letterSpacing: 6.0,
                                    color: colorSlate.withValues(alpha: 0.8),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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

  PremiumLogoPainter({
    required this.beamY,
    required this.beamH,
    required this.pillarProgress,
    required this.goldColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Draw Beam (The Axis)
    final beamPaint = Paint()
      ..color = pillarProgress > 0.8
          ? goldColor
          : Colors.white.withValues(alpha: 0.9)
      ..style = PaintingStyle.fill
      ..strokeCap = StrokeCap.round;

    final beamRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + beamY),
      width: 3.0,
      height: beamH,
    );

    // Beam Glow
    if (pillarProgress < 0.9) {
      final glowPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawRect(beamRect.inflate(4), glowPaint);
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(beamRect, const Radius.circular(2)),
      beamPaint,
    );

    final double pW = 50.0;
    final double pH = 80.0;

    // Draw Pillars (emerging from center)
    if (pillarProgress > 0) {
      final pillarPaint = Paint()
        ..color = goldColor.withValues(alpha: pillarProgress)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      final double spacing = 12.0 + (10 * (1 - pillarProgress));
      final double xOffset = (pW / 2 + spacing) * pillarProgress;

      void _drawOgeePillar(double x, bool left) {
        final path = Path();
        final dir = left ? -1 : 1;

        path.moveTo(x, pH / 2); // Bottom inner
        path.lineTo(x + (dir * pW), pH / 2); // Bottom outer
        path.lineTo(x + (dir * pW), -pH / 2 + 25); // Top outer side

        // Ogee curve for the top
        path.quadraticBezierTo(
          x + (dir * pW * 0.5),
          -pH / 2 - 15,
          x,
          -pH / 2 + 10, // Top inner tip
        );
        path.lineTo(x, pH / 2);

        canvas.drawPath(path, pillarPaint);

        // Inner decorative arch
        final innerPath = Path();
        final inset = 8.0;
        innerPath.moveTo(x + (dir * inset), pH / 2 - inset);
        innerPath.lineTo(x + (dir * (pW - inset)), pH / 2 - inset);
        innerPath.lineTo(x + (dir * (pW - inset)), -pH / 2 + 25 + inset);
        innerPath.quadraticBezierTo(
          x + (dir * pW * 0.5),
          -pH / 2 - 15 + inset,
          x + (dir * inset),
          -pH / 2 + 10 + inset,
        );
        innerPath.close();

        final devPaint = Paint()
          ..color = goldColor.withValues(alpha: pillarProgress * 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;
        canvas.drawPath(innerPath, devPaint);
      }

      canvas.save();
      canvas.translate(center.dx, center.dy);
      _drawOgeePillar(-xOffset, true);
      _drawOgeePillar(xOffset, false);
      canvas.restore();
    }

    // Draw Dot (Nuqtah) at the top
    if (pillarProgress > 0.8) {
      final dotOpacity = (pillarProgress - 0.8) * 5;
      final dotScale = Curves.elasticOut.transform(dotOpacity.clamp(0.0, 1.0));

      canvas.save();
      canvas.translate(center.dx, center.dy - pH / 2 - 20);
      canvas.rotate(math.pi / 4);
      canvas.scale(dotScale);

      final dotPaint = Paint()..color = goldColor;
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: 14, height: 14),
        dotPaint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant PremiumLogoPainter oldDelegate) => true;
}
