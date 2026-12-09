import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/activity_item.dart';
import '../repositories/activities_repository.dart';

class GetActivityDetailUseCase implements UseCase<ActivityItem, String> {
  const GetActivityDetailUseCase(this._repository);

  final ActivitiesRepository _repository;

  @override
  Future<Either<Failure, ActivityItem>> call(String id) {
    return _repository.getActivityDetail(id);
  }
}
