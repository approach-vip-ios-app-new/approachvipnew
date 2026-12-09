import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/activity_item.dart';
import '../repositories/activities_repository.dart';

class HostActivityUseCase
    implements UseCase<ActivityItem, HostActivityParams> {
  const HostActivityUseCase(this._repository);

  final ActivitiesRepository _repository;

  @override
  Future<Either<Failure, ActivityItem>> call(HostActivityParams params) {
    return _repository.hostActivity(
      existingId: params.existingId,
      title: params.title,
      category: params.category,
      city: params.city,
      area: params.area,
      startsAt: params.startsAt,
      description: params.description,
      capacity: params.capacity,
      requiresApproval: params.requiresApproval,
      secretAddress: params.secretAddress,
      hostNotes: params.hostNotes,
    );
  }
}

class HostActivityParams extends Equatable {
  const HostActivityParams({
    this.existingId,
    required this.title,
    required this.category,
    required this.city,
    required this.area,
    required this.startsAt,
    required this.description,
    required this.capacity,
    required this.requiresApproval,
    required this.secretAddress,
    this.hostNotes = '',
  });

  final String? existingId;
  final String title;
  final String category;
  final String city;
  final String area;
  final DateTime startsAt;
  final String description;
  final int capacity;
  final bool requiresApproval;
  final String secretAddress;
  final String hostNotes;

  @override
  List<Object?> get props => [
        existingId,
        title,
        category,
        city,
        area,
        startsAt,
        description,
        capacity,
        requiresApproval,
        secretAddress,
        hostNotes,
      ];
}
