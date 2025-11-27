import 'package:furqan/features/chat/data/models/chat_model.dart';

class ChatEntity {
  final String id;
  final String? title;
  final String createdAt;

  ChatEntity({required this.id, required this.createdAt, this.title});
  factory ChatEntity.fromModel(ChatModel model) {
    return ChatEntity(
      id: model.id,
      createdAt: model.createdAt,
      title: model.title,
    );
  }
}
