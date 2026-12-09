import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/activities_repository.dart';

class GetActivitiesUseCase implements UseCase<ActivitiesBundle, NoParams> {
  const GetActivitiesUseCase(this._repository);

  final ActivitiesRepository _repository;

  @override
  Future<Either<Failure, ActivitiesBundle>> call(NoParams params) {
    return _repository.getActivities();
  }
}
