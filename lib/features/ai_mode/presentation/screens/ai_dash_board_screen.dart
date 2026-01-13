import 'package:flutter/material.dart';
import 'package:furqan/core/di/get_it_service.dart';
import 'package:furqan/core/services/prefs.dart';
import 'package:furqan/features/ai_mode/ai.dart';
import 'package:furqan/features/ai_mode/data/consts/app_colors.dart';
import 'package:furqan/features/ai_mode/data/models/mode_config.dart';
import 'package:furqan/features/ai_mode/presentation/screens/activity_details_page.dart';
import 'package:furqan/features/ai_mode/presentation/screens/chat_page.dart';
import 'package:furqan/features/ai_mode/presentation/screens/surah_selection_page.dart';
import 'package:furqan/features/ai_mode/presentation/widgets/feature_button.dart';
import 'package:furqan/features/ai_mode/presentation/widgets/glass_panel.dart';
import 'package:iconsax/iconsax.dart';

class AiDashboardScreen extends StatefulWidget {
  const AiDashboardScreen({super.key});

  @override
  State<AiDashboardScreen> createState() => _AiDashboardScreenState();
}

class _AiDashboardScreenState extends State<AiDashboardScreen> {
  ModeConfig _activeMode = kModes[0]; // Default Hafiz
  String? name;

  @override
  void initState() {
    final prefs = sl<Prefs>();
    name = prefs.name;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AIModeColors.bgDark,
      body: Stack(
        children: [
          // Dynamic Background
          AnimatedContainer(
            duration: const Duration(seconds: 1),
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.8, -0.8),
                radius: 1.5,
                colors: [
                  _activeMode.baseColor.withValues(alpha: 0.4),
                  AIModeColors.bgDark,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(), // Exit AI
                        child: const Row(
                          children: [
                            Icon(Iconsax.close_circle, color: Colors.white70),
                            SizedBox(width: 8),
                            Text(
                              "Exit Mode",
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _activeMode.accentColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _activeMode.accentColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.circle,
                              size: 8,
                              color: Colors.green,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "ONLINE",
                              style: TextStyle(
                                color: _activeMode.accentColor,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                Text(
                  "Salam, $name",
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Select your focus for this session.",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 30),

                // Mode Selector
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: kModes.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final mode = kModes[index];
                      final isSelected = mode.id == _activeMode.id;
                      return GestureDetector(
                        onTap: () => setState(() => _activeMode = mode),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 160,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? mode.baseColor.withValues(alpha: 0.3)
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? mode.accentColor
                                  : Colors.transparent,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    mode.icon,
                                    color: isSelected
                                        ? mode.accentColor
                                        : Colors.grey,
                                    size: 20,
                                  ),
                                  const Spacer(),
                                  if (isSelected)
                                    Icon(
                                      Icons.circle,
                                      size: 8,
                                      color: mode.accentColor,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                mode.label,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                // Features Grid
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      // AI Guide Button
                      Expanded(
                        child: FeatureButton(
                          title: "AI Guide",
                          subtitle: "Ask Noor",
                          icon: Iconsax.message,
                          color: _activeMode.accentColor,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatPage(mode: _activeMode),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 15),
                      // Start Session Button
                      Expanded(
                        child: FeatureButton(
                          title: "Start Session",
                          subtitle: "Begin ${_activeMode.label}",
                          icon: Iconsax.microphone_24,
                          color: _activeMode.accentColor,
                          onTap: () {
                            // MANDATORY STEP 1: Select Surah
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    SurahSelectionPage(mode: _activeMode),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Recent Activity Timeline
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: GlassPanel(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "RECENT ACTIVITY",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 15),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _activeMode.accentColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Iconsax.play4,
                                color: _activeMode.accentColor,
                              ),
                            ),
                            title: const Text(
                              "Surah Al-Mulk",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              "Ayah 1-5 • ${_activeMode.label}",
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.chevron_right,
                              color: Colors.grey,
                            ),
                            onTap: () {
                              // Navigate to Report
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ActivityDetailsPage(
                                    mode: _activeMode,
                                    surahName: "Surah Al-Mulk",
                                    score: 94,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
