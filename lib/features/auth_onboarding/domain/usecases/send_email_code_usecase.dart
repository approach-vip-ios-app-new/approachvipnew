import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_onboarding_repository.dart';

class SendEmailCodeUseCase implements UseCase<void, SendEmailCodeParams> {
  const SendEmailCodeUseCase(this._repository);

  final AuthOnboardingRepository _repository;

  @override
  Future<Either<Failure, void>> call(SendEmailCodeParams params) {
    return _repository.sendEmailCode(
      email: params.email,
      name: params.name,
      inviteCode: params.inviteCode,
    );
  }
}

class SendEmailCodeParams extends Equatable {
  const SendEmailCodeParams({
    required this.email,
    this.name,
    this.inviteCode,
  });

  final String email;
  final String? name;
  final String? inviteCode;

  @override
  List<Object?> get props => [email, name, inviteCode];
}
