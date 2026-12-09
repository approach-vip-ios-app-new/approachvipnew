import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/chat_thread.dart';

abstract interface class ChatRepository {
  Future<Either<Failure, List<ChatThread>>> getChats();
  Future<Either<Failure, ChatThread>> getChatThread(String chatId);
  Future<Either<Failure, ChatThread>> sendMessage({
    required String chatId,
    required String body,
  });
}
