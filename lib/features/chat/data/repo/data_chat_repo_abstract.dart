import 'package:furqan/features/chat/data/models/chat_model.dart';
import 'package:furqan/features/chat/data/models/message_model.dart';

abstract class DataChatRepoAbstract {
  Future<String> createChat();
  Future<void> addMessage({
    required String chatId,
    required String role, // "user" or "assistant"
    required String content,
  });

  Future<List<MessageModel>> getRecentMessages(String chatId);
  Future<String> askGemini(List<MessageModel> messages);
  Future<String> sendMessage({
    required String chatId,
    required String userMessage,
  });
  Future<List<ChatModel>> getUserChats();
  Future<void> updateChatTitle(String chatId, String title);
  Future<String> generateChatTitle(String firstMessage);
}
