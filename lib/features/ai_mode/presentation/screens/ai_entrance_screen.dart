import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:furqan/features/ai_mode/data/consts/app_colors.dart';
import 'package:furqan/features/ai_mode/presentation/screens/ai_dash_board_screen.dart';

class AiEntranceScreen extends StatefulWidget {
  const AiEntranceScreen({super.key});

  @override
  State<AiEntranceScreen> createState() => _AiEntranceScreenState();
}

class _AiEntranceScreenState extends State<AiEntranceScreen> {
  String _text = "";
  final String _targetText = "Entering Noor AI...";

  @override
  void initState() {
    super.initState();
    _startTyping();
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const AiDashboardScreen(),
          transitionsBuilder: (_, a, __, c) =>
              FadeTransition(opacity: a, child: c),
        ),
      );
    });
  }

  void _startTyping() async {
    for (int i = 0; i <= _targetText.length; i++) {
      if (!mounted) return;
      await Future.delayed(const Duration(milliseconds: 80));
      setState(() => _text = _targetText.substring(0, i));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AIModeColors.bgDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Rotating Geometry Mockup
            Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox(width: 200, height: 200),
                TweenAnimationBuilder(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(seconds: 10),
                  builder: (context, value, child) {
                    return Transform.rotate(
                      angle: value * 2 * math.pi,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.cyan.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const Icon(
                  Icons.nights_stay,
                  color: Colors.cyanAccent,
                  size: 40,
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              _text,
              style: const TextStyle(
                fontFamily: 'Courier',
                color: Colors.cyanAccent,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
