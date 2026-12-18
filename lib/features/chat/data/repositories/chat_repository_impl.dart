import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../auth_onboarding/data/datasources/auth_onboarding_remote_datasource.dart';
import '../../domain/entities/chat_thread.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_mock_datasource.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(
    this._dataSource, {
    this._remoteDataSource,
    this._authRemoteDataSource,
    this._useMockData = true,
  });

  final ChatMockDataSource _dataSource;
  final ChatRemoteDataSource? _remoteDataSource;
  final AuthOnboardingRemoteDataSource? _authRemoteDataSource;
  final bool _useMockData;

  final Map<String, ChatThread> _connectionMeta = {};
  final Map<String, Set<String>> _otherMemberIds = {};
  String? _myUid;
  String? _myPublicId;

  bool _isLocalSpecialThread(String chatId) =>
      chatId == 'community' || chatId == 'support';

  String _initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'AP';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Future<(String?, String?)> _resolveMyIds() async {
    if ((_myUid != null && _myUid!.isNotEmpty) ||
        (_myPublicId != null && _myPublicId!.isNotEmpty)) {
      return (_myUid, _myPublicId);
    }
    final auth = _authRemoteDataSource;
    if (auth == null) return (null, null);
    final res = await auth.getMe();
    res.fold((_) {}, (me) {
      if (me.uid.isNotEmpty) _myUid = me.uid;
      if (me.publicId != null && me.publicId!.isNotEmpty) {
        _myPublicId = me.publicId;
      }
    });
    return (_myUid, _myPublicId);
  }

  ChatThread _mapConnection(Map<String, dynamic> json, [int index = 0]) {
    final other = json['otherMember'] as Map<String, dynamic>? ??
        json['other_member'] as Map<String, dynamic>? ??
        json['member'] as Map<String, dynamic>? ??
        const {};
    final id = (json['id'] ?? json['connectionId'] ?? '').toString();
    final otherIds = <String>{
      for (final key in ['publicId', 'public_id', 'id', 'uid'])
        if (other[key] != null && other[key].toString().isNotEmpty)
          other[key].toString(),
    };
    if (id.isNotEmpty && otherIds.isNotEmpty) {
      _otherMemberIds[id] = otherIds;
    }
    final name = (other['name'] ?? json['name'] ?? 'Connection').toString();
    final lastMsg = json['lastMessage'] ?? json['last_message'];
    final subtitle = lastMsg is Map<String, dynamic>
        ? (lastMsg['body'] as String? ?? 'Connected')
        : (lastMsg is String && lastMsg.isNotEmpty ? lastMsg : 'Connected');
    final otherPrimaryId = (other['publicId'] ??
            other['public_id'] ??
            other['id'] ??
            other['uid'])
        ?.toString();
    final unreadRaw = json['unreadCount'] ?? json['unread_count'];
    final unreadCount = unreadRaw is int
        ? unreadRaw
        : int.tryParse(unreadRaw?.toString() ?? '') ?? 0;
    final thread = ChatThread(
      id: id,
      title: name,
      subtitle: subtitle,
      otherMemberId:
          otherPrimaryId != null && otherPrimaryId.isNotEmpty ? otherPrimaryId : null,
      initials: _initialsFor(name),
      gradientIndex: index % 6,
      kind: ChatKind.direct,
      unreadCount: unreadCount,
    );
    _connectionMeta[id] = thread;
    return thread;
  }

  List<ChatMessage> _mapMessages(
    String chatId,
    Map<String, dynamic> json,
    String? myUid,
    String? myPublicId,
    String otherName,
  ) {
    final raw = json['messages'] ?? json['results'];
    if (raw is! List) return const [];
    final otherIds = _otherMemberIds[chatId] ?? const <String>{};
    final out = <ChatMessage>[];
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      final isMineField = (item['isMine'] ??
          item['mine'] ??
          item['is_mine'] ??
          item['fromMe'] ??
          item['from_me']) as bool?;
      final senderRaw = item['senderId'] ??
          item['sender_id'] ??
          item['senderPublicId'] ??
          item['sender_public_id'] ??
          item['senderUid'] ??
          item['sender_uid'] ??
          item['sender'];
      final senderId = senderRaw is Map<String, dynamic>
          ? (senderRaw['publicId'] ??
                  senderRaw['public_id'] ??
                  senderRaw['id'] ??
                  senderRaw['uid'])
              ?.toString()
          : senderRaw?.toString();
      final matchesMe = senderId != null &&
          senderId.isNotEmpty &&
          ((myPublicId != null && senderId == myPublicId) ||
              (myUid != null && senderId == myUid));
      final matchesOther =
          senderId != null && senderId.isNotEmpty && otherIds.contains(senderId);
      final isMine = isMineField ??
          (matchesMe
              ? true
              : (otherIds.isNotEmpty && senderId != null && senderId.isNotEmpty
                  ? !matchesOther
                  : false));
      out.add(
        ChatMessage(
          id: (item['id'] ?? '').toString(),
          senderName: isMine ? 'You' : otherName,
          body: (item['body'] as String?) ?? '',
          isMine: isMine,
          timestampLabel:
              (item['createdAt'] ?? item['created_at'] ?? '').toString(),
        ),
      );
    }
    // Order oldest-first (top) to newest-first (bottom)
    out.sort((a, b) => a.timestampLabel.compareTo(b.timestampLabel));
    return out;
  }

  @override
  Future<Either<Failure, List<ChatThread>>> getChats() async {
    if (!_useMockData && _remoteDataSource != null) {
      final local = await _dataSource.getChats();
      final special = local.where((t) => _isLocalSpecialThread(t.id)).toList();
      final direct = <ChatThread>[];
      var offset = 0;
      var hasMore = true;

      while (hasMore) {
        final res = await _remoteDataSource.getConnections(offset: offset);
        if (res.isLeft()) {
          if (offset == 0) {
            return res.map((_) => const <ChatThread>[]);
          }
          break;
        }
        final json = res.getOrElse(() => const {});
        final raw = json['connections'] ?? json['results'];
        final pageCount = raw is List ? raw.length : 0;
        if (raw is List) {
          for (var i = 0; i < raw.length; i++) {
            final item = raw[i];
            if (item is Map<String, dynamic>) {
              direct.add(_mapConnection(item, direct.length));
            }
          }
        }
        hasMore = json['hasMore'] == true && pageCount > 0;
        offset += pageCount;
      }

      return Right([...special, ...direct]);
    }
    final list = await _dataSource.getChats();
    return Right(list);
  }

  @override
  Future<Either<Failure, ChatThread>> getChatThread(String chatId) async {
    if (!_useMockData &&
        _remoteDataSource != null &&
        !_isLocalSpecialThread(chatId)) {
      final (myUid, myPublicId) = await _resolveMyIds();
      final res = await _remoteDataSource.getMessages(chatId);
      if (res.isRight()) {
        await _remoteDataSource.markRead(chatId);
      }
      return res.map((json) {
        final meta = _connectionMeta[chatId] ??
            ChatThread(
              id: chatId,
              title: 'Connection',
              subtitle: 'Connected',
              initials: 'CN',
            );
        return meta.copyWith(
          messages: _mapMessages(chatId, json, myUid, myPublicId, meta.title),
        );
      });
    }
    final thread = await _dataSource.getChatThread(chatId);
    return Right(thread);
  }

  @override
  Future<Either<Failure, ChatThread>> sendMessage({
    required String chatId,
    required String body,
  }) async {
    if (body.trim().isEmpty) {
      return const Left(ValidationFailure('Write a message before sending.'));
    }
    if (!_useMockData &&
        _remoteDataSource != null &&
        !_isLocalSpecialThread(chatId)) {
      final sendRes = await _remoteDataSource.sendMessage(
        connectionId: chatId,
        body: body.trim(),
      );
      return sendRes.fold(
        Left.new,
        (_) => getChatThread(chatId),
      );
    }
    final updated = await _dataSource.sendMessage(
      chatId: chatId,
      body: body,
    );
    return Right(updated);
  }
}
