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
