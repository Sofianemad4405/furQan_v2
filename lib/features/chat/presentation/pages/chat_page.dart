import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import '../../domain/entities/message_entity.dart';
import '../cubit/chat_cubit.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/chat_input_bar.dart';

class ChatPage extends StatefulWidget {
  final String chatId;
  final String chatTitle;

  const ChatPage({super.key, required this.chatId, required this.chatTitle});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isSending = false;

  @override
  void initState() {
    super.initState();
    // Set chatId and load messages
    final cubit = context.read<ChatCubit>();
    cubit.chatId = widget.chatId;
    cubit.loadMessages();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSendText(String text) {
    if (text.trim().isEmpty) return;
    context.read<ChatCubit>().sendMessage(text.trim());
  }

  void _handleSendImage() {
    // TODO: Implement image sending later
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Image sending coming soon!')));
  }

  void _handleSendVoice() {
    // TODO: Implement voice sending later
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Voice sending coming soon!')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(widget.chatTitle),
        actions: [
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: BlocConsumer<ChatCubit, ChatState>(
        listener: (context, state) {
          if (state is ChatError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }

          if (state is ChatSendingMessage) {
            setState(() => _isSending = true);
            _scrollToBottom();
          }

          if (state is ChatMessageSentSuccess) {
            setState(() => _isSending = false);
            _scrollToBottom();
          }

          if (state is ChatMessagesLoaded) {
            _scrollToBottom();
          }
        },
        builder: (context, state) {
          // Handle loading state
          if (state is ChatLoadingMessages) {
            return const Center(child: CircularProgressIndicator());
          }

          // Get messages from state
          List<MessageEntity> messages = [];
          if (state is ChatMessagesLoaded) {
            messages = state.messages;
          } else if (state is ChatSendingMessage) {
            messages = state.messages;
          } else if (state is ChatMessageSentSuccess) {
            messages = state.messages;
          }

          return Padding(
            padding: const EdgeInsets.only(
              bottom: 80,
            ), // Extra space for bottom nav bar
            child: Column(
              children: [
                Expanded(
                  child: messages.isEmpty
                      ? Center(
                          child: Text(
                            'لا توجد رسائل بعد\nابدأ المحادثة!',
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount: messages.length + (_isSending ? 1 : 0),
                          itemBuilder: (context, index) {
                            // Show loading indicator for assistant's reply
                            if (_isSending && index == messages.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                child: Row(
                                  children: [
                                    const SizedBox(width: 16),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade300,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation(
                                                    Colors.grey.shade600,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'يكتب...',
                                            textDirection: TextDirection.rtl,
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            final msg = messages[index];
                            final isUser = msg.role == 'user';

                            return ChatBubble(
                              message: msg.content,
                              isUser: isUser,
                              timestamp: msg.createdAt,
                            );
                          },
                        ),
                ),
                ChatInputBar(
                  onSendText: _handleSendText,
                  onSendImage: _handleSendImage,
                  onSendVoice: _handleSendVoice,
                ),
                const Gap(16),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
