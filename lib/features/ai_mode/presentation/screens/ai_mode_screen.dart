import 'package:flutter/material.dart';
import 'package:furqan/features/ai_mode/data/enums/ai_enums.dart';
import '../theme/ai_mode_theme.dart';
import '../widgets/islamic_background.dart';
import '../widgets/immersive_entrance.dart';
import '../widgets/glass_bottom_nav.dart';
import 'home_screen.dart';
import 'voice_screen.dart';
import 'chat_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> with TickerProviderStateMixin {
  LearningMode _currentMode = LearningMode.tajweed;
  int _currentIndex = 0; // 0: Home, 1: Recite, 2: Chat
  bool _showEntrance = false;

  // Background Animation Controller
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  void _switchTab(int index) {
    if (index != 0 && _currentIndex == 0) {
      // Trigger entrance animation when leaving Home
      setState(() => _showEntrance = true);
      // Wait for animation then switch
      Future.delayed(const Duration(seconds: 2), () {
        setState(() {
          _showEntrance = false;
          _currentIndex = index;
        });
      });
    } else {
      setState(() => _currentIndex = index);
    }
  }

  void _switchMode(LearningMode mode) {
    setState(() => _currentMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allow content behind bottom nav
      body: Stack(
        children: [
          // 1. Dynamic Background
          IslamicBackground(mode: _currentMode, controller: _bgController),

          // 2. Main Content
          SafeArea(
            bottom: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              child: _buildCurrentScreen(),
            ),
          ),

          // 3. Immersive Entrance Overlay
          if (_showEntrance) ImmersiveEntrance(mode: _currentMode),

          // 4. Custom Bottom Navigation
          if (!_showEntrance)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: GlassBottomNav(
                currentIndex: _currentIndex,
                onTap: _switchTab,
                activeColor: AiModeTheme.getModeColor(_currentMode),
                isShown: _currentIndex != 2 && _currentIndex != 1,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return HomeScreen(
          currentMode: _currentMode,
          onModeChanged: _switchMode,
        );
      case 1:
        return VoiceScreen(
          mode: _currentMode,
          onBack: () {
            setState(() {
              _currentIndex = 0;
            });
          },
        );
      case 2:
        return ChatScreen(mode: _currentMode, onBack: () => _switchTab(0));
      default:
        return const SizedBox.shrink();
    }
  }
}
