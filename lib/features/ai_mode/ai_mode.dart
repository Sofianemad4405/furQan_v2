import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

// NOTE: For production, uncomment these after adding dependencies
// import 'package:google_fonts/google_fonts.dart';

// --- Constants & Design System ---

enum LearningMode { hafiz, tajweed, tasmia }

class AppTheme {
  static const bgDark = Color(0xFF020617); // Slate 950
  static const bgCard = Color(0xFF0F172A); // Slate 900

  // Mode Colors
  static const hafizColor = Color(0xFF3B82F6); // Blue 500
  static const tajweedColor = Color(0xFF10B981); // Emerald 500
  static const tasmiaColor = Color(0xFFF59E0B); // Amber 500

  static Color getModeColor(LearningMode mode) {
    switch (mode) {
      case LearningMode.hafiz:
        return hafizColor;
      case LearningMode.tajweed:
        return tajweedColor;
      case LearningMode.tasmia:
        return tasmiaColor;
    }
  }

  static LinearGradient getModeGradient(LearningMode mode) {
    switch (mode) {
      case LearningMode.hafiz:
        return const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF172554)], // Blue 900 -> 950
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case LearningMode.tajweed:
        return const LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF022C22)], // Emerald 900 -> 950
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
      case LearningMode.tasmia:
        return const LinearGradient(
          colors: [Color(0xFF78350F), Color(0xFF451A03)], // Amber 900 -> 950
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
    }
  }

  // Typography helpers (Simulating GoogleFonts.inter/amiri)
  static TextStyle fontSerif(
    double size, {
    FontWeight weight = FontWeight.normal,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: 'Georgia', // Fallback for Amiri/Crimson Text
      fontSize: size,
      fontWeight: weight,
      color: color ?? Colors.white,
    );
  }

  static TextStyle fontSans(
    double size, {
    FontWeight weight = FontWeight.normal,
    Color? color,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color ?? Colors.white,
    );
  }
}

// --- Data Models ---

class ChatMessage {
  final int id;
  final String text;
  final bool isUser;

  ChatMessage({required this.id, required this.text, required this.isUser});
}

// --- Main App Widget ---

// class IslamicAiApp extends StatelessWidget {
//   const IslamicAiApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Islamic AI Assistant',
//       theme: ThemeData.dark().copyWith(
//         scaffoldBackgroundColor: AppTheme.bgDark,
//         colorScheme: const ColorScheme.dark(
//           primary: AppTheme.tajweedColor,
//           surface: AppTheme.bgCard,
//         ),
//       ),
//       home: const MainLayout(),
//     );
//   }
// }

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
                activeColor: AppTheme.getModeColor(_currentMode),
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
        return VoiceScreen(mode: _currentMode);
      case 2:
        return ChatScreen(mode: _currentMode, onBack: () => _switchTab(0));
      default:
        return const SizedBox.shrink();
    }
  }
}

// --- Screens ---

// 1. Home Screen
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
          style: AppTheme.fontSerif(32, weight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          "Ready to continue your journey?",
          style: AppTheme.fontSans(14, color: Colors.grey),
        ),

        const SizedBox(height: 32),

        // Mode Selector
        Text(
          "SELECT LEARNING MODE",
          style: AppTheme.fontSans(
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
              _ModeCard(
                mode: LearningMode.hafiz,
                label: "Memorization",
                arabic: "حافظ القرآن",
                icon: Icons.psychology,
                isSelected: currentMode == LearningMode.hafiz,
                onTap: () => onModeChanged(LearningMode.hafiz),
              ),
              const SizedBox(width: 12),
              _ModeCard(
                mode: LearningMode.tajweed,
                label: "Tajweed",
                arabic: "تحسين التجويد",
                icon: Icons.mic,
                isSelected: currentMode == LearningMode.tajweed,
                onTap: () => onModeChanged(LearningMode.tajweed),
              ),
              const SizedBox(width: 12),
              _ModeCard(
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
          style: AppTheme.fontSans(
            12,
            weight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        const _ActivityItem(
          title: "Surah Al-Kahf Practice",
          subtitle: "2 hours ago • Tajweed Mode",
          color: AppTheme.tajweedColor,
        ),
        const SizedBox(height: 12),
        const _ActivityItem(
          title: "Juz 30 Memorization",
          subtitle: "Yesterday • Hafiz Mode",
          color: AppTheme.hafizColor,
        ),
      ],
    );
  }
}

// 2. Chat Screen
class ChatScreen extends StatefulWidget {
  final LearningMode mode;
  final VoidCallback onBack;

  const ChatScreen({super.key, required this.mode, required this.onBack});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [
    ChatMessage(
      id: 1,
      text:
          "Assalamu Alaykum. I am ready to help you perfect your recitation. Which Surah are we practicing?",
      isUser: false,
    ),
  ];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage() {
    if (_controller.text.isEmpty) return;
    setState(() {
      _messages.add(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch,
          text: _controller.text,
          isUser: true,
        ),
      );
    });
    _controller.clear();

    // Simulate AI typing
    Future.delayed(const Duration(milliseconds: 500)).then((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    Future.delayed(const Duration(milliseconds: 1500)).then((_) {
      setState(() {
        _messages.add(
          ChatMessage(
            id: DateTime.now().millisecondsSinceEpoch,
            text:
                "MashaAllah. The word 'Tabaraka' means 'Blessed is He'. Would you like to check the pronunciation?",
            isUser: false,
          ),
        );
      });
      Future.delayed(const Duration(milliseconds: 100)).then((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final modeColor = AppTheme.getModeColor(widget.mode);

    return Column(
      children: [
        // Header
        GlassContainer(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              IconButton(
                onPressed: widget.onBack,
                icon: const Icon(Icons.chevron_left, color: Colors.white),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      "AI ASSISTANT",
                      style: AppTheme.fontSans(
                        10,
                        weight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome, size: 12, color: modeColor),
                        const SizedBox(width: 4),
                        Text(
                          "Online",
                          style: AppTheme.fontSans(12, color: modeColor),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.more_vert, color: Colors.white),
              ),
            ],
          ),
        ),

        // Messages
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              final msg = _messages[index];
              return Align(
                alignment: msg.isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.8,
                  ),
                  decoration: BoxDecoration(
                    color: msg.isUser
                        ? modeColor
                        : AppTheme.bgCard.withOpacity(0.8),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: msg.isUser
                          ? const Radius.circular(16)
                          : Radius.zero,
                      bottomRight: msg.isUser
                          ? Radius.zero
                          : const Radius.circular(16),
                    ),
                    border: msg.isUser
                        ? null
                        : Border.all(color: Colors.white10),
                  ),
                  child: Text(
                    msg.text,
                    style: AppTheme.fontSans(14, color: Colors.white),
                  ),
                ),
              );
            },
          ),
        ),

        // Input Area
        Container(
          padding: const EdgeInsets.fromLTRB(
            16,
            12,
            16,
            32,
          ), // padded for bottom nav/safe area
          decoration: BoxDecoration(
            color: AppTheme.bgCard.withOpacity(0.9),
            border: const Border(top: BorderSide(color: Colors.white10)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(Icons.mic, size: 20, color: Colors.grey),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _controller,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: "Ask about this ayah...",
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white10,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: _sendMessage,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: modeColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send, size: 20, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// 3. Voice / Recitation Screen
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
    final modeColor = AppTheme.getModeColor(widget.mode);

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
                  style: AppTheme.fontSerif(24, weight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  "Ayah 1-5 • Tajweed Mode",
                  style: AppTheme.fontSans(12, color: Colors.grey),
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
                      style: AppTheme.fontSans(12),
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
                                : [AppTheme.bgCard, AppTheme.bgCard],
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
                            child: _AnimatedBar(
                              color: modeColor,
                              delay: index * 100,
                            ),
                          ),
                        ),
                      )
                    : Text(
                        "Tap to begin recitation",
                        style: AppTheme.fontSans(14, color: Colors.grey),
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
                color: AppTheme.bgCard,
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
                          color: AppTheme.tajweedColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.tajweedColor.withOpacity(0.5),
                          ),
                        ),
                        child: const Text(
                          "94% Accuracy",
                          style: TextStyle(
                            color: AppTheme.tajweedColor,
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
                          "تَبَارَكَ الَّذِي بِيَدِهِ الْمُلْكُ",
                          style: AppTheme.fontSerif(
                            24,
                            weight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Tabāraka alladhī bi-yadihi al-mulk",
                          style: AppTheme.fontSans(14, color: Colors.grey),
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

// --- Components & Widgets ---

// 1. Immersive Entrance
class ImmersiveEntrance extends StatefulWidget {
  final LearningMode mode;
  const ImmersiveEntrance({super.key, required this.mode});

  @override
  State<ImmersiveEntrance> createState() => _ImmersiveEntranceState();
}

class _ImmersiveEntranceState extends State<ImmersiveEntrance>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5)),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getModeColor(widget.mode);
    return Container(
      color: AppTheme.bgDark.withOpacity(0.95),
      child: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _opacityAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Spinning Geometry (Simplified)
                    Transform.rotate(
                      angle: _controller.value * 2 * math.pi,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color.withOpacity(0.5),
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              border: Border.all(color: color, width: 2),
                              shape: BoxShape.rectangle,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      "ENTERING SACRED SPACE",
                      style: AppTheme.fontSans(
                        14,
                        color: color,
                        weight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// 2. Mode Card
class _ModeCard extends StatelessWidget {
  final LearningMode mode;
  final String label;
  final String arabic;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeCard({
    required this.mode,
    required this.label,
    required this.arabic,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getModeColor(mode);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 160,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.1)
              : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color.withOpacity(0.5) : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10)]
              : [],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: isSelected ? color : Colors.grey, size: 24),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: AppTheme.fontSans(
                14,
                weight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(arabic, style: AppTheme.fontSerif(12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}

// 3. Activity Item
class _ActivityItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;

  const _ActivityItem({
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.show_chart, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.fontSans(14, weight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTheme.fontSans(12, color: Colors.grey)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
        ],
      ),
    );
  }
}

// 4. Glass Bottom Nav
class GlassBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final Color activeColor;

  const GlassBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppTheme.bgDark.withOpacity(0.8), AppTheme.bgDark],
        ),
        border: const Border(top: BorderSide(color: Colors.white10)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.menu_book,
            label: "Quran",
            isActive: currentIndex == 0,
            onTap: () => onTap(0),
            color: activeColor,
          ),
          // Center FAB-like button
          GestureDetector(
            onTap: () => onTap(1),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.grey.shade800, Colors.grey.shade900],
                ),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Icon(
                Icons.mic,
                color: currentIndex == 1 ? activeColor : Colors.white,
              ),
            ),
          ),
          _NavItem(
            icon: Icons.chat_bubble_outline,
            label: "AI Guide",
            isActive: currentIndex == 2,
            onTap: () => onTap(2),
            color: activeColor,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final Color color;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isActive ? color : Colors.grey, size: 24),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isActive ? color : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

// 5. Reusable Glass Container
class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: child,
        ),
      ),
    );
  }
}

// 6. Background Painter
class IslamicBackground extends StatelessWidget {
  final LearningMode mode;
  final AnimationController controller;

  const IslamicBackground({
    super.key,
    required this.mode,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base Gradient
        AnimatedContainer(
          duration: const Duration(seconds: 1),
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.5),
              radius: 1.5,
              colors: [
                AppTheme.getModeColor(mode).withOpacity(0.15),
                AppTheme.bgDark,
              ],
            ),
          ),
        ),
        // Rotating Geometry (Simplified pattern)
        Positioned.fill(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              return CustomPaint(
                painter: GeometryPainter(
                  color: Colors.white.withOpacity(0.03),
                  rotation: controller.value * 2 * math.pi,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class GeometryPainter extends CustomPainter {
  final Color color;
  final double rotation;

  GeometryPainter({required this.color, required this.rotation});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.8;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    // Draw two interlaced squares (8-point star base)
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: radius, height: radius),
      paint,
    );
    canvas.rotate(math.pi / 4);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: radius, height: radius),
      paint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GeometryPainter oldDelegate) => true;
}

// 7. Visualizer Bar
class _AnimatedBar extends StatefulWidget {
  final Color color;
  final int delay;
  const _AnimatedBar({required this.color, required this.delay});

  @override
  State<_AnimatedBar> createState() => _AnimatedBarState();
}

class _AnimatedBarState extends State<_AnimatedBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 4,
          height: 10 + (_controller.value * 20),
          decoration: BoxDecoration(
            color: widget.color,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      },
    );
  }
}
