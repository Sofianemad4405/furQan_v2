import 'package:flutter/material.dart';
import '../theme/ai_mode_theme.dart';
import '../widgets/animated_bar.dart';

class VoiceScreen extends StatefulWidget {
  final LearningMode mode;

  const VoiceScreen({super.key, required this.mode});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen>
    with SingleTickerProviderStateMixin {
  // 'idle', 'recording', 'processing', 'results'
  String _status = 'idle';
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _handleMicTap() {
    if (_status == 'idle') {
      setState(() => _status = 'recording');
      // Simulate recording duration
      Future.delayed(const Duration(seconds: 4), () {
        if (mounted) setState(() => _status = 'processing');
        // Simulate processing
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) setState(() => _status = 'results');
        });
      });
    } else if (_status == 'results') {
      setState(() => _status = 'idle');
    }
  }

  @override
  Widget build(BuildContext context) {
    final modeColor = AiModeTheme.getModeColor(widget.mode);

    return Stack(
      children: [
        // Top Header Info
        Positioned(
          top: 20,
          left: 0,
          right: 0,
          child: Center(
            child: Column(
              children: [
                Text(
                  "Surah Al-Mulk",
                  style: AiModeTheme.fontSerif(24, weight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "Ayah 1-5 • Tajweed Mode",
                  style: AiModeTheme.fontSans(12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),

        // Center Content
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _status == 'recording' ? Colors.red : modeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _status == 'recording'
                          ? "Listening..."
                          : "High Precision Active",
                      style: AiModeTheme.fontSans(12),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // Mic Button Container
              SizedBox(
                width: 150,
                height: 150,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer Pulse
                    if (_status == 'recording')
                      AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Container(
                            width: 100 + (_pulseController.value * 50),
                            height: 100 + (_pulseController.value * 50),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: modeColor.withOpacity(
                                0.3 - (_pulseController.value * 0.3),
                              ),
                            ),
                          );
                        },
                      ),

                    // Main Button
                    GestureDetector(
                      onTap: _handleMicTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: _status == 'recording' ? 90 : 100,
                        height: _status == 'recording' ? 90 : 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _status == 'recording'
                                ? [Colors.red.shade900, Colors.red.shade600]
                                : [AiModeTheme.bgCard, AiModeTheme.bgCard],
                          ),
                          border: Border.all(
                            color: _status == 'recording'
                                ? Colors.red
                                : modeColor.withOpacity(0.5),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: modeColor.withOpacity(0.2),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: Icon(
                          _status == 'recording' ? Icons.stop : Icons.mic,
                          color: _status == 'recording'
                              ? Colors.white
                              : modeColor,
                          size: 32,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Dynamic Status Text or Waveform Placeholder
              SizedBox(
                height: 40,
                child: _status == 'recording'
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          5,
                          (index) => Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: AnimatedBar(
                              color: modeColor,
                              delay: index * 100,
                            ),
                          ),
                        ),
                      )
                    : Text(
                        "Tap to begin recitation",
                        style: AiModeTheme.fontSans(14, color: Colors.grey),
                      ),
              ),
            ],
          ),
        ),

        // Results Bottom Sheet (Simulated)
        if (_status == 'results')
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AiModeTheme.bgCard,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white10),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black45,
                    blurRadius: 30,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Analysis Complete",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AiModeTheme.tajweedColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AiModeTheme.tajweedColor.withOpacity(0.5),
                          ),
                        ),
                        child: const Text(
                          "94% Accuracy",
                          style: TextStyle(
                            color: AiModeTheme.tajweedColor,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "تَبَارَكَ الَّذِي بِيَدِهِ الْمُلْكُ",
                          style: AiModeTheme.fontSerif(
                            24,
                            weight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Tabāraka alladhī bi-yadihi al-mulk",
                          style: AiModeTheme.fontSans(14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Excellent! Your Ghunnah was clear. Try to extend the Madd in 'biyadihi' slightly more.",
                    style: TextStyle(color: Colors.white70, height: 1.5),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _status = 'idle'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Colors.white24),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Try Again",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: modeColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Next Ayah",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
