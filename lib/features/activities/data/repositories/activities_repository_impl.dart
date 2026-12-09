import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/activity_item.dart';
import '../../domain/repositories/activities_repository.dart';
import '../datasources/activities_mock_datasource.dart';

class ActivitiesRepositoryImpl implements ActivitiesRepository {
  const ActivitiesRepositoryImpl(this._dataSource);

  final ActivitiesMockDataSource _dataSource;

  @override
  Future<Either<Failure, ActivitiesBundle>> getActivities() async {
    try {
      return Right(await _dataSource.getActivities());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> getActivityDetail(String id) async {
    try {
      return Right(await _dataSource.getActivityDetail(id));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> toggleRsvp({
    required String activityId,
    required bool cancel,
  }) async {
    try {
      return Right(
        await _dataSource.toggleRsvp(activityId: activityId, cancel: cancel),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> hostActivity({
    String? existingId,
    required String title,
    required String category,
    required String city,
    required String area,
    required DateTime startsAt,
    required String description,
    required int capacity,
    required bool requiresApproval,
    required String secretAddress,
    required String hostNotes,
  }) async {
    try {
      return Right(
        await _dataSource.hostActivity(
          existingId: existingId,
          title: title,
          category: category,
          city: city,
          area: area,
          startsAt: startsAt,
          description: description,
          capacity: capacity,
          requiresApproval: requiresApproval,
          secretAddress: secretAddress,
          hostNotes: hostNotes,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> cancelActivity(String activityId) async {
    try {
      return Right(await _dataSource.cancelActivity(activityId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityItem>> respondToGuest({
    required String activityId,
    required String guestId,
    required bool approve,
  }) async {
    try {
      return Right(
        await _dataSource.respondToGuest(
          activityId: activityId,
          guestId: guestId,
          approve: approve,
        ),
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
