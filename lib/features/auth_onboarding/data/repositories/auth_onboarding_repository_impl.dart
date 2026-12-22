import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/onboarding_user.dart';
import '../../domain/repositories/auth_onboarding_repository.dart';
import '../datasources/auth_onboarding_mock_datasource.dart';
import '../datasources/auth_onboarding_remote_datasource.dart';

class AuthOnboardingRepositoryImpl implements AuthOnboardingRepository {
  const AuthOnboardingRepositoryImpl(
    this._dataSource, {
    this._remoteDataSource,
    this._useMockData = true,
  });

  final AuthOnboardingMockDataSource _dataSource;
  final AuthOnboardingRemoteDataSource? _remoteDataSource;
  final bool _useMockData;

  bool get _shouldUseRemote => !_useMockData && _remoteDataSource != null;

  @override
  Future<Either<Failure, OnboardingUser>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (!email.contains('@') || password.isEmpty) {
      return const Left(ValidationFailure('Enter a valid email and password.'));
    }
    if (_shouldUseRemote) {
      return _remoteDataSource!.signInWithPassword(
        email: email,
        password: password,
      );
    }
    final user = await _dataSource.signInWithPassword(
      email: email,
      password: password,
    );
    return Right(user);
  }

  @override
  Future<Either<Failure, OnboardingUser>> signInWithGoogle({
    String? inviteCode,
  }) async {
    if (_shouldUseRemote) {
      return _remoteDataSource!.signInWithGoogle(inviteCode: inviteCode);
    }
    final user = await _dataSource.signInWithPassword(
      email: 'google@approachable.app',
      password: 'mock',
    );
    return Right(user);
  }

  @override
  Future<Either<Failure, int>> sendEmailCode({
    required String email,
    String? name,
    String? inviteCode,
  }) async {
    if (!email.contains('@')) {
      return const Left(ValidationFailure('Enter a valid email address.'));
    }
    if (_shouldUseRemote) {
      final result = await _remoteDataSource!.sendEmailCode(
        email: email,
        name: name,
        inviteCode: inviteCode,
      );
      return result.map((dto) => dto.cooldownSeconds);
    }
    await _dataSource.sendEmailCode(
      email: email,
      name: name,
      inviteCode: inviteCode,
    );
    return const Right(60);
  }

  @override
  Future<Either<Failure, OnboardingUser>> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    final trimmed = code.trim();
    if (!RegExp(r'^\d{8}$').hasMatch(trimmed)) {
      return const Left(
        ValidationFailure('Enter the 8-digit verification code sent to your email.'),
      );
    }
    if (_shouldUseRemote) {
      return _remoteDataSource!.verifyEmailCode(email: email, code: trimmed);
    }
    final user = await _dataSource.verifyEmailCode(email: email, code: trimmed);
    return Right(user);
  }

  @override
  Future<Either<Failure, OnboardingUser>> verifyEmailLink(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      return const Left(AuthFailure('Invalid or expired sign-in link.'));
    }
    if (_shouldUseRemote) {
      return _remoteDataSource!.verifyEmailLink(token: trimmed);
    }
    final user = await _dataSource.verifyEmailCode(
      email: '',
      code: '12345678',
    );
    return Right(user);
  }

  @override
  Future<Either<Failure, OnboardingUser?>> restoreSessionOnLaunch() async {
    if (_shouldUseRemote) {
      return _remoteDataSource!.restoreSessionOnLaunch();
    }
    return const Right(null);
  }

  @override
  Future<Either<Failure, OnboardingUser>> signUpWithPassword({
    required String name,
    required String email,
    required String password,
    String? inviteCode,
  }) async {
    if (!email.contains('@')) {
      return const Left(ValidationFailure('Enter a valid email address.'));
    }
    if (password.length < 8) {
      return const Left(ValidationFailure('Password must be at least 8 characters.'));
    }
    if (_shouldUseRemote) {
      return _remoteDataSource!.signUpWithPassword(
        name: name,
        email: email,
        password: password,
        inviteCode: inviteCode,
      );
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
    if (_shouldUseRemote) {
      final result = await _remoteDataSource!.redeemInviteCode(normalized);
      return result.map(
        (dto) => OnboardingUser(
          id: 'me',
          inviteCode: normalized,
          inviteCodes: dto.inviteCodes,
          referralCode: dto.referralCode,
          inviteRedeemed: dto.redeemed,
        ),
      );
    }
    final user = await _dataSource.redeemInviteCode(normalized);
    return Right(user);
  }

  @override
  Future<Either<Failure, String>> uploadProfilePhoto({
    required String filePath,
    String? fileName,
  }) async {
    if (filePath.trim().isEmpty) {
      return const Left(ValidationFailure('Select a profile photo.'));
    }
    if (_shouldUseRemote) {
      final result = await _remoteDataSource!.uploadProfilePhoto(
        filePath: filePath,
        fileName: fileName,
      );
      return result.map((dto) => dto.photoStatus);
    }
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return const Right('pending');
  }

  @override
  Future<Either<Failure, OnboardingUser>> saveProfileSetup({
    required String name,
    required int age,
    String? dateOfBirth,
    required List<String> vibes,
    required List<String> hereFor,
    required String bio,
    String? acceptedTermsAt,
  }) async {
    if (name.trim().isEmpty) {
      return const Left(ValidationFailure('Enter your first name.'));
    }
    if (age < 18) {
      return const Left(
        ValidationFailure('You must be 18 or older to join Approachable.'),
      );
    }
    if (_shouldUseRemote) {
      final now = DateTime.now().toUtc();
      final resolvedDob = dateOfBirth ??
          '${now.year - age}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      return _remoteDataSource!.completeProfileSetup(
        name: name,
        dateOfBirth: resolvedDob,
        age: age,
        vibes: vibes,
        hereFor: hereFor,
        bio: bio,
        acceptedTermsAt: acceptedTermsAt ?? now.toIso8601String(),
      );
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
  Future<Either<Failure, OnboardingUser>> requestLocationPermission({
    double? lat,
    double? lng,
  }) async {
    if (_shouldUseRemote && lat != null && lng != null) {
      final result =
          await _remoteDataSource!.updateLocation(lat: lat, lng: lng);
      return result.map(
        (_) => const OnboardingUser(
          id: 'me',
          inviteRedeemed: true,
          onboarded: true,
          locationGranted: true,
        ),
      );
    }
    final user = await _dataSource.requestLocationPermission();
    return Right(user);
  }
}
