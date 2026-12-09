import 'package:equatable/equatable.dart';

import 'package:approachable/features/chat/domain/entities/chat_thread.dart';

sealed class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

final class ChatInitial extends ChatState {
  const ChatInitial();
}

final class ChatLoading extends ChatState {
  const ChatLoading();
}

final class ChatsLoaded extends ChatState {
  const ChatsLoaded({
    required this.threads,
    this.query = '',
  });

  final List<ChatThread> threads;
  final String query;

  List<ChatThread> get filteredThreads {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return threads;
    return threads
        .where(
          (t) =>
              t.title.toLowerCase().contains(trimmed) ||
              t.subtitle.toLowerCase().contains(trimmed),
        )
        .toList();
  }

  List<ChatThread> get communityAndSupport => filteredThreads
      .where(
        (t) => t.kind == ChatKind.community || t.kind == ChatKind.support,
      )
      .toList();

  List<ChatThread> get directThreads =>
      filteredThreads.where((t) => t.kind == ChatKind.direct).toList();

  @override
  List<Object?> get props => [threads, query];
}

final class ChatThreadLoaded extends ChatState {
  const ChatThreadLoaded(this.thread);

  final ChatThread thread;

  @override
  List<Object?> get props => [thread];
}

final class ChatError extends ChatState {
  const ChatError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
