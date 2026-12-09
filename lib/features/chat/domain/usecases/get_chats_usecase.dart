import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/chat_thread.dart';
import '../repositories/chat_repository.dart';

class GetChatsUseCase implements UseCase<List<ChatThread>, NoParams> {
  const GetChatsUseCase(this._repository);

  final ChatRepository _repository;

  @override
  Future<Either<Failure, List<ChatThread>>> call(NoParams params) {
    return _repository.getChats();
  }
}
