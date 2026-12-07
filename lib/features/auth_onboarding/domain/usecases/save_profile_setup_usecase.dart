import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/onboarding_user.dart';
import '../repositories/auth_onboarding_repository.dart';

class SaveProfileSetupUseCase
    implements UseCase<OnboardingUser, SaveProfileSetupParams> {
  const SaveProfileSetupUseCase(this._repository);

  final AuthOnboardingRepository _repository;

  @override
  Future<Either<Failure, OnboardingUser>> call(SaveProfileSetupParams params) {
    return _repository.saveProfileSetup(
      name: params.name,
      age: params.age,
      vibes: params.vibes,
      hereFor: params.hereFor,
      bio: params.bio,
    );
  }
}

class SaveProfileSetupParams extends Equatable {
  const SaveProfileSetupParams({
    required this.name,
    required this.age,
    required this.vibes,
    required this.hereFor,
    required this.bio,
  });

  final String name;
  final int age;
  final List<String> vibes;
  final List<String> hereFor;
  final String bio;

  @override
  List<Object?> get props => [name, age, vibes, hereFor, bio];
}
