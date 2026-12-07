import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/onboarding_user.dart';

/// Domain contract for authentication, invite redemption, and initial onboarding.
abstract interface class AuthOnboardingRepository {
  Future<Either<Failure, OnboardingUser>> signInWithPassword({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> sendEmailCode({
    required String email,
    String? name,
    String? inviteCode,
  });

  Future<Either<Failure, OnboardingUser>> verifyEmailCode({
    required String email,
    required String code,
  });

  Future<Either<Failure, OnboardingUser>> signUpWithPassword({
    required String name,
    required String email,
    required String password,
    String? inviteCode,
  });

  Future<Either<Failure, OnboardingUser>> redeemInviteCode(String code);

  Future<Either<Failure, OnboardingUser>> saveProfileSetup({
    required String name,
    required int age,
    required List<String> vibes,
    required List<String> hereFor,
    required String bio,
  });

  Future<Either<Failure, OnboardingUser>> requestLocationPermission();
}
