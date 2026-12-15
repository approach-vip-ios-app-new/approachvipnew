import 'package:dartz/dartz.dart';

import '../error/failures.dart';
import '../network/api_client.dart';

/// M11: Fetches admin-configurable app settings (`GET config/`).
class AppConfigRemoteDataSource {
  const AppConfigRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<Either<Failure, Map<String, dynamic>>> fetchConfig() {
    return _apiClient.get('config/', requiresAuth: true);
  }
}
