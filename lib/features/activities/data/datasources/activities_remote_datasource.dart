import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';

/// M9: Browse-only activities marketplace and categories.
class ActivitiesRemoteDataSource {
  const ActivitiesRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<Either<Failure, Map<String, dynamic>>> getCategories() {
    return _apiClient.get('activity-categories/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> getActivities({
    String? category,
    double? lat,
    double? lng,
    double? radiusMiles,
  }) {
    final query = <String>[
      if (category != null && category.isNotEmpty) 'category=$category',
      if (lat != null) 'lat=$lat',
      if (lng != null) 'lng=$lng',
      if (radiusMiles != null) 'radiusMiles=$radiusMiles',
    ];
    final path =
        query.isEmpty ? 'activities/' : 'activities/?${query.join('&')}';
    return _apiClient.get(path, requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> getActivityDetail(String id) {
    return _apiClient.get('activities/$id/', requiresAuth: true);
  }
}
