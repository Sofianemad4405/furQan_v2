import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:furqan/features/ai_mode/data/consts/app_colors.dart';
import 'package:furqan/features/ai_mode/data/models/mode_config.dart';
import 'package:furqan/features/ai_mode/presentation/screens/ready_page.dart';
import 'package:furqan/features/ai_mode/presentation/widgets/glass_panel.dart';

class AyahRangePage extends StatefulWidget {
  final ModeConfig mode;
  final Map<String, dynamic> surah;
  final int initialStart;

  const AyahRangePage({
    super.key,
    required this.mode,
    required this.surah,
    this.initialStart = 1,
  });

  @override
  State<AyahRangePage> createState() => _AyahRangePageState();
}

class _AyahRangePageState extends State<AyahRangePage> {
  late int start;
  late int end;

  @override
  void initState() {
    super.initState();
    start = widget.initialStart;
    end = math.min(widget.initialStart + 9, widget.surah['ayahs']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AIModeColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Row(
                      children: [
                        Icon(Icons.arrow_back, color: Colors.grey),
                        SizedBox(width: 8),
                        Text(
                          "Select Surah",
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "Set ${widget.mode.label} Goal",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "Surah ${widget.surah['nameEn']}",
                    style: TextStyle(color: widget.mode.accentColor),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    GlassPanel(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Text(
                              "SESSION TARGET",
                              style: TextStyle(
                                color: Colors.grey.withValues(alpha: 0.7),
                                fontSize: 10,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Ayah $start to $end",
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "${end - start + 1} Ayahs Total",
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Simple Steppers
                    _buildStepper(
                      "Start Ayah",
                      start,
                      (val) => setState(() => start = val.clamp(1, end)),
                    ),
                    const SizedBox(height: 20),
                    _buildStepper(
                      "End Ayah",
                      end,
                      (val) => setState(
                        () => end =
                            val.clamp(start, widget.surah['ayahs']) as int,
                      ),
                    ),

                    const Spacer(),

                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReadyPage(
                              mode: widget.mode,
                              surah: widget.surah,
                              range: {'start': start, 'end': end},
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text("Start Session"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.mode.baseColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepper(String label, int value, Function(int) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove, size: 18),
                onPressed: () => onChanged(value - 1),
              ),
              Text(
                "$value",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add, size: 18),
                onPressed: () => onChanged(value + 1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
