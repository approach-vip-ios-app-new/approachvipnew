import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/member_profile.dart';
import '../repositories/profile_repository.dart';

class UnblockMemberUseCase implements UseCase<MemberProfile, String> {
  const UnblockMemberUseCase(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, MemberProfile>> call(String userId) {
    return _repository.unblockMember(userId);
  }
}
