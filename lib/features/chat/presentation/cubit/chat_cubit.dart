import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:furqan/features/chat/domain/entities/chat_entity.dart';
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
      emit(ChatError("فشل في إنشاء محادثة: $e"));
    }
  }

  // -----------------------------
  // 2) Load Messages
  // -----------------------------
  Future<void> loadMessages() async {
    if (chatId == null) {
      emit(const ChatError("chatId غير موجود"));
      return;
    }

    try {
      emit(ChatLoadingMessages());

      final List<MessageEntity> messages = await repo.getRecentMessages(
        chatId!,
      );

      emit(ChatMessagesLoaded(messages));
    } catch (e) {
      emit(ChatError("فشل في تحميل الرسائل: $e"));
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
      // نجيب الرسائل الحالية قبل الإرسال
      final currentMessages = await repo.getRecentMessages(chatId!);
      emit(ChatSendingMessage(currentMessages));

      // المساعد يرد
      final String reply = await repo.sendMessage(
        chatId: chatId!,
        userMessage: messageText,
      );

      // نعمل reload للرسائل بعد الإرسال
      final updatedMessages = await repo.getRecentMessages(chatId!);

      emit(ChatMessageSentSuccess(updatedMessages));
    } catch (e) {
      log(e.toString());
      emit(ChatError("فشل في إرسال الرسالة: $e"));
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
