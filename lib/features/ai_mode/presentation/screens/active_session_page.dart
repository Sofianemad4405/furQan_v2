import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:furqan/features/ai_mode/data/consts/app_colors.dart';
import 'package:furqan/features/ai_mode/data/enums/enums.dart';
import 'package:furqan/features/ai_mode/data/models/mode_config.dart';
import 'package:furqan/features/ai_mode/presentation/screens/ayah_range.dart';

class ActiveSessionPage extends StatefulWidget {
  final ModeConfig mode;
  final Map<String, dynamic> surah;
  final Map<String, int> range;

  const ActiveSessionPage({
    super.key,
    required this.mode,
    required this.surah,
    required this.range,
  });

  @override
  State<ActiveSessionPage> createState() => _ActiveSessionPageState();
}

class _ActiveSessionPageState extends State<ActiveSessionPage>
    with SingleTickerProviderStateMixin {
  Session _status =
      Session.intro; // intro, idle, recording, processing, results
  late AnimationController _pulseController;
  late stt.SpeechToText _speech;
  bool _speechAvailable = false;
  String? _transcription;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _initSpeech();

    // Simulate Intro End
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _status = Session.idle);
    });
  }

  Future<void> _initSpeech() async {
    _speech = stt.SpeechToText();
    _speechAvailable = await _speech.initialize(
      onError: (error) {
        log('Speech recognition error: $error');
        setState(() {
          _errorMessage = 'Speech recognition error: ${error.errorMsg}';
          _status = Session.idle;
        });
      },
      onStatus: (status) {
        log('Speech recognition status: $status');
      },
    );

    if (!_speechAvailable) {
      setState(() {
        _errorMessage = 'Speech recognition not available on this device';
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_status == Session.idle) {
      if (!_speechAvailable) {
        setState(() {
          _errorMessage = 'Speech recognition not available';
        });
        return;
      }

      setState(() {
        _status = Session.recording;
        _transcription = null;
        _errorMessage = null;
      });

      try {
        await _speech.listen(
          onResult: (result) {
            setState(() {
              _transcription = result.recognizedWords;
              log("Recognized: ${result.recognizedWords}");
            });
          },
          localeId: 'ar_SA', // Arabic locale
          listenMode: stt.ListenMode.confirmation,
          cancelOnError: true,
          partialResults: true,
        );
      } catch (e) {
        setState(() {
          _status = Session.idle;
          _errorMessage = 'Failed to start listening: $e';
        });
        log("Error starting speech recognition: $e");
      }
      return;
    }

    // If currently recording, stop listening
    if (_status == Session.recording) {
      setState(() => _status = Session.processing);
      try {
        await _speech.stop();

        // Wait a moment for final results
        await Future.delayed(const Duration(milliseconds: 500));

        setState(() {
          _status = Session.results;
          if (_transcription == null || _transcription!.isEmpty) {
            _errorMessage = 'No speech detected';
            _status = Session.idle;
          }
        });
        log("Final transcription: $_transcription");
      } catch (e) {
        setState(() {
          _status = Session.idle;
          _errorMessage = 'Error stopping speech recognition: $e';
        });
        log("Error: $e");
      }
      return;
    }

    // For other states (processing/results) you can decide a behavior; here we reset to idle
    setState(() {
      _status = Session.idle;
    });
  }

  void _onNextAyah() {
    // Logic to go to next chunk of ayahs
    int currentEnd = widget.range['end']!;
    int nextStart = currentEnd + 1;

    // Navigate back to Range Selector with new start
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AyahRangePage(
          mode: widget.mode,
          surah: widget.surah,
          initialStart: nextStart,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AIModeColors.bgDark,
      body: Stack(
        children: [
          // 1. Session Entrance (Splash)
          if (_status == Session.intro)
            Positioned.fill(
              child: Container(
                color: AIModeColors.bgDark,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: widget.mode.accentColor),
                        ),
                        child: Center(
                          child: Icon(
                            widget.mode.icon,
                            size: 50,
                            color: widget.mode.accentColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        "Entering ${widget.mode.label} Mode...",
                        style: TextStyle(
                          color: widget.mode.accentColor,
                          fontSize: 16,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // 2. Main Interface
          if (_status != Session.intro)
            Column(
              children: [
                // Header
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              widget.surah['nameEn'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            Text(
                              "Ayah ${widget.range['start']}-${widget.range['end']}",
                              style: TextStyle(
                                color: widget.mode.accentColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const Spacer(),

                // Center Mic Interaction
                Center(
                  child: Column(
                    children: [
                      if (_status == Session.idle)
                        const Text(
                          "Tap to Start",
                          style: TextStyle(color: Colors.grey),
                        ),
                      if (_status == Session.recording)
                        Text(
                          "Listening...",
                          style: TextStyle(
                            color: widget.mode.accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      if (_status == Session.processing)
                        const Text(
                          "Analyzing...",
                          style: TextStyle(color: Colors.white),
                        ),

                      const SizedBox(height: 30),

                      GestureDetector(
                        onTap: _toggleRecording,
                        child: AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, child) {
                            return Container(
                              width:
                                  100 +
                                  (_status == Session.recording
                                      ? _pulseController.value * 20
                                      : 0),
                              height:
                                  100 +
                                  (_status == Session.recording
                                      ? _pulseController.value * 20
                                      : 0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _status == Session.recording
                                    ? widget.mode.baseColor
                                    : Colors.white.withValues(alpha: 0.05),
                                border: Border.all(
                                  color: widget.mode.accentColor.withValues(alpha: 
                                    0.5,
                                  ),
                                  width: 2,
                                ),
                                boxShadow: _status == Session.recording
                                    ? [
                                        BoxShadow(
                                          color: widget.mode.baseColor,
                                          blurRadius: 30,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Icon(
                                _status == Session.processing
                                    ? Icons.hourglass_empty
                                    : Icons.mic,
                                size: 40,
                                color: _status == Session.recording
                                    ? Colors.white
                                    : widget.mode.accentColor,
                              ),
                            );
                          },
                        ),
                      ),

                      // Live Transcription Display (during recording)
                      if (_status == Session.recording &&
                          _transcription != null &&
                          _transcription!.isNotEmpty) ...[
                        const SizedBox(height: 30),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 30),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: widget.mode.accentColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "Recognized Text",
                                style: TextStyle(
                                  color: widget.mode.accentColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _transcription!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Error Message Display
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 20),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 30),
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.red.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline,
                                color: Colors.red,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 13,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const Spacer(),
              ],
            ),

          // 3. Results Sheet
          if (_status == Session.results)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Color(0xFF0F172A),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                  boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 40)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Result",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            "94% Match",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Your pronunciation of the Ghunnah was excellent. Try to extend the Madd slightly longer.",
                      style: TextStyle(color: Colors.grey, height: 1.5),
                    ),
                    const SizedBox(height: 25),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () =>
                                setState(() => _status = Session.idle),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white24),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text("Retry"),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _onNextAyah,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: widget.mode.baseColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              "Next Ayah (${widget.range['end']! + 1})",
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
      ),
    );
  }
}
