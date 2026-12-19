import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';

/// M3 Edit Profile & M10 Safety (block, report, account deletion).
class ProfileRemoteDataSource {
  const ProfileRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<Either<Failure, Map<String, dynamic>>> editProfile({
    String? name,
    List<String>? vibes,
    List<String>? hereFor,
    String? bio,
  }) {
    final data = <String, dynamic>{
      'name': ?name,
      'vibes': ?vibes,
      'hereFor': ?hereFor,
      'bio': ?bio,
    };
    return _apiClient.patch('me/profile/', data: data, requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> deleteAccount() {
    return _apiClient.delete('me/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> getBlocks() {
    return _apiClient.get('blocks/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> blockMember(String memberId) {
    return _apiClient.post(
      'blocks/',
      data: {'memberId': memberId},
      requiresAuth: true,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> unblockMember(String memberId) {
    return _apiClient.delete('blocks/$memberId/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> submitReport({
    required String memberId,
    required String reason,
    String details = '',
  }) {
    return _apiClient.post(
      'reports/',
      data: {
        'memberId': memberId,
        'reason': reason,
        'details': details,
      },
      requiresAuth: true,
    );
  }
}
