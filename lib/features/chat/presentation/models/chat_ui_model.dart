enum MessageSender { user, agent }

class ChatMessage {
  final String id;
  final String text;
  final MessageSender sender;
  final DateTime timestamp;
  final String? imageUrl;
  final String? audioUrl;

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.timestamp,
    this.imageUrl,
    this.audioUrl,
  });
}

class ChatSummary {
  final String id;
  final String title;
  final String lastMessage;
  final DateTime timestamp;

  ChatSummary({
    required this.id,
    required this.title,
    required this.lastMessage,
    required this.timestamp,
  });
}
