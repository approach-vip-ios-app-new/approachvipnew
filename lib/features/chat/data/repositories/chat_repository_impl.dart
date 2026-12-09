import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/chat_thread.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_mock_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._dataSource);

  final ChatMockDataSource _dataSource;

  @override
  Future<Either<Failure, List<ChatThread>>> getChats() async {
    final list = await _dataSource.getChats();
    return Right(list);
  }

  @override
  Future<Either<Failure, ChatThread>> getChatThread(String chatId) async {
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
    final updated = await _dataSource.sendMessage(
      chatId: chatId,
      body: body,
    );
    return Right(updated);
  }
}
