import 'package:flutter/material.dart';
import 'package:furqan/features/ai_mode/data/enums/ai_enums.dart';
import '../theme/ai_mode_theme.dart';
import '../../data/models/chat_message.dart';
import '../widgets/glass_container.dart';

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
    final modeColor = AiModeTheme.getModeColor(widget.mode);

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
                      style: AiModeTheme.fontSans(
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
                          style: AiModeTheme.fontSans(12, color: modeColor),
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
                        : AiModeTheme.bgCard.withOpacity(0.8),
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
                    style: AiModeTheme.fontSans(14, color: Colors.white),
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
            color: AiModeTheme.bgCard.withOpacity(0.9),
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
