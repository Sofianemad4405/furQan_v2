import 'package:furqan/features/chat/domain/entities/chat_entity.dart';

class ChatModel extends ChatEntity {
  ChatModel({required super.id, required super.createdAt, super.title});

  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      id: map['id'],
      createdAt: map['created_at'],
      title: map['title'], // لو عايز تعمل title في DB
    );
  }
  factory ChatModel.fromEntity(ChatEntity entity) {
    return ChatModel(
      id: entity.id,
      createdAt: entity.createdAt,
      title: entity.title,
    );
  }
}
