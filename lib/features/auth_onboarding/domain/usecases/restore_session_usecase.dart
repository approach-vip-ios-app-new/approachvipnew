import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/onboarding_user.dart';
import '../repositories/auth_onboarding_repository.dart';

class RestoreSessionUseCase implements UseCase<OnboardingUser?, NoParams> {
  const RestoreSessionUseCase(this._repository);

  final AuthOnboardingRepository _repository;

  @override
  Future<Either<Failure, OnboardingUser?>> call(NoParams params) {
    return _repository.restoreSessionOnLaunch();
  }
}
