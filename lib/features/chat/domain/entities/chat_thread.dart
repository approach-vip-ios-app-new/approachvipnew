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
    this.otherMemberId,
    this.initials = '',
    this.gradientIndex = 0,
    this.kind = ChatKind.direct,
    this.messages = const [],
    this.unreadCount = 0,
  });

  final String id;
  final String title;
  final String subtitle;
  final String? otherMemberId;
  final String initials;
  final int gradientIndex;
  final ChatKind kind;
  final List<ChatMessage> messages;
  final int unreadCount;

  ChatThread copyWith({
    String? subtitle,
    String? otherMemberId,
    List<ChatMessage>? messages,
    int? unreadCount,
  }) {
    return ChatThread(
      id: id,
      title: title,
      subtitle: subtitle ?? this.subtitle,
      otherMemberId: otherMemberId ?? this.otherMemberId,
      initials: initials,
      gradientIndex: gradientIndex,
      kind: kind,
      messages: messages ?? this.messages,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        subtitle,
        otherMemberId,
        initials,
        gradientIndex,
        kind,
        messages,
        unreadCount,
      ];
}
