import 'package:furqan/features/chat/domain/entities/chat_entity.dart';
import 'package:furqan/features/chat/domain/entities/message_entity.dart';

abstract class DomainChatRepoAbstract {
  Future<String> createChat();

  Future<void> addMessage({
    required String chatId,
    required String role,
    required String content,
  });

  Future<List<MessageEntity>> getRecentMessages(String chatId);

  Future<String> askGemini(List<MessageEntity> messages);

  Future<String> sendMessage({
    required String chatId,
    required String userMessage,
  });
  Future<List<ChatEntity>> getUserChats();
  Future<void> updateChatTitle(String chatId, String title);
  Future<String> generateChatTitle(String firstMessage);
}
