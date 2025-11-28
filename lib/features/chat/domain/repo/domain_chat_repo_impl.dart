import 'package:furqan/features/chat/data/models/message_model.dart';
import 'package:furqan/features/chat/data/repo/data_chat_repo_abstract.dart';
import 'package:furqan/features/chat/domain/entities/chat_entity.dart';
import 'package:furqan/features/chat/domain/entities/message_entity.dart';
import 'package:furqan/features/chat/domain/repo/domain_chat_repo_abstract.dart';

class ChatRepoImpl implements DomainChatRepoAbstract {
  final DataChatRepoAbstract dataChatRepoAbstract;

  ChatRepoImpl({required this.dataChatRepoAbstract});
  @override
  Future<void> addMessage({
    required String chatId,
    required String role,
    required String content,
  }) {
    try {
      return dataChatRepoAbstract.addMessage(
        chatId: chatId,
        role: role,
        content: content,
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<String> askGemini(List<MessageEntity> messages) {
    try {
      return dataChatRepoAbstract.askGemini(
        messages.map((m) => MessageModel.fromEntity(m)).toList(),
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<String> createChat() {
    try {
      return dataChatRepoAbstract.createChat();
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<MessageEntity>> getRecentMessages(String chatId) {
    try {
      return dataChatRepoAbstract
          .getRecentMessages(chatId)
          .then(
            (value) => value.map((m) => MessageEntity.fromModel(m)).toList(),
          );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<String> sendMessage({
    required String chatId,
    required String userMessage,
  }) {
    try {
      return dataChatRepoAbstract.sendMessage(
        chatId: chatId,
        userMessage: userMessage,
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<List<ChatEntity>> getUserChats() {
    try {
      return dataChatRepoAbstract.getUserChats().then(
        (value) => value.map((m) => ChatEntity.fromModel(m)).toList(),
      );
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<void> updateChatTitle(String chatId, String title) {
    try {
      return dataChatRepoAbstract.updateChatTitle(chatId, title);
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  @override
  Future<String> generateChatTitle(String firstMessage) {
    try {
      return dataChatRepoAbstract.generateChatTitle(firstMessage);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
