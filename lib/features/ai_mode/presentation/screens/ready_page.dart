import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:furqan/features/ai_mode/data/consts/app_colors.dart';
import 'package:furqan/features/ai_mode/data/models/mode_config.dart';
import 'package:furqan/features/ai_mode/presentation/screens/active_session_page.dart';
import 'package:furqan/features/ai_mode/presentation/widgets/glass_panel.dart';

class ReadyPage extends StatelessWidget {
  final ModeConfig mode;
  final Map<String, dynamic> surah;
  final Map<String, int> range;

  const ReadyPage({
    super.key,
    required this.mode,
    required this.surah,
    required this.range,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AIModeColors.bgDark,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: mode.baseColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: mode.accentColor.withOpacity(0.5)),
                ),
                child: Icon(Icons.mic, size: 40, color: mode.accentColor),
              ),
              const SizedBox(height: 30),
              const Text(
                "READY TO START",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                surah['nameEn'],
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'serif',
                ),
              ),
              Text(
                surah['nameAr'],
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.grey,
                  fontFamily: 'serif',
                ),
              ),
              const SizedBox(height: 40),

              GlassPanel(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Goal",
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          Text(
                            mode.label,
                            style: TextStyle(
                              color: mode.accentColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(width: 1, height: 30, color: Colors.white10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            "Range",
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                          Text(
                            "Ayah ${range['start']}-${range['end']}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ActiveSessionPage(
                        mode: mode,
                        surah: surah,
                        range: range,
                        openAiApiKey: dotenv.env['OPENAI_API_KEY']!,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.mic),
                label: const Text("Begin Session"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: mode.baseColor,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
