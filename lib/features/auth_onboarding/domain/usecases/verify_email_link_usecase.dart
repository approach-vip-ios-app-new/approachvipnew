import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/onboarding_user.dart';
import '../repositories/auth_onboarding_repository.dart';

class VerifyEmailLinkUseCase implements UseCase<OnboardingUser, String> {
  const VerifyEmailLinkUseCase(this._repository);

  final AuthOnboardingRepository _repository;

  @override
  Future<Either<Failure, OnboardingUser>> call(String token) {
    return _repository.verifyEmailLink(token);
  }
}
