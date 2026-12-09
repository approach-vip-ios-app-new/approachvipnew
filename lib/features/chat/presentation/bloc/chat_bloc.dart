import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:approachable/core/usecases/usecase.dart';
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
  }

  final GetChatsUseCase _getChats;
  final GetChatThreadUseCase _getChatThread;
  final SendChatMessageUseCase _sendMessage;

  Future<void> _onChatsRequested(
    ChatsRequested event,
    Emitter<ChatState> emit,
  ) async {
    emit(const ChatLoading());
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
    emit(const ChatLoading());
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
}
