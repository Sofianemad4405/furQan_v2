part of 'chat_cubit.dart';

sealed class ChatState extends Equatable {
  const ChatState();
  @override
  List<Object?> get props => [];
}

/// لما مفيش أي data لسه
final class ChatInitial extends ChatState {}

/// لما بننشئ شات جديد
final class ChatCreating extends ChatState {}

/// لما الشات اتعمل بنجاح
final class ChatCreated extends ChatState {
  final String chatId;
  const ChatCreated(this.chatId);

  @override
  List<Object?> get props => [chatId];
}

/// تحميل الرسائل
final class ChatLoadingMessages extends ChatState {}

/// الرسائل اتعملها load
final class ChatMessagesLoaded extends ChatState {
  final List<MessageEntity> messages;
  const ChatMessagesLoaded(this.messages);

  @override
  List<Object?> get props => [messages];
}

/// لما نكون بنبعت رسالة والمساعد لسه بيرد
final class ChatSendingMessage extends ChatState {
  final List<MessageEntity> messages;
  const ChatSendingMessage(this.messages);

  @override
  List<Object?> get props => [messages];
}

/// رد Gemini وصل
final class ChatMessageSentSuccess extends ChatState {
  final List<MessageEntity> messages;
  const ChatMessageSentSuccess(this.messages);

  @override
  List<Object?> get props => [messages];
}

/// Error عام لأي خطوة
final class ChatError extends ChatState {
  final String message;
  const ChatError(this.message);

  @override
  List<Object?> get props => [message];
}
