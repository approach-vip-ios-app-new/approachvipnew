import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/chat_thread.dart';
import '../repositories/chat_repository.dart';

class SendChatMessageUseCase implements UseCase<ChatThread, SendMessageParams> {
  const SendChatMessageUseCase(this._repository);

  final ChatRepository _repository;

  @override
  Future<Either<Failure, ChatThread>> call(SendMessageParams params) {
    return _repository.sendMessage(
      chatId: params.chatId,
      body: params.body,
    );
  }
}

class SendMessageParams extends Equatable {
  const SendMessageParams({
    required this.chatId,
    required this.body,
  });

  final String chatId;
  final String body;

  @override
  List<Object?> get props => [chatId, body];
}
