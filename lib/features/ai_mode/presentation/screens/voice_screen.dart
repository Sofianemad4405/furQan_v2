import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/features/ai_mode/data/enums/ai_enums.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import '../theme/ai_mode_theme.dart';
import '../widgets/animated_bar.dart';

class VoiceScreen extends StatefulWidget {
  final LearningMode mode;
  final Function() onBack;

  const VoiceScreen({super.key, required this.mode, required this.onBack});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen>
    with SingleTickerProviderStateMixin {
  // 'idle', 'recording', 'processing', 'results'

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

  final AudioRecorder record = AudioRecorder();
  MicStatus _status = MicStatus.idle;
  String? _audioPath;

  Future<void> _startRecording() async {
    final hasPermission = await record.hasPermission();
    if (!hasPermission) return;

    final dir = await getApplicationDocumentsDirectory();
    final path =
        "${dir.path}/recitation_${DateTime.now().millisecondsSinceEpoch}.wav";

    await record.start(
      const RecordConfig(encoder: AudioEncoder.wav, sampleRate: 16000),
      path: path,
    );

    _audioPath = path;
    log("this is my path $path");

    setState(() => _status = MicStatus.recording);
  }

  Future<void> _stopRecording() async {
    final path = await record.stop();

    if (path != null) {
      _audioPath = path;
      setState(() => _status = MicStatus.processing);

      // ✅ Here later you will:
      // send audio to backend → Gemini STT → RAG → Gemini correction

      await Future.delayed(const Duration(seconds: 2)); // TEMP (until backend)

      if (mounted) {
        setState(() => _status = MicStatus.results);
      }
    }
  }

  void _handleMicTap() async {
    switch (_status) {
      case MicStatus.idle:
        _startRecording();
        break;

      case MicStatus.recording:
        _stopRecording();
        break;

      case MicStatus.results:
        setState(() => _status = MicStatus.idle);
        break;

      default:
        break;
    }
    final trnscripted = await _sendToWhisper(_audioPath!);
    log("transsss ${trnscripted.toString()}");
  }

  Future<String?> _sendToWhisper(String path) async {
    try {
      final dio = sl<Dio>();

      // Read file as bytes to avoid content-length issues
      final file = File(path);
      final bytes = await file.readAsBytes();

      final multipartFile = MultipartFile.fromBytes(
        bytes,
        filename: path.split('/').last,
      );

      final formData = FormData.fromMap({"file": multipartFile});

      final response = await dio.post(
        "http://192.168.1.5:8001/transcribe",
        data: formData,
        options: Options(
          receiveTimeout: const Duration(seconds: 60),
          sendTimeout: const Duration(seconds: 60),
        ),
      );
      return response.data["text"];
    } catch (e) {
      log("Whisper Error: $e");
      return null;
    }
  }

  IconData get micIcon {
    switch (_status) {
      case MicStatus.recording:
        return Icons.stop;
      case MicStatus.processing:
        return Icons.hourglass_top;
      default:
        return Icons.mic;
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
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: 64,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      onPressed: widget.onBack,
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Surah Al-Mulk",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AiModeTheme.fontSerif(
                          22,
                          weight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Ayah 1-5 • Tajweed Mode",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AiModeTheme.fontSans(11, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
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
                        color: _status == MicStatus.recording
                            ? Colors.red
                            : modeColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _status == MicStatus.recording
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
                    if (_status == MicStatus.recording)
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
                      onTap: _status == MicStatus.processing
                          ? null
                          : _handleMicTap,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: _status == MicStatus.recording ? 90 : 100,
                        height: _status == MicStatus.recording ? 90 : 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _status == MicStatus.recording
                                ? [Colors.red.shade900, Colors.red.shade600]
                                : [AiModeTheme.bgCard, AiModeTheme.bgCard],
                          ),
                          border: Border.all(
                            color: _status == MicStatus.recording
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
                          micIcon,
                          color: _status == MicStatus.recording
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
                child: _status == MicStatus.recording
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
        if (_status == MicStatus.results)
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
                          onPressed: () =>
                              setState(() => _status = MicStatus.idle),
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
