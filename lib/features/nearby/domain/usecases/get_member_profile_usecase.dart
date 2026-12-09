import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/nearby_member.dart';
import '../repositories/nearby_repository.dart';

class GetMemberProfileUseCase implements UseCase<NearbyMember, String> {
  const GetMemberProfileUseCase(this._repository);

  final NearbyRepository _repository;

  @override
  Future<Either<Failure, NearbyMember>> call(String id) {
    return _repository.getMemberById(id);
  }
}
