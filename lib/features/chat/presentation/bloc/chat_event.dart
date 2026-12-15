import 'package:equatable/equatable.dart';

sealed class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

final class ChatsRequested extends ChatEvent {
  const ChatsRequested();
}

final class ChatSearchChanged extends ChatEvent {
  const ChatSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class ChatThreadRequested extends ChatEvent {
  const ChatThreadRequested(this.chatId);

  final String chatId;

  @override
  List<Object?> get props => [chatId];
}

final class ChatMessageSent extends ChatEvent {
  const ChatMessageSent({
    required this.chatId,
    required this.body,
  });

  final String chatId;
  final String body;

  @override
  List<Object?> get props => [chatId, body];
}

final class ChatIncomingMessageReceived extends ChatEvent {
  const ChatIncomingMessageReceived({
    required this.connectionId,
    required this.id,
    required this.body,
    required this.fromMe,
    required this.createdAt,
  });

  final String connectionId;
  final String id;
  final String body;
  final bool fromMe;
  final String createdAt;

  @override
  List<Object?> get props => [connectionId, id, body, fromMe, createdAt];
}
