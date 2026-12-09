import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/member_profile.dart';
import '../repositories/profile_repository.dart';

class GetProfileUseCase implements UseCase<MemberProfile, NoParams> {
  const GetProfileUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, MemberProfile>> call(NoParams params) {
    return _repository.getProfile();
  }
}
