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
    String? when,
    double? lat,
    double? lng,
    double? radiusMiles,
    int? limit,
    int? offset,
  }) {
    final query = <String>[
      if (category != null && category.isNotEmpty) 'category=$category',
      if (when != null && when.isNotEmpty) 'when=$when',
      if (lat != null) 'lat=$lat',
      if (lng != null) 'lng=$lng',
      if (radiusMiles != null) 'radiusMiles=$radiusMiles',
      if (limit != null) 'limit=$limit',
      if (offset != null && offset > 0) 'offset=$offset',
    ];
    final path =
        query.isEmpty ? 'activities/' : 'activities/?${query.join('&')}';
    return _apiClient.get(path, requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> reportActivity({
    required String activityId,
    required String reason,
    String details = '',
  }) {
    return _apiClient.post(
      'activities/$activityId/report/',
      data: {'reason': reason, 'details': details},
      requiresAuth: true,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> getActivityDetail(String id) {
    return _apiClient.get('activities/$id/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> createActivity(
    Map<String, dynamic> data, {
    String? imagePath,
  }) {
    if (imagePath != null && imagePath.isNotEmpty) {
      return _apiClient.postMultipart(
        'activities/',
        fieldName: 'image',
        filePath: imagePath,
        fields: data,
        requiresAuth: true,
      );
    }
    return _apiClient.post('activities/', data: data, requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> updateActivity(
    String id,
    Map<String, dynamic> data,
  ) {
    return _apiClient.patch('activities/$id/', data: data, requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> cancelActivity(String id) {
    return _apiClient.delete('activities/$id/', requiresAuth: true);
  }

  Future<Either<Failure, Map<String, dynamic>>> getMyActivities({
    int limit = 50,
    int offset = 0,
  }) {
    return _apiClient.get(
      'me/activities/?limit=$limit&offset=$offset',
      requiresAuth: true,
    );
  }
}
