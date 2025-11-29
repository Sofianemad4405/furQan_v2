import 'package:furqan/features/chat/data/models/message_model.dart';

class MessageEntity {
  final String role;
  final String content;
  final DateTime createdAt;

  MessageEntity({
    required this.role,
    required this.content,
    required this.createdAt,
  });

  factory MessageEntity.fromModel(MessageModel model) {
    return MessageEntity(
      role: model.role,
      content: model.content,
      createdAt: model.createdAt,
    );
  }
}
