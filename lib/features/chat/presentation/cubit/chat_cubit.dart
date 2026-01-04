import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/features/chat/domain/repo/domain_chat_repo_abstract.dart';

import '../../domain/entities/message_entity.dart';

part 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final DomainChatRepoAbstract repo;
  String? chatId;

  ChatCubit(this.repo) : super(ChatInitial());

  // -----------------------------
  // 1) Create Chat
  // -----------------------------
  Future<void> createChat() async {
    try {
      emit(ChatCreating());

      chatId = await repo.createChat();

      emit(ChatCreated(chatId!));
    } catch (e) {
      log('🔴 Error creating chat: $e');
      String errorMessage = 'chat.errors.createFailed';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(ChatError(errorMessage.tr()));
    }
  }

  // -----------------------------
  // 2) Load Messages
  // -----------------------------
  Future<void> loadMessages() async {
    if (chatId == null) {
      emit(ChatError('chat.errors.noChatId'.tr()));
      return;
    }

    try {
      emit(ChatLoadingMessages());

      final List<MessageEntity> messages = await repo.getRecentMessages(
        chatId!,
      );

      emit(ChatMessagesLoaded(messages));
    } catch (e) {
      log('🔴 Error loading messages: $e');
      String errorMessage = 'chat.errors.loadFailed';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(ChatError(errorMessage.tr()));
    }
  }

  // -----------------------------
  // 3) Send User Message → Ask Gemini → Save Assistant Response
  // -----------------------------
  Future<void> sendMessage(String messageText) async {
    if (chatId == null) {
      emit(const ChatError("chatId غير موجود"));
      return;
    }

    try {
      // Get current messages before sending
      final currentMessages = await repo.getRecentMessages(chatId!);

      // Check if this is the first message (to set chat title)
      final isFirstMessage = currentMessages.isEmpty;

      // Create a temporary user message to show immediately
      final userMessage = MessageEntity(
        role: 'user',
        content: messageText,
        createdAt: DateTime.now(),
      );

      // Add user message to the UI immediately
      final messagesWithUserMsg = [...currentMessages, userMessage];
      emit(ChatSendingMessage(messagesWithUserMsg));

      // Send message to backend and get assistant's reply
      // final String reply = await repo.sendMessage(
      //   chatId: chatId!,
      //   userMessage: messageText,
      // );

      // If this is the first message, generate and set the chat title
      // Do this in parallel with loading messages for better UX
      if (isFirstMessage) {
        _setAutomaticTitle(messageText); // Don't await to not block
      }

      // Reload all messages from backend to get the final state
      final updatedMessages = await repo.getRecentMessages(chatId!);

      emit(ChatMessageSentSuccess(updatedMessages));
    } catch (e) {
      log('🔴 Error sending message: $e');
      String errorMessage = 'chat.errors.sendFailed';
      if (e.toString().contains('SocketException') ||
          e.toString().contains('network_error')) {
        errorMessage = 'errors_network';
      }
      emit(ChatError(errorMessage.tr()));
    }
  }

  // -----------------------------
  // Helper: Set automatic title from first message using Gemini
  // -----------------------------
  Future<void> _setAutomaticTitle(String firstMessage) async {
    try {
      // Ask Gemini to generate a concise title based on the first message
      final title = await repo.generateChatTitle(firstMessage);
      log('Chat title generated: $title');

      // Update the chat title in the database
      log('Updating chat title for chatId: $chatId');
      await repo.updateChatTitle(chatId!, title);
      log('Chat title updated successfully in database');
    } catch (e) {
      // Don't fail the whole operation if title update fails
      log('Failed to generate/update chat title: $e');
    }
  }

  // Future<List<ChatEntity>> getUserChats() async {
  //   try {
  //     final List<ChatEntity> chats = await repo.getUserChats();
  //     return chats;
  //   } catch (e) {
  //     throw Exce
  //   }
  // }
}
