import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/chat_thread.dart';
import '../repositories/chat_repository.dart';

class GetChatThreadUseCase implements UseCase<ChatThread, String> {
  const GetChatThreadUseCase(this._repository);

  final ChatRepository _repository;

  @override
  Future<Either<Failure, ChatThread>> call(String chatId) {
    return _repository.getChatThread(chatId);
  }
}
