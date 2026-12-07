import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/onboarding_user.dart';
import '../../domain/repositories/auth_onboarding_repository.dart';
import '../datasources/auth_onboarding_mock_datasource.dart';

class AuthOnboardingRepositoryImpl implements AuthOnboardingRepository {
  const AuthOnboardingRepositoryImpl(this._dataSource);

  final AuthOnboardingMockDataSource _dataSource;

  @override
  Future<Either<Failure, OnboardingUser>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (!email.contains('@') || password.isEmpty) {
      return const Left(ValidationFailure('Enter a valid email and password.'));
    }
    final user = await _dataSource.signInWithPassword(
      email: email,
      password: password,
    );
    return Right(user);
  }

  @override
  Future<Either<Failure, void>> sendEmailCode({
    required String email,
    String? name,
    String? inviteCode,
  }) async {
    if (!email.contains('@')) {
      return const Left(ValidationFailure('Enter a valid email address.'));
    }
    await _dataSource.sendEmailCode(
      email: email,
      name: name,
      inviteCode: inviteCode,
    );
    return const Right(null);
  }

  @override
  Future<Either<Failure, OnboardingUser>> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    if (code.trim().length < 6) {
      return const Left(ValidationFailure('Enter the verification code sent to your email.'));
    }
    final user = await _dataSource.verifyEmailCode(email: email, code: code);
    return Right(user);
  }

  @override
  Future<Either<Failure, OnboardingUser>> signUpWithPassword({
    required String name,
    required String email,
    required String password,
    String? inviteCode,
  }) async {
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Enter your name.'));
    }
    if (!email.contains('@')) {
      return const Left(ValidationFailure('Enter a valid email address.'));
    }
    if (password.length < 8) {
      return const Left(ValidationFailure('Password must be at least 8 characters.'));
    }
    final user = await _dataSource.signUpWithPassword(
      name: name,
      email: email,
      password: password,
      inviteCode: inviteCode,
    );
    return Right(user);
  }

  @override
  Future<Either<Failure, OnboardingUser>> redeemInviteCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.length < 4) {
      return const Left(InviteFailure('Enter a valid invite code.'));
    }
    final user = await _dataSource.redeemInviteCode(normalized);
    return Right(user);
  }

  @override
  Future<Either<Failure, OnboardingUser>> saveProfileSetup({
    required String name,
    required int age,
    required List<String> vibes,
    required List<String> hereFor,
    required String bio,
  }) async {
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Enter your first name.'));
    }
    if (age < 18) {
      return const Left(ValidationFailure('You must be 18 or older to join Approachable.'));
    }
    final user = await _dataSource.saveProfileSetup(
      name: name,
      age: age,
      vibes: vibes,
      hereFor: hereFor,
      bio: bio,
    );
    return Right(user);
  }

  @override
  Future<Either<Failure, OnboardingUser>> requestLocationPermission() async {
    final user = await _dataSource.requestLocationPermission();
    return Right(user);
  }
}
