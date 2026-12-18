import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:approachable/core/usecases/usecase.dart';
import 'package:approachable/features/chat/domain/entities/chat_thread.dart';
import 'package:approachable/features/chat/domain/usecases/get_chat_thread_usecase.dart';
import 'package:approachable/features/chat/domain/usecases/get_chats_usecase.dart';
import 'package:approachable/features/chat/domain/usecases/send_chat_message_usecase.dart';
import 'package:approachable/features/chat/presentation/bloc/chat_event.dart';
import 'package:approachable/features/chat/presentation/bloc/chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc({
    required this._getChats,
    required this._getChatThread,
    required this._sendMessage,
  }) : super(const ChatInitial()) {
    on<ChatsRequested>(_onChatsRequested);
    on<ChatSearchChanged>(_onChatSearchChanged);
    on<ChatThreadRequested>(_onChatThreadRequested);
    on<ChatMessageSent>(_onChatMessageSent);
    on<ChatIncomingMessageReceived>(_onIncomingMessageReceived);
  }

  final GetChatsUseCase _getChats;
  final GetChatThreadUseCase _getChatThread;
  final SendChatMessageUseCase _sendMessage;

  Future<void> _onChatsRequested(
    ChatsRequested event,
    Emitter<ChatState> emit,
  ) async {
    if (state is! ChatsLoaded) {
      emit(const ChatLoading());
    }
    final result = await _getChats(NoParams());
    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (threads) => emit(ChatsLoaded(threads: threads)),
    );
  }

  void _onChatSearchChanged(
    ChatSearchChanged event,
    Emitter<ChatState> emit,
  ) {
    final current = state;
    if (current is ChatsLoaded) {
      emit(ChatsLoaded(threads: current.threads, query: event.query));
    }
  }

  Future<void> _onChatThreadRequested(
    ChatThreadRequested event,
    Emitter<ChatState> emit,
  ) async {
    final current = state;
    final alreadyShowingThread =
        current is ChatThreadLoaded && current.thread.id == event.chatId;
    if (!alreadyShowingThread) {
      emit(const ChatLoading());
    }
    final result = await _getChatThread(event.chatId);
    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (thread) => emit(ChatThreadLoaded(thread)),
    );
  }

  Future<void> _onChatMessageSent(
    ChatMessageSent event,
    Emitter<ChatState> emit,
  ) async {
    final trimmed = event.body.trim();
    if (trimmed.isEmpty) return;

    final result = await _sendMessage(
      SendMessageParams(chatId: event.chatId, body: trimmed),
    );
    result.fold(
      (failure) => emit(ChatError(failure.message)),
      (updatedThread) => emit(ChatThreadLoaded(updatedThread)),
    );
  }

  void _onIncomingMessageReceived(
    ChatIncomingMessageReceived event,
    Emitter<ChatState> emit,
  ) {
    final current = state;
    if (current is! ChatThreadLoaded) return;
    if (current.thread.id != event.connectionId) return;
    if (event.id.isNotEmpty &&
        current.thread.messages.any((m) => m.id == event.id)) {
      return;
    }

    final incoming = ChatMessage(
      id: event.id,
      senderName: event.fromMe ? 'You' : current.thread.title,
      body: event.body,
      isMine: event.fromMe,
      timestampLabel: event.createdAt,
    );
    emit(
      ChatThreadLoaded(
        current.thread.copyWith(
          messages: [...current.thread.messages, incoming],
        ),
      ),
    );
  }
}
