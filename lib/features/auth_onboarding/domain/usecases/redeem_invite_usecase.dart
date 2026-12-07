import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/onboarding_user.dart';
import '../repositories/auth_onboarding_repository.dart';

class RedeemInviteUseCase implements UseCase<OnboardingUser, String> {
  const RedeemInviteUseCase(this._repository);

  final AuthOnboardingRepository _repository;

  @override
  Future<Either<Failure, OnboardingUser>> call(String code) {
    return _repository.redeemInviteCode(code);
  }
}
