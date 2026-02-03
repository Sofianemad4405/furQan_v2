import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:furqan/app/furqan.dart';

/// Custom painter for realistic Quran/Mushaf opening
class QuranOpeningPainter extends CustomPainter {
  final double openProgress;
  final Color pageColor;
  final Color spineColor;
  final Color shadowColor;
  
  QuranOpeningPainter({
    this.openProgress = 1.0,
    this.pageColor = const Color(0xFFF5F1E8),
    this.spineColor = const Color(0xFF8B4513),
    this.shadowColor = const Color(0x40000000),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final bookWidth = size.width * 0.85;
    final bookHeight = size.height * 0.75;
    final spineWidth = 16.0;
    
    // Book dimensions
    final left = centerX - bookWidth / 2;
    final right = centerX + bookWidth / 2;
    final top = centerY - bookHeight / 2;
    final bottom = centerY + bookHeight / 2;
    
    // Draw shadow under the book
    final shadowPaint = Paint()
      ..color = shadowColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(left + 5, top + 10, right + 5, bottom + 10),
        const Radius.circular(4),
      ),
      shadowPaint,
    );
    
    // Draw spine/binding (dark brown leather look)
    final spinePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          spineColor.withOpacity(0.7),
          spineColor,
          spineColor.withOpacity(0.8),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTRB(
        centerX - spineWidth / 2, top, centerX + spineWidth / 2, bottom
      ));
    
    canvas.drawRect(
      Rect.fromLTRB(
        centerX - spineWidth / 2,
        top,
        centerX + spineWidth / 2,
        bottom,
      ),
      spinePaint,
    );
    
    // Draw left page (slightly lifted at spine edge for realism)
    _drawPage(
      canvas,
      isLeftPage: true,
      pageRect: Rect.fromLTRB(left, top, centerX - spineWidth / 2, bottom),
      pageColor: pageColor,
      spineX: centerX - spineWidth / 2,
    );
    
    // Draw right page
    _drawPage(
      canvas,
      isLeftPage: false,
      pageRect: Rect.fromLTRB(centerX + spineWidth / 2, top, right, bottom),
      pageColor: pageColor,
      spineX: centerX + spineWidth / 2,
    );
    
    // Draw page lines to simulate text
    _drawPageLines(canvas, Rect.fromLTRB(left + 20, top + 30, centerX - spineWidth / 2 - 15, bottom - 30));
    _drawPageLines(canvas, Rect.fromLTRB(centerX + spineWidth / 2 + 15, top + 30, right - 20, bottom - 30));
    
    // Draw decorative border frame on each page
    _drawPageFrame(canvas, Rect.fromLTRB(left + 12, top + 15, centerX - spineWidth / 2 - 8, bottom - 15));
    _drawPageFrame(canvas, Rect.fromLTRB(centerX + spineWidth / 2 + 8, top + 15, right - 12, bottom - 15));
  }
  
  void _drawPage(Canvas canvas, {
    required bool isLeftPage,
    required Rect pageRect,
    required Color pageColor,
    required double spineX,
  }) {
    final path = Path();
    
    // Slight curve near spine to show page lift
    final curveDepth = 3.0;
    
    if (isLeftPage) {
      path.moveTo(pageRect.left, pageRect.top);
      path.lineTo(pageRect.right - curveDepth, pageRect.top);
      path.quadraticBezierTo(
        pageRect.right, pageRect.top + pageRect.height * 0.1,
        pageRect.right, pageRect.top + pageRect.height * 0.15,
      );
      path.lineTo(pageRect.right, pageRect.bottom - pageRect.height * 0.15);
      path.quadraticBezierTo(
        pageRect.right, pageRect.bottom - pageRect.height * 0.1,
        pageRect.right - curveDepth, pageRect.bottom,
      );
      path.lineTo(pageRect.left, pageRect.bottom);
      path.close();
    } else {
      path.moveTo(pageRect.right, pageRect.top);
      path.lineTo(pageRect.left + curveDepth, pageRect.top);
      path.quadraticBezierTo(
        pageRect.left, pageRect.top + pageRect.height * 0.1,
        pageRect.left, pageRect.top + pageRect.height * 0.15,
      );
      path.lineTo(pageRect.left, pageRect.bottom - pageRect.height * 0.15);
      path.quadraticBezierTo(
        pageRect.left, pageRect.bottom - pageRect.height * 0.1,
        pageRect.left + curveDepth, pageRect.bottom,
      );
      path.lineTo(pageRect.right, pageRect.bottom);
      path.close();
    }
    
    // Page gradient (cream paper with slight shadow near spine)
    final pagePaint = Paint()
      ..shader = LinearGradient(
        begin: isLeftPage ? Alignment.centerRight : Alignment.centerLeft,
        end: isLeftPage ? Alignment.centerLeft : Alignment.centerRight,
        colors: [
          pageColor.withOpacity(0.85),
          pageColor,
          pageColor,
        ],
        stops: const [0.0, 0.15, 1.0],
      ).createShader(pageRect);
    
    canvas.drawPath(path, pagePaint);
    
    // Page edge highlight
    final edgePaint = Paint()
      ..color = pageColor.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    
    canvas.drawPath(path, edgePaint);
  }
  
  void _drawPageLines(Canvas canvas, Rect area) {
    final linePaint = Paint()
      ..color = const Color(0x15000000)
      ..strokeWidth = 1;
    
    const lineSpacing = 14.0;
    final lineCount = (area.height / lineSpacing).floor();
    
    for (int i = 0; i < lineCount; i++) {
      final y = area.top + i * lineSpacing;
      // Vary line lengths slightly for realism
      final indent = (i % 5 == 0) ? 15.0 : (i % 3 == 0 ? 8.0 : 0.0);
      canvas.drawLine(
        Offset(area.left + indent, y),
        Offset(area.right - indent, y),
        linePaint,
      );
    }
  }
  
  void _drawPageFrame(Canvas canvas, Rect area) {
    final framePaint = Paint()
      ..color = const Color(0xFFD4AF37).withOpacity(0.3) // Gold tint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    // Simple rectangular frame
    canvas.drawRect(area, framePaint);
    
    // Inner frame
    canvas.drawRect(
      Rect.fromLTRB(
        area.left + 4,
        area.top + 4,
        area.right - 4,
        area.bottom - 4,
      ),
      framePaint..strokeWidth = 0.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Hide status bar for immersive splash
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

    // Initialize animations
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    // Start animation
    _controller.forward();

    // Navigate after delay
    _navigateToHome();
  }

  Future<void> _navigateToHome() async {
    // Wait for splash duration
    await Future.delayed(const Duration(milliseconds: 3000));

    if (!mounted) return;

    // Restore status bar
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );

    // Navigate to home with fade transition - use root navigator
    Navigator.of(context, rootNavigator: true).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const Furqan(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF0A1929), // Dark teal background
        body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Realistic Quran/Mushaf opening
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                height: MediaQuery.of(context).size.height * 0.45,
                child: CustomPaint(
                  painter: QuranOpeningPainter(
                    pageColor: const Color(0xFFF5F1E8),
                    spineColor: const Color(0xFF5D4037),
                    shadowColor: const Color(0x50000000),
                  ),
                ),
              ),
              const SizedBox(height: 40),
              
              // App name with elegant typography
              const Text(
                'FurQan',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w300,
                  letterSpacing: 4,
                  color: Color(0xFFF5F1E8), // Warm off-white
                  fontFamily: 'Amiri', // Use your Quran font if available
                ),
              ),
              const SizedBox(height: 12),
              
              // Subtitle
              Text(
                'القرآن الكريم',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  letterSpacing: 2,
                  color: const Color(0xFFF5F1E8).withOpacity(0.7),
                  fontFamily: 'Amiri',
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
