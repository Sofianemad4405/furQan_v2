import 'package:flutter/material.dart';
import 'package:furqan/core/utils/responsive_ui.dart';

/// A decorative frame widget for Mushaf (Quran) text content.
/// 
/// This frame provides a subtle, aesthetic border around Quran text
/// that respects traditional Mushaf design principles:
/// - Ornate corner decorations
/// - Subtle inner glow effect
/// - Harmonious integration with the surah header
/// - Performant rendering (no heavy animations)
class MushafTextFrame extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final bool showTopBorder;
  final EdgeInsets? padding;

  const MushafTextFrame({
    super.key,
    required this.child,
    required this.isDark,
    this.showTopBorder = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    
    // Colors that harmonize with Mushaf aesthetics
    final frameColor = isDark 
        ? const Color(0xFF2D4A3E) // Muted teal for dark mode
        : const Color(0xFFD4AF37); // Gold for light mode
    
    final innerGlow = isDark
        ? const Color(0xFF059669).withOpacity(0.05)
        : const Color(0xFFFFF8E7);

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: responsive.sp(8),
        vertical: responsive.sp(4),
      ),
      decoration: BoxDecoration(
        // Inner background with subtle glow
        color: innerGlow,
        // Outer frame border
        border: Border(
          left: BorderSide(color: frameColor, width: 2),
          right: BorderSide(color: frameColor, width: 2),
          bottom: BorderSide(color: frameColor, width: 2),
          top: showTopBorder 
              ? BorderSide(color: frameColor, width: 2)
              : BorderSide.none,
        ),
        borderRadius: showTopBorder 
            ? BorderRadius.circular(responsive.radius(8))
            : BorderRadius.only(
                bottomLeft: Radius.circular(responsive.radius(8)),
                bottomRight: Radius.circular(responsive.radius(8)),
              ),
        // Subtle shadow for depth
        boxShadow: [
          BoxShadow(
            color: frameColor.withOpacity(0.1),
            blurRadius: responsive.sp(8),
            offset: Offset(0, responsive.sp(2)),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Corner decorations
          if (showTopBorder) ...[
            Positioned(
              top: 0,
              left: 0,
              child: _CornerDecoration(
                isDark: isDark,
                frameColor: frameColor,
                position: _CornerPosition.topLeft,
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: _CornerDecoration(
                isDark: isDark,
                frameColor: frameColor,
                position: _CornerPosition.topRight,
              ),
            ),
          ],
          Positioned(
            bottom: 0,
            left: 0,
            child: _CornerDecoration(
              isDark: isDark,
              frameColor: frameColor,
              position: _CornerPosition.bottomLeft,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: _CornerDecoration(
              isDark: isDark,
              frameColor: frameColor,
              position: _CornerPosition.bottomRight,
            ),
          ),
          // Main content with padding
          Padding(
            padding: padding ?? EdgeInsets.all(responsive.sp(16)),
            child: child,
          ),
        ],
      ),
    );
  }
}

enum _CornerPosition { topLeft, topRight, bottomLeft, bottomRight }

/// Ornate corner decoration for the Mushaf frame
class _CornerDecoration extends StatelessWidget {
  final bool isDark;
  final Color frameColor;
  final _CornerPosition position;

  const _CornerDecoration({
    required this.isDark,
    required this.frameColor,
    required this.position,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final size = responsive.sp(16);
    
    // Determine rotation based on position
    int quarterTurns;
    switch (position) {
      case _CornerPosition.topLeft:
        quarterTurns = 0;
        break;
      case _CornerPosition.topRight:
        quarterTurns = 1;
        break;
      case _CornerPosition.bottomRight:
        quarterTurns = 2;
        break;
      case _CornerPosition.bottomLeft:
        quarterTurns = 3;
        break;
    }

    return RotatedBox(
      quarterTurns: quarterTurns,
      child: CustomPaint(
        size: Size(size, size),
        painter: _CornerPainter(color: frameColor),
      ),
    );
  }
}

/// Custom painter for corner decorations
class _CornerPainter extends CustomPainter {
  final Color color;

  _CornerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    // Draw a simple ornate corner flourish
    final path = Path();
    
    // Main corner line
    path.moveTo(size.width * 0.3, 0);
    path.quadraticBezierTo(0, 0, 0, size.height * 0.3);
    
    // Small decorative curl
    final curlPath = Path();
    curlPath.moveTo(size.width * 0.5, size.height * 0.1);
    curlPath.quadraticBezierTo(
      size.width * 0.2, size.height * 0.1,
      size.width * 0.1, size.height * 0.5,
    );
    
    // Draw decorative dot
    canvas.drawCircle(
      Offset(size.width * 0.15, size.height * 0.15),
      size.width * 0.08,
      fillPaint,
    );
    
    canvas.drawPath(path, paint);
    canvas.drawPath(curlPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A simple decorative divider for between sections
class MushafDivider extends StatelessWidget {
  final bool isDark;

  const MushafDivider({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final responsive = Responsive(context);
    final color = isDark 
        ? const Color(0xFF2D4A3E)
        : const Color(0xFFD4AF37);

    return Container(
      margin: EdgeInsets.symmetric(vertical: responsive.sp(8)),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    color.withOpacity(0.5),
                    color,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: responsive.sp(8)),
            child: Icon(
              Icons.auto_awesome,
              size: responsive.iconSize(12),
              color: color,
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color,
                    color.withOpacity(0.5),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
