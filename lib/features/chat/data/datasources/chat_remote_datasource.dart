import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';

/// M6 & M7: Connections, unmatch, chat messages, and read receipts.
class ChatRemoteDataSource {
  const ChatRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<Either<Failure, Map<String, dynamic>>> getConnections({int offset = 0}) {
    final path = offset > 0 ? 'connections/?offset=$offset' : 'connections/';
    return _apiClient.get(path, requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> unmatch(String connectionId) {
    return _apiClient.delete('connections/$connectionId/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> getMessages(
    String connectionId, {
    String? before,
  }) {
    final path = before != null && before.isNotEmpty
        ? 'connections/$connectionId/messages/?before=$before'
        : 'connections/$connectionId/messages/';
    return _apiClient.get(path, requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> sendMessage({
    required String connectionId,
    required String body,
  }) {
    return _apiClient.post(
      'connections/$connectionId/messages/',
      data: {'body': body},
      requiresAuth: true,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> markRead(String connectionId) {
    return _apiClient.post(
      'connections/$connectionId/read/',
      requiresAuth: true,
    );
  }
}
