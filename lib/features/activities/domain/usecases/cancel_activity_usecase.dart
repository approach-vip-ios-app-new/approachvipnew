import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/activity_item.dart';
import '../repositories/activities_repository.dart';

class CancelActivityUseCase implements UseCase<ActivityItem, String> {
  const CancelActivityUseCase(this._repository);

  final ActivitiesRepository _repository;

  @override
  Future<Either<Failure, ActivityItem>> call(String activityId) {
    return _repository.cancelActivity(activityId);
  }
}
