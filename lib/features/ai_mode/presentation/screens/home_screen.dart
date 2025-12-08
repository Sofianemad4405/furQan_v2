import 'package:flutter/material.dart';
import 'package:furqan/features/ai_mode/data/enums/ai_enums.dart';
import '../theme/ai_mode_theme.dart';
import '../widgets/mode_card.dart';
import '../widgets/activity_item.dart';

class HomeScreen extends StatelessWidget {
  final LearningMode currentMode;
  final Function(LearningMode) onModeChanged;

  const HomeScreen({
    super.key,
    required this.currentMode,
    required this.onModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        // Header
        Text(
          "Salam, Ahmad",
          style: AiModeTheme.fontSerif(32, weight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "Ready to continue your journey?",
          style: AiModeTheme.fontSans(14, color: Colors.grey),
        ),

        const SizedBox(height: 32),

        // Mode Selector
        Text(
          "SELECT LEARNING MODE",
          style: AiModeTheme.fontSans(
            12,
            weight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              ModeCard(
                mode: LearningMode.hafiz,
                label: "Memorization",
                arabic: "حافظ القرآن",
                icon: Icons.psychology,
                isSelected: currentMode == LearningMode.hafiz,
                onTap: () => onModeChanged(LearningMode.hafiz),
              ),
              const SizedBox(width: 12),
              ModeCard(
                mode: LearningMode.tajweed,
                label: "Tajweed",
                arabic: "تحسين التجويد",
                icon: Icons.mic,
                isSelected: currentMode == LearningMode.tajweed,
                onTap: () => onModeChanged(LearningMode.tajweed),
              ),
              const SizedBox(width: 12),
              ModeCard(
                mode: LearningMode.tasmia,
                label: "Recitation",
                arabic: "مراجعة / تسميع",
                icon: Icons.record_voice_over,
                isSelected: currentMode == LearningMode.tasmia,
                onTap: () => onModeChanged(LearningMode.tasmia),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        // Recent Activity
        Text(
          "RECENT ACTIVITY",
          style: AiModeTheme.fontSans(
            12,
            weight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        const ActivityItem(
          title: "Surah Al-Kahf Practice",
          subtitle: "2 hours ago • Tajweed Mode",
          color: AiModeTheme.tajweedColor,
        ),
        const SizedBox(height: 12),
        const ActivityItem(
          title: "Juz 30 Memorization",
          subtitle: "Yesterday • Hafiz Mode",
          color: AiModeTheme.hafizColor,
        ),
      ],
    );
  }
}
