import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/nearby_member.dart';
import '../repositories/nearby_repository.dart';

class GetNearbyMembersUseCase implements UseCase<List<NearbyMember>, NoParams> {
  const GetNearbyMembersUseCase(this._repository);

  final NearbyRepository _repository;

  @override
  Future<Either<Failure, List<NearbyMember>>> call(NoParams params) {
    return _repository.getNearbyMembers();
  }
}
