import 'package:furqan/features/chat/domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  MessageModel({
    required super.role,
    required super.content,
    required super.createdAt,
  });

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    // Parse the timestamp and convert from UTC to local time
    final utcTime = DateTime.parse(map['created_at']);
    final localTime = utcTime.toLocal();

    return MessageModel(
      role: map['role'],
      content: map['content'],
      createdAt: localTime, // Use local time instead of UTC
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'role': role,
      'content': content,
      'created_at': createdAt
          .toUtc()
          .toIso8601String(), // Convert to UTC before saving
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
