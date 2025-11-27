import 'package:furqan/features/chat/data/models/message_model.dart';

class MessageEntity {
  final String role;
  final String content;

  MessageEntity({required this.role, required this.content});

  factory MessageEntity.fromModel(MessageModel model) {
    return MessageEntity(role: model.role, content: model.content);
  }
}
