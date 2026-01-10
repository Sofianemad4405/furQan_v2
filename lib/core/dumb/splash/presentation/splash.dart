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
  late Animation<double> _bookOpening;
  late Animation<double> _textOpacity;
  late Animation<double> _textSlide;
  late Animation<double> _textLetterSpacing;
  late Animation<double> _contentFadeIn;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );

    // 1. Initial Logo Fade and Scale
    _logoScale =
        TweenSequence<double>([
          TweenSequenceItem(
            tween: Tween<double>(
              begin: 0.5,
              end: 1.1,
            ).chain(CurveTween(curve: Curves.easeOutBack)),
            weight: 30,
          ),
          TweenSequenceItem(
            tween: Tween<double>(
              begin: 1.1,
              end: 1.0,
            ).chain(CurveTween(curve: Curves.easeInOut)),
            weight: 20,
          ),
        ]).animate(
          CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4)),
        );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
      ),
    );

    // 2. Quran Book Opening Animation
    _bookOpening = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.7, curve: Curves.easeInOutQuart),
      ),
    );

    // 3. Content Fade In (background elements, etc)
    _contentFadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.5, 0.8, curve: Curves.easeIn),
      ),
    );

    // 4. Text appearance
    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.9, curve: Curves.easeIn),
      ),
    );

    _textSlide = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.65, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _textLetterSpacing = Tween<double>(begin: 15.0, end: 8.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOutExpo),
      ),
    );

    // Execute animation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.forward().then((_) {
        Future.delayed(const Duration(milliseconds: 1000), () {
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
          Positioned.fill(
            child: Opacity(
              opacity: _contentFadeIn.value,
              child: const AnimatedBackground(),
            ),
          ),

          // Center content
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // --- Opening Quran Sculpture/Logo ---
                    SizedBox(
                      height: 300,
                      width: 300,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // 1. Decorative Glow
                          Opacity(
                            opacity: _bookOpening.value * 0.4,
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: colorGold.withOpacity(0.3),
                                    blurRadius: 100,
                                    spreadRadius: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // 2. Quran Opening Pages Animation
                          Transform.translate(
                            offset: Offset(0, -20 * (1 - _bookOpening.value)),
                            child: CustomPaint(
                              size: const Size(200, 160),
                              painter: QuranOpeningPainter(
                                progress: _bookOpening.value,
                                color: colorGold,
                                isDark: isDark,
                              ),
                            ),
                          ),

                          // 3. Floating Central Logo (The Seal)
                          // Opacity(
                          //   opacity: _logoOpacity.value,
                          //   child: Transform.scale(
                          //     scale: _logoScale.value,
                          //     child: Transform.translate(
                          //       offset: Offset(0, -10 * _bookOpening.value),
                          //       child: Container(
                          //         padding: const EdgeInsets.all(12),
                          //         decoration: BoxDecoration(
                          //           shape: BoxShape.circle,
                          //           boxShadow: [
                          //             BoxShadow(
                          //               color: Colors.black.withOpacity(0.2),
                          //               blurRadius: 20,
                          //               offset: const Offset(0, 10),
                          //             ),
                          //           ],
                          //         ),
                          //         child: Image.asset(
                          //           'assets/images/logoo-removebg-preview.png',
                          //           height: 100,
                          //           width: 100,
                          //         ),
                          //       ),
                          //     ),
                          //   ),
                          // ),
                        ],
                      ),
                    ),

                    // const SizedBox(height: 40),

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
                                  fontSize: 42,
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
                                horizontal: 60,
                              ),
                              child: Text(
                                'splash_subtitle'.tr().toUpperCase(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Montserrat',
                                  fontSize: 12,
                                  letterSpacing: 3.5,
                                  color: colorSubText,
                                  fontWeight: FontWeight.w500,
                                  height: 1.6,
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

class QuranOpeningPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool isDark;

  QuranOpeningPainter({
    required this.progress,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final double bookWidth = 140.0;
    final double bookHeight = 100.0;
    final double midX = center.dx;

    // 1. Draw Book Spine/Base
    final spinePaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final spinePath = Path();
    spinePath.moveTo(midX - 10, center.dy + 40);
    spinePath.cubicTo(
      midX - 5,
      center.dy + 42,
      midX + 5,
      center.dy + 42,
      midX + 10,
      center.dy + 40,
    );
    canvas.drawPath(spinePath, spinePaint);

    // 2. Draw Left Page
    final leftPagePath = Path();
    final leftX = midX - (bookWidth / 2 * progress);
    leftPagePath.moveTo(midX, center.dy + 35);
    leftPagePath.lineTo(leftX, center.dy + 30);
    leftPagePath.cubicTo(
      leftX - 5,
      center.dy - bookHeight / 4,
      leftX - 10,
      center.dy - bookHeight / 2,
      leftX,
      center.dy - bookHeight + 10,
    );
    leftPagePath.cubicTo(
      midX - 30,
      center.dy - bookHeight - 10,
      midX - 10,
      center.dy - bookHeight - 5,
      midX,
      center.dy - bookHeight + 15,
    );
    leftPagePath.close();

    // 3. Draw Right Page
    final rightPagePath = Path();
    final rightX = midX + (bookWidth / 2 * progress);
    rightPagePath.moveTo(midX, center.dy + 35);
    rightPagePath.lineTo(rightX, center.dy + 30);
    rightPagePath.cubicTo(
      rightX + 5,
      center.dy - bookHeight / 4,
      rightX + 10,
      center.dy - bookHeight / 2,
      rightX,
      center.dy - bookHeight + 10,
    );
    rightPagePath.cubicTo(
      midX + 30,
      center.dy - bookHeight - 10,
      midX + 10,
      center.dy - bookHeight - 5,
      midX,
      center.dy - bookHeight + 15,
    );
    rightPagePath.close();

    // Fill pages with gradient
    final pageGradient = LinearGradient(
      colors: [
        color.withOpacity(0.1 + (0.3 * progress)),
        color.withOpacity(0.05),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final fillPaint = Paint()..shader = pageGradient;
    canvas.drawPath(leftPagePath, fillPaint);
    canvas.drawPath(rightPagePath, fillPaint);

    // Outline pages
    final outlinePaint = Paint()
      ..color = color.withOpacity(0.4 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(leftPagePath, outlinePaint);
    canvas.drawPath(rightPagePath, outlinePaint);

    // Draw "Lines" (representing text on pages)
    if (progress > 0.5) {
      final linePaint = Paint()
        ..color = (isDark ? Colors.white10 : Colors.black.withOpacity(0.05))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;

      final innerProgress = (progress - 0.5) * 2;
      for (int i = 0; i < 5; i++) {
        final y = center.dy - 60 + (i * 12);
        // Left lines
        canvas.drawLine(
          Offset(midX - 15, y),
          Offset(midX - 15 - (30 * innerProgress), y),
          linePaint,
        );
        // Right lines
        canvas.drawLine(
          Offset(midX + 15, y),
          Offset(midX + 15 + (30 * innerProgress), y),
          linePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant QuranOpeningPainter oldDelegate) => true;
}
