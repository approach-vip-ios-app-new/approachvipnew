import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';

/// M6: Wave requests and responses.
class WavesRemoteDataSource {
  const WavesRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<Either<Failure, Map<String, dynamic>>> sendWave({
    required String memberId,
    String note = '',
  }) {
    return _apiClient.post(
      'waves/',
      data: {'memberId': memberId, 'note': note.trim()},
      requiresAuth: true,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> getReceivedWaves() {
    return _apiClient.get('waves/received/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> getSentWaves() {
    return _apiClient.get('waves/sent/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> acceptWave(String waveId) {
    return _apiClient.post('waves/$waveId/accept/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> declineWave(String waveId) {
    return _apiClient.post('waves/$waveId/decline/', requiresAuth: true);
  }
}
