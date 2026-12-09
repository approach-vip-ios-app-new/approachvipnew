import 'package:equatable/equatable.dart';

enum ChatKind { direct, community, support }

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.body,
    required this.isMine,
    this.timestampLabel = 'Just now',
  });

  final String id;
  final String senderName;
  final String body;
  final bool isMine;
  final String timestampLabel;

  @override
  List<Object?> get props => [id, senderName, body, isMine, timestampLabel];
}

class ChatThread extends Equatable {
  const ChatThread({
    required this.id,
    required this.title,
    required this.subtitle,
    this.initials = '',
    this.gradientIndex = 0,
    this.kind = ChatKind.direct,
    this.messages = const [],
  });

  final String id;
  final String title;
  final String subtitle;
  final String initials;
  final int gradientIndex;
  final ChatKind kind;
  final List<ChatMessage> messages;

  ChatThread copyWith({
    String? subtitle,
    List<ChatMessage>? messages,
  }) {
    return ChatThread(
      id: id,
      title: title,
      subtitle: subtitle ?? this.subtitle,
      initials: initials,
      gradientIndex: gradientIndex,
      kind: kind,
      messages: messages ?? this.messages,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        initials,
        gradientIndex,
        kind,
        messages,
      ];
}
