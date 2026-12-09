import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/activity_item.dart';
import '../repositories/activities_repository.dart';

class RespondToGuestUseCase
    implements UseCase<ActivityItem, RespondToGuestParams> {
  const RespondToGuestUseCase(this._repository);

  final ActivitiesRepository _repository;

  @override
  Future<Either<Failure, ActivityItem>> call(RespondToGuestParams params) {
    return _repository.respondToGuest(
      activityId: params.activityId,
      guestId: params.guestId,
      approve: params.approve,
    );
  }
}

class RespondToGuestParams extends Equatable {
  const RespondToGuestParams({
    required this.activityId,
    required this.guestId,
    required this.approve,
  });

  final String activityId;
  final String guestId;
  final bool approve;

  @override
  List<Object?> get props => [activityId, guestId, approve];
}
