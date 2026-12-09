import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/features/chat/data/datasources/chat_mock_datasource.dart';
import 'package:approachable/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:approachable/features/chat/domain/usecases/get_chat_thread_usecase.dart';
import 'package:approachable/features/chat/domain/usecases/get_chats_usecase.dart';
import 'package:approachable/features/chat/domain/usecases/send_chat_message_usecase.dart';
import 'package:approachable/features/chat/presentation/bloc/chat_bloc.dart';
import 'package:approachable/features/chat/presentation/bloc/chat_event.dart';
import 'package:approachable/features/chat/presentation/bloc/chat_state.dart';

void main() {
  late ChatBloc bloc;

  setUp(() {
    final dataSource = ChatMockDataSource();
    final repo = ChatRepositoryImpl(dataSource);
    bloc = ChatBloc(
      getChats: GetChatsUseCase(repo),
      getChatThread: GetChatThreadUseCase(repo),
      sendMessage: SendChatMessageUseCase(repo),
    );
  });

  tearDown(() async {
    await bloc.close();
  });

  test('loads chat threads and filters by search query', () async {
    bloc.add(const ChatsRequested());
    await expectLater(
      bloc.stream,
      emitsInOrder([
        isA<ChatLoading>(),
        isA<ChatsLoaded>()
            .having((s) => s.communityAndSupport.length, 'community/support', 2),
      ]),
    );

    bloc.add(const ChatSearchChanged('Community'));
    await expectLater(
      bloc.stream,
      emits(
        isA<ChatsLoaded>()
            .having((s) => s.query, 'query', 'Community')
            .having((s) => s.filteredThreads.length, 'filtered', 1),
      ),
    );
  });

  test('loads chat thread and appends sent message', () async {
    bloc.add(const ChatThreadRequested('community'));
    await bloc.stream.firstWhere((s) => s is ChatThreadLoaded);
    final initialCount =
        (bloc.state as ChatThreadLoaded).thread.messages.length;

    bloc.add(const ChatMessageSent(chatId: 'community', body: 'Hello all!'));
    await expectLater(
      bloc.stream,
      emits(
        isA<ChatThreadLoaded>().having(
          (s) => s.thread.messages.length,
          'messages length',
          initialCount + 1,
        ),
      ),
    );
  });
}
