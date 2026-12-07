import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/onboarding_user.dart';
import '../repositories/auth_onboarding_repository.dart';

class SignUpUseCase implements UseCase<OnboardingUser, SignUpParams> {
  const SignUpUseCase(this._repository);

  final AuthOnboardingRepository _repository;

  @override
  Future<Either<Failure, OnboardingUser>> call(SignUpParams params) {
    return _repository.signUpWithPassword(
      name: params.name,
      email: params.email,
      password: params.password,
      inviteCode: params.inviteCode,
    );
  }
}

class SignUpParams extends Equatable {
  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
    this.inviteCode,
  });

  final String name;
  final String email;
  final String password;
  final String? inviteCode;

  @override
  List<Object?> get props => [name, email, password, inviteCode];
}
