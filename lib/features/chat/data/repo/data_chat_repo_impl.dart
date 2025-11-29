import 'package:furqan/features/chat/data/models/chat_model.dart';
import 'package:furqan/features/chat/data/repo/data_chat_repo_abstract.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/message_entity.dart';
import '../models/message_model.dart';

class DataChatRepoImpl implements DataChatRepoAbstract {
  final supabase = Supabase.instance.client;

  @override
  Future<String> createChat() async {
    final userId = supabase.auth.currentUser!.id;

    final response = await supabase
        .from('chats')
        .insert({'user_id': userId})
        .select()
        .single();

    return response['id'];
  }

  @override
  Future<void> addMessage({
    required String chatId,
    required String role,
    required String content,
  }) async {
    await supabase.from('messages').insert({
      'chat_id': chatId,
      'role': role,
      'content': content,
    });
  }

  @override
  Future<List<MessageModel>> getRecentMessages(String chatId) async {
    final response = await supabase
        .from('messages')
        .select()
        .eq('chat_id', chatId)
        .order('created_at', ascending: true);

    return response.map<MessageModel>((m) => MessageModel.fromMap(m)).toList();
  }

  @override
  Future<String> askGemini(List<MessageEntity> messages) async {
    final body = {
      'messages': messages
          .map((m) => {'role': m.role, 'content': m.content})
          .toList(),
    };

    final res = await supabase.functions.invoke('ask-gemini', body: body);

    return res.data['answer'];
  }

  @override
  Future<String> sendMessage({
    required String chatId,
    required String userMessage,
  }) async {
    await addMessage(chatId: chatId, role: 'user', content: userMessage);

    final history = await getRecentMessages(chatId);

    final answer = await askGemini(history);

    await addMessage(chatId: chatId, role: 'assistant', content: answer);

    return answer;
  }

  @override
  Future<List<ChatModel>> getUserChats() async {
    final userId = supabase.auth.currentUser!.id;

    final response = await supabase
        .from('chats')
        .select('*')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return response.map((e) => ChatModel.fromMap(e)).toList();
  }

  @override
  Future<void> updateChatTitle(String chatId, String title) async {
    try {
      final response = await supabase
          .from('chats')
          .update({'title': title})
          .eq('id', chatId)
          .select();

      print('Update chat title response: $response');
    } catch (e) {
      print('Error updating chat title: $e');
      rethrow;
    }
  }

  @override
  Future<String> generateChatTitle(String firstMessage) async {
    final body = {
      'prompt':
          'اكتب عنوان قصير ومختصر جدًا (4 كلمات كحد أقصى) باللغة العربية لمحادثة تبدأ بهذه الرسالة: "$firstMessage". أكتب العنوان فقط بدون أي شيء آخر.',
    };

    final res = await supabase.functions.invoke('ask-gemini', body: body);

    // Extract the title from the response
    String title = res.data['answer'] ?? firstMessage;

    // Remove quotes if Gemini adds them
    title = title.replaceAll('"', '').replaceAll("'", '').trim();

    // Truncate if still too long
    if (title.length > 50) {
      title = '${title.substring(0, 50)}...';
    }

    return title;
  }
}
