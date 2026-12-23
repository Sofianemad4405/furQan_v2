import 'package:furqan/core/design/furqan_tokens.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Converts a Latin integer into Eastern Arabic-Indic numeral characters.
String _toArabicNumerals(int n) {
  const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) {
    final d = int.tryParse(c);
    return d != null ? eastern[d] : c;
  }).join();
}

/// Elegant overlay indicator shown when the reader enters a new Hizb.
///
/// Displays a traditional Islamic geometric star with the hizb number inside,
/// animated with a subtle fade + scale entrance and exit.
class HizbIndicator extends StatefulWidget {
  final int hizbNumber;
  final bool isArabic;
  final VoidCallback? onDismissed;

  const HizbIndicator({
    super.key,
    required this.hizbNumber,
    this.isArabic = true,
    this.onDismissed,
  });

  @override
  State<HizbIndicator> createState() => _HizbIndicatorState();
}

class _HizbIndicatorState extends State<HizbIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.5, end: 1.05), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.05, end: 1.0), weight: 10),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.9), weight: 25),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _controller.forward().then((_) => widget.onDismissed?.call());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final numberText = widget.isArabic
        ? _toArabicNumerals(widget.hizbNumber)
        : widget.hizbNumber.toString();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: child,
          ),
        );
      },
      child: IgnorePointer(
        child: SizedBox(
          width: 120,
          height: 120,
          child: CustomPaint(
            painter: _HizbStarPainter(),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.isArabic ? 'الحزب' : 'Hizb',
                    style: TextStyle(
                      fontFamily: widget.isArabic ? 'Amiri' : null,
                      fontSize: FurqanType.label,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1B5E20),
                      height: 1.1,
                    ),
                  ),
                  Text(
                    numberText,
                    style: TextStyle(
                      fontFamily: widget.isArabic ? 'Amiri' : null,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1B5E20),
                      height: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws an 8-pointed Islamic star (Rub el Hizb style).
class _HizbStarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final outerR = size.width * 0.46;
    final innerR = outerR * 0.55;

    // ── Shadow ──
    canvas.drawCircle(
      Offset(cx, cy + 2),
      outerR * 0.85,
      Paint()
        ..color = const Color(0xFF2E7D32).withValues(alpha: 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // ── Filled 8-pointed star ──
    final starPath = _eightPointStar(cx, cy, outerR, innerR);
    canvas.drawPath(
      starPath,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFFE8F5E9),
            Color(0xFFC8E6C9),
            Color(0xFFA5D6A7),
          ],
          stops: [0.0, 0.6, 1.0],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: outerR))
        ..style = PaintingStyle.fill,
    );

    // ── Star border ──
    canvas.drawPath(
      starPath,
      Paint()
        ..color = const Color(0xFF388E3C).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // ── Inner circle ──
    canvas.drawCircle(
      Offset(cx, cy),
      innerR * 0.65,
      Paint()
        ..color = const Color(0xFF388E3C).withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // ── Outer thin circle ──
    canvas.drawCircle(
      Offset(cx, cy),
      outerR * 0.92,
      Paint()
        ..color = const Color(0xFF388E3C).withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );
  }

  Path _eightPointStar(double cx, double cy, double outerR, double innerR) {
    final path = Path();
    const points = 8;
    const step = math.pi / points; // 22.5 degrees
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = -math.pi / 2 + i * step;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
