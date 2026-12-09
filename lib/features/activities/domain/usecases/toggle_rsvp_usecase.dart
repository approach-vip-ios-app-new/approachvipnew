import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/activity_item.dart';
import '../repositories/activities_repository.dart';

class ToggleRsvpUseCase implements UseCase<ActivityItem, ToggleRsvpParams> {
  const ToggleRsvpUseCase(this._repository);

  final ActivitiesRepository _repository;

  @override
  Future<Either<Failure, ActivityItem>> call(ToggleRsvpParams params) {
    return _repository.toggleRsvp(
      activityId: params.activityId,
      cancel: params.cancel,
    );
  }
}

class ToggleRsvpParams extends Equatable {
  const ToggleRsvpParams({
    required this.activityId,
    required this.cancel,
  });

  final String activityId;
  final bool cancel;

  @override
  List<Object?> get props => [activityId, cancel];
}
