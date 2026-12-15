import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';

/// M4 & M5: Live session lifecycle, location updates, nearby discovery, and mini profiles.
class LiveRemoteDataSource {
  const LiveRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<Either<Failure, Map<String, dynamic>>> getLiveStatus() {
    return _apiClient.get('live/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> goLive({
    required String reason,
    int? durationMinutes,
  }) {
    return _apiClient.post(
      'live/',
      data: {
        'reason': reason,
        'durationMinutes': ?durationMinutes,
      },
      requiresAuth: true,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> stopLive() {
    return _apiClient.delete('live/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> updateLocation({
    required double lat,
    required double lng,
    String? recordedAt,
  }) {
    return _apiClient.post(
      'me/location/',
      data: {
        'lat': lat,
        'lng': lng,
        'recordedAt': ?recordedAt,
      },
      requiresAuth: true,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> getNearby({
    double? radiusMiles,
    String? reason,
  }) {
    final query = <String>[
      if (radiusMiles != null) 'radiusMiles=$radiusMiles',
      if (reason != null && reason.isNotEmpty) 'reason=$reason',
    ];
    final path = query.isEmpty ? 'nearby/' : 'nearby/?${query.join('&')}';
    return _apiClient.get(path, requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> getMemberProfile(
    String publicId,
  ) {
    return _apiClient.get('members/$publicId/', requiresAuth: true);
  }
}
