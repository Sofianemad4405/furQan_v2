import 'package:furqan/features/chat/domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  MessageModel({
    required super.role,
    required super.content,
    required super.createdAt,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      role: map['role'],
      content: map['content'],
      createdAt: DateTime.parse(map['created_at']), // Parse string to DateTime
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'role': role,
      'content': content,
      'created_at': createdAt.toIso8601String(), // Convert DateTime to string
    };
  }

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(
      role: entity.role,
      content: entity.content,
      createdAt: entity.createdAt,
    );
  }
}
