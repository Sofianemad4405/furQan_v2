import 'package:furqan/features/chat/domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  MessageModel({required super.role, required super.content});

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(role: map['role'], content: map['content']);
  }

  Map<String, dynamic> toMap() {
    return {'role': role, 'content': content};
  }

  factory MessageModel.fromEntity(MessageEntity entity) {
    return MessageModel(role: entity.role, content: entity.content);
  }
}
