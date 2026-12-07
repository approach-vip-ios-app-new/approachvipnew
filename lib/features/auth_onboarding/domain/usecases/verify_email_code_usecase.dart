import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/onboarding_user.dart';
import '../repositories/auth_onboarding_repository.dart';

class VerifyEmailCodeUseCase
    implements UseCase<OnboardingUser, VerifyEmailCodeParams> {
  const VerifyEmailCodeUseCase(this._repository);

  final AuthOnboardingRepository _repository;

  @override
  Future<Either<Failure, OnboardingUser>> call(VerifyEmailCodeParams params) {
    return _repository.verifyEmailCode(
      email: params.email,
      code: params.code,
    );
  }
}

class VerifyEmailCodeParams extends Equatable {
  const VerifyEmailCodeParams({required this.email, required this.code});

  final String email;
  final String code;

  @override
  List<Object?> get props => [email, code];
}
