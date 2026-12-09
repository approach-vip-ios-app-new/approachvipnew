import '../../domain/entities/chat_thread.dart';

class ChatMockDataSource {
  final Map<String, ChatThread> _threads = {
    'community': const ChatThread(
      id: 'community',
      title: 'Community chat',
      subtitle: 'Chat with everyone on Approachable',
      kind: ChatKind.community,
      messages: [
        ChatMessage(
          id: 'cm1',
          senderName: 'Emily',
          body: 'Anyone heading to the Sunset Jazz courtyard tonight?',
          isMine: false,
          timestampLabel: '2:15 PM',
        ),
        ChatMessage(
          id: 'cm2',
          senderName: 'Marcus',
          body: 'Yes! Grabbing coffee nearby first.',
          isMine: false,
          timestampLabel: '2:18 PM',
        ),
      ],
    ),
    'support': const ChatThread(
      id: 'support',
      title: 'Approachable',
      subtitle: 'Questions & support',
      kind: ChatKind.support,
      messages: [
        ChatMessage(
          id: 'sm1',
          senderName: 'Approachable',
          body: 'Welcome! Ask us anything about Approachable or your account.',
          isMine: false,
          timestampLabel: 'Today',
        ),
      ],
    ),
    'c1': const ChatThread(
      id: 'c1',
      title: 'Emily Carter',
      subtitle: 'That pop-up was so fun!',
      initials: 'EC',
      gradientIndex: 0,
      messages: [
        ChatMessage(
          id: 'm1',
          senderName: 'Emily',
          body: "Hey! Saw we're both near Silver Lake 👋",
          isMine: false,
          timestampLabel: '1:05 PM',
        ),
        ChatMessage(
          id: 'm2',
          senderName: 'You',
          body: 'Haha yes! Just finished a coffee nearby.',
          isMine: true,
          timestampLabel: '1:07 PM',
        ),
        ChatMessage(
          id: 'm3',
          senderName: 'Emily',
          body: 'That pop-up was so fun!',
          isMine: false,
          timestampLabel: '1:10 PM',
        ),
      ],
    ),
  };

  Future<List<ChatThread>> getChats() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return _threads.values.toList();
  }

  Future<ChatThread> getChatThread(String chatId) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _threads[chatId] ??
        ChatThread(
          id: chatId,
          title: 'Connection',
          subtitle: 'Open conversation',
          initials: 'CN',
          messages: const [],
        );
  }

  Future<ChatThread> sendMessage({
    required String chatId,
    required String body,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final current = await getChatThread(chatId);
    final newMsg = ChatMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      senderName: 'You',
      body: body.trim(),
      isMine: true,
      timestampLabel: 'Sent',
    );
    final updated = current.copyWith(
      subtitle: body.trim(),
      messages: [...current.messages, newMsg],
    );
    _threads[chatId] = updated;
    return updated;
  }
}
