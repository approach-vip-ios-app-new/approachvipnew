import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/nearby_member.dart';
import '../repositories/nearby_repository.dart';

class GetNearbyMembersParams {
  const GetNearbyMembersParams({this.radiusMiles, this.reason});

  final double? radiusMiles;
  final String? reason;
}

class GetNearbyMembersUseCase
    implements UseCase<List<NearbyMember>, GetNearbyMembersParams> {
  const GetNearbyMembersUseCase(this._repository);

  final NearbyRepository _repository;

  @override
  Future<Either<Failure, List<NearbyMember>>> call(
    GetNearbyMembersParams params,
  ) {
    return _repository.getNearbyMembers(
      radiusMiles: params.radiusMiles,
      reason: params.reason,
    );
  }
}
