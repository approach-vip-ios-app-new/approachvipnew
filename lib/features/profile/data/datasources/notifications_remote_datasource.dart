import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';

/// M8: Push device registry and notification preference toggles.
class NotificationsRemoteDataSource {
  const NotificationsRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<Either<Failure, Map<String, dynamic>>> registerDevice({
    required String token,
    required String platform,
  }) {
    return _apiClient.post(
      'me/devices/',
      data: {'token': token, 'platform': platform},
      requiresAuth: true,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> unregisterDevice(String token) {
    return _apiClient.delete(
      'me/devices/',
      data: {'token': token},
      requiresAuth: true,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> getNotificationSettings() {
    return _apiClient.get('me/notification-settings/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> updateNotificationSettings({
    required bool proximity,
    required bool connectionLive,
    required bool waveReceived,
    required bool waveAccepted,
    required bool newMessage,
    required bool newActivity,
  }) {
    return _apiClient.put(
      'me/notification-settings/',
      data: {
        'proximity': proximity,
        'connectionLive': connectionLive,
        'waveReceived': waveReceived,
        'waveAccepted': waveAccepted,
        'newMessage': newMessage,
        'newActivity': newActivity,
      },
      requiresAuth: true,
    );
  }
}
