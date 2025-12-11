import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_whisper_api/flutter_whisper_api.dart';
import 'package:furqan/features/ai_mode/data/consts/app_colors.dart';
import 'package:furqan/features/ai_mode/data/enums/enums.dart';
import 'package:furqan/features/ai_mode/data/models/mode_config.dart';
import 'package:furqan/features/ai_mode/presentation/screens/ayah_range.dart';

class ActiveSessionPage extends StatefulWidget {
  final ModeConfig mode;
  final Map<String, dynamic> surah;
  final Map<String, int> range;
  final String openAiApiKey;

  const ActiveSessionPage({
    super.key,
    required this.mode,
    required this.surah,
    required this.range,
    required this.openAiApiKey,
  });

  @override
  State<ActiveSessionPage> createState() => _ActiveSessionPageState();
}

class _ActiveSessionPageState extends State<ActiveSessionPage>
    with SingleTickerProviderStateMixin {
  Session _status =
      Session.intro; // intro, idle, recording, processing, results
  late AnimationController _pulseController;
  final WhisperRecorder _recorder = WhisperRecorder();
  late final WhisperClient _client;
  String? _transcription;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    // Simulate Intro End
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _status = Session.idle);
    });

    // Initialize Whisper client
    _client = WhisperClient(apiKey: widget.openAiApiKey);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording() async {
    if (_status == Session.idle) {
      setState(() {
        _status = Session.recording;
        _transcription = null;
        _errorMessage = null;
      });

      try {
        // request permission optionally
        final hasPerm = await _recorder.requestPermission();
        if (!hasPerm) {
          setState(() {
            _status = Session.idle;
            _errorMessage = 'Microphone permission denied';
          });
          return;
        }

        // start recording (you can choose fileName and quality)
        await _recorder.startRecording(
          fileName: 'user_recording',
          quality: WhisperAudioQuality.medium,
        );
      } catch (e, st) {
        setState(() {
          _status = Session.idle;
          _errorMessage = 'Recording failed: $e';
        });
        log(e.toString());
        log(st.toString());
      }
      return;
    }

    // If currently recording, stop and transcribe
    if (_status == Session.recording) {
      setState(() => _status = Session.processing);
      try {
        final File? audioFile = await _recorder.stopRecording();
        if (audioFile == null) {
          setState(() {
            _status = Session.idle;
            _errorMessage = 'No audio captured';
          });
          return;
        }

        // Build the request; you may set language, model, responseFormat, prompt,...
        final request = WhisperRequest(
          audioFile: audioFile,
          language: 'ar', // optional: specify if you want to force a language
          model: 'whisper-1',
          responseFormat: WhisperResponseFormat.text,
        );

        final response = await _client.transcribe(request);

        setState(() {
          _status = Session.results;
          _transcription = response.text;
        });
        log("transsss ${_transcription.toString()}");
      } on WhisperAuthenticationException catch (e) {
        setState(() {
          _status = Session.idle;
          _errorMessage = 'Auth error: ${e.message}';
        });
        log("WhisperAuthenticationException ${e.toString()}");
      } on WhisperNetworkException catch (e) {
        setState(() {
          _status = Session.idle;
          _errorMessage = 'Network error: ${e.message}';
        });
      } on WhisperAudioException catch (e) {
        setState(() {
          _status = Session.idle;
          _errorMessage = 'Audio error: ${e.message}';
        });
        log("WhisperAudioException ${e.toString()}");
      } on WhisperRecordingException catch (e) {
        setState(() {
          _status = Session.idle;
          _errorMessage = 'Recording error: ${e.message}';
        });
        log("WhisperRecordingException ${e.toString()}");
      } catch (e) {
        setState(() {
          _status = Session.idle;
          _errorMessage = 'Unexpected error: $e';
        });
        log("Unexpected error: $e");
      } finally {
        // Optionally remove or keep the audio file depending on your flow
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
                                    : Colors.white.withOpacity(0.05),
                                border: Border.all(
                                  color: widget.mode.accentColor.withOpacity(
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
                            color: Colors.green.withOpacity(0.2),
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
