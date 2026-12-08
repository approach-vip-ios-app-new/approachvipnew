import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/member_profile.dart';
import '../repositories/profile_repository.dart';

class UpdateApproachFiltersUseCase
    implements UseCase<MemberProfile, UpdateApproachFiltersParams> {
  const UpdateApproachFiltersUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, MemberProfile>> call(
    UpdateApproachFiltersParams params,
  ) {
    return _repository.updateApproachFilters(
      minAge: params.minAge,
      maxAge: params.maxAge,
      clearMaxAge: params.clearMaxAge,
      sharedVibesOnly: params.sharedVibesOnly,
    );
  }
}

class UpdateApproachFiltersParams extends Equatable {
  const UpdateApproachFiltersParams({
    this.minAge,
    this.maxAge,
    this.clearMaxAge = false,
    this.sharedVibesOnly,
  });

  final int? minAge;
  final int? maxAge;
  final bool clearMaxAge;
  final bool? sharedVibesOnly;

  @override
  List<Object?> get props => [minAge, maxAge, clearMaxAge, sharedVibesOnly];
}
