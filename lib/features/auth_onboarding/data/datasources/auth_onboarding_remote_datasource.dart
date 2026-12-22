import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/onboarding_user.dart';
import '../models/auth_session_dto.dart';
import 'firebase_auth_gateway.dart';

/// Remote M1 authentication data source backed by Firebase Auth + REST API (`/api/v1/`).
class AuthOnboardingRemoteDataSource {
  AuthOnboardingRemoteDataSource({
    required this._apiClient,
    required this._authGateway,
    this._isLocalAuth = false,
    this._onLocalTokenReceived,
  });

  final ApiClient _apiClient;
  final FirebaseAuthGateway _authGateway;
  final bool _isLocalAuth;
  final void Function(String token)? _onLocalTokenReceived;

  Future<Either<Failure, OnboardingUser>> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _authGateway.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return await createSession(email: email.trim());
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthException(e));
    }
  }

  Future<Either<Failure, OnboardingUser>> signInWithGoogle({
    String? inviteCode,
  }) async {
    try {
      final user = await _authGateway.signInWithGoogle();
      return await createSession(
        email: user?.email ?? '',
        name: user?.displayName,
        inviteCode: inviteCode?.trim(),
      );
    } on FirebaseAuthException catch (e) {
      return Left(_mapFirebaseAuthException(e));
    }
  }

  Future<Either<Failure, OnboardingUser>> signUpWithPassword({
    required String name,
    required String email,
    required String password,
    String? inviteCode,
  }) async {
    try {
      await _authGateway.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await _authGateway.sendEmailVerification();
      return await createSession(
        email: email.trim(),
        name: name.trim().isNotEmpty ? name.trim() : null,
        inviteCode: inviteCode?.trim(),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        try {
          await _authGateway.signInWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );
          return await createSession(
            email: email.trim(),
            name: name.trim(),
            inviteCode: inviteCode?.trim(),
          );
        } on FirebaseAuthException catch (signInErr) {
          if (signInErr.code == 'wrong-password' ||
              signInErr.code == 'invalid-credential') {
            return Left(_mapFirebaseAuthException(e));
          }
          return Left(_mapFirebaseAuthException(signInErr));
        }
      }
      return Left(_mapFirebaseAuthException(e));
    }
  }

  Future<Either<Failure, SendCodeResponseDto>> sendEmailCode({
    required String email,
    String? name,
    String? inviteCode,
  }) async {
    final payload = <String, dynamic>{
      'email': email.trim(),
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
      if (inviteCode != null && inviteCode.trim().isNotEmpty)
        'referralCode': inviteCode.trim(),
    };
    final result = await _apiClient.post(
      'auth/email/send-code/',
      data: payload,
      requiresAuth: false,
    );
    return result.map(SendCodeResponseDto.fromJson);
  }

  Future<Either<Failure, OnboardingUser>> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    final result = await _apiClient.post(
      'auth/email/verify-code/',
      data: {
        'email': email.trim(),
        'code': code.trim(),
      },
      requiresAuth: false,
    );
    return _completeCustomTokenFlow(result, email: email.trim());
  }

  Future<Either<Failure, OnboardingUser>> verifyEmailLink({
    required String token,
  }) async {
    final result = await _apiClient.post(
      'auth/email/verify-link/',
      data: {'token': token.trim()},
      requiresAuth: false,
    );
    return _completeCustomTokenFlow(result);
  }

  Future<Either<Failure, OnboardingUser>> _completeCustomTokenFlow(
    Either<Failure, Map<String, dynamic>> verifyResult, {
    String email = '',
  }) async {
    return verifyResult.fold(
      Left.new,
      (json) async {
        final dto = VerifyEmailResponseDto.fromJson(json);
        if (dto.customToken.isEmpty) {
          return const Left(AuthFailure('Missing custom authentication token.'));
        }
        if (_isLocalAuth) {
          _onLocalTokenReceived?.call(dto.customToken);
        } else {
          try {
            await _authGateway.signInWithCustomToken(dto.customToken);
          } on FirebaseAuthException catch (e) {
            return Left(_mapFirebaseAuthException(e));
          }
        }
        return createSession(email: email);
      },
    );
  }

  /// Mandatory post-auth and cold-start handshake (`POST auth/session/`).
  Future<Either<Failure, OnboardingUser>> createSession({
    String email = '',
    String? name,
    String? inviteCode,
  }) async {
    final payload = <String, dynamic>{
      if (inviteCode != null && inviteCode.isNotEmpty) 'referralCode': inviteCode,
      if (name != null && name.isNotEmpty) 'name': name,
    };
    final result = await _apiClient.post(
      'auth/session/',
      data: payload.isEmpty ? null : payload,
      requiresAuth: true,
    );

    return result.fold(
      Left.new,
      (json) {
        final session = AuthSessionDto.fromJson(json);
        if (session.isSuspendedOrBanned) {
          return const Left(
            AuthFailure(
              'Your account has been suspended or banned.',
              true,
            ),
          );
        }
        return Right(
          session.toOnboardingUser(
            email: email.isNotEmpty
                ? email
                : (_authGateway.currentUserEmail ?? ''),
            name: name ?? '',
          ),
        );
      },
    );
  }

  Future<Either<Failure, OnboardingUser?>> restoreSessionOnLaunch() async {
    if (!_authGateway.hasSignedInUser) {
      return const Right(null);
    }
    final sessionResult = await createSession();
    return sessionResult.map((user) => user);
  }

  Future<Either<Failure, MeProfileDto>> getMe() async {
    final result = await _apiClient.get('me/', requiresAuth: true);
    return result.map(MeProfileDto.fromJson);
  }

  /// M2: Redeem an invite code (`POST invites/redeem/`).
  Future<Either<Failure, InviteRedeemResponseDto>> redeemInviteCode(
    String code,
  ) async {
    final result = await _apiClient.post(
      'referral/apply/',
      data: {'code': code.trim().toUpperCase()},
      requiresAuth: true,
      isInviteCall: true,
    );
    return result.map(InviteRedeemResponseDto.fromJson);
  }

  /// M2: Fetch user's generated invite codes and referral code (`GET invites/`).
  Future<Either<Failure, UserInvitesDto>> getInvites() async {
    final result = await _apiClient.get('invites/', requiresAuth: true);
    return result.map(UserInvitesDto.fromJson);
  }

  /// M4: Upload profile photo (`POST me/photo/` multipart field `photo`).
  Future<Either<Failure, PhotoUploadResponseDto>> uploadProfilePhoto({
    required String filePath,
    String? fileName,
  }) async {
    final result = await _apiClient.postMultipart(
      'me/photo/',
      fieldName: 'photo',
      filePath: filePath,
      fileName: fileName,
      requiresAuth: true,
    );
    return result.map(PhotoUploadResponseDto.fromJson);
  }

  /// M3: Complete profile setup (`POST profile/complete/`).
  Future<Either<Failure, OnboardingUser>> completeProfileSetup({
    required String name,
    required String dateOfBirth,
    int? age,
    required List<String> vibes,
    required List<String> hereFor,
    required String bio,
    required String acceptedTermsAt,
  }) async {
    final payload = <String, dynamic>{
      'name': name.trim(),
      'dateOfBirth': dateOfBirth,
      'age': ?age,
      'vibes': vibes,
      'hereFor': hereFor,
      'bio': bio.trim(),
      'acceptedTermsAt': acceptedTermsAt,
    };
    final result = await _apiClient.post(
      'profile/complete/',
      data: payload,
      requiresAuth: true,
    );
    return result.map((json) {
      final profileJson = json['profile'];
      if (profileJson is Map<String, dynamic>) {
        return MeProfileDto.fromJson(profileJson).toOnboardingUser();
      }
      return OnboardingUser(
        id: 'me',
        name: name.trim(),
        age: age,
        dateOfBirth: dateOfBirth,
        vibes: vibes,
        hereFor: hereFor,
        bio: bio.trim(),
        inviteRedeemed: true,
        onboarded: json['onboarded'] as bool? ?? true,
      );
    });
  }

  /// M4: Submit user coordinates (`POST me/location/`).
  Future<Either<Failure, LocationUpdateResponseDto>> updateLocation({
    required double lat,
    required double lng,
  }) async {
    if (lat.isNaN || lat.isInfinite || lat < -90 || lat > 90) {
      return const Left(ValidationFailure('Invalid latitude coordinate.'));
    }
    if (lng.isNaN || lng.isInfinite || lng < -180 || lng > 180) {
      return const Left(ValidationFailure('Invalid longitude coordinate.'));
    }
    final result = await _apiClient.post(
      'me/location/',
      data: {'lat': lat, 'lng': lng},
      requiresAuth: true,
    );
    return result.map(LocationUpdateResponseDto.fromJson);
  }

  Future<Either<Failure, Map<String, dynamic>>> updatePrivateSettings({
    List<String>? fcmTokens,
    Map<String, dynamic>? notificationSettings,
  }) async {
    final payload = <String, dynamic>{};

    if (fcmTokens != null) {
      final cleaned = <String>[];
      for (final token in fcmTokens) {
        final trimmed = token.trim();
        if (trimmed.isEmpty) {
          return const Left(
            ValidationFailure('Blank FCM tokens are not allowed.'),
          );
        }
        if (!cleaned.contains(trimmed)) {
          cleaned.add(trimmed);
        }
      }
      if (cleaned.length > 10) {
        return const Left(
          ValidationFailure('Maximum 10 FCM tokens are allowed.'),
        );
      }
      payload['fcmTokens'] = cleaned;
    }

    if (notificationSettings != null) {
      if (notificationSettings.length > 50) {
        return const Left(
          ValidationFailure('Maximum 50 notification settings keys allowed.'),
        );
      }
      for (final entry in notificationSettings.entries) {
        final v = entry.value;
        final isValidPrimitive = v is bool || v is num || v is String;
        if (!isValidPrimitive) {
          return const Left(
            ValidationFailure(
              'Notification settings must be booleans, numbers, or strings.',
            ),
          );
        }
        if (v is String && v.length > 100) {
          return const Left(
            ValidationFailure(
              'Notification setting strings cannot exceed 100 characters.',
            ),
          );
        }
      }
      payload['notificationSettings'] = notificationSettings;
    }

    return _apiClient.patch(
      'me/private/',
      data: payload,
      requiresAuth: true,
    );
  }

  Failure _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'account-exists-with-different-credential':
        return const AuthFailure(
          'This email belongs to another sign-in method. Sign in with that method first to link accounts.',
          false,
          true,
        );
      case 'weak-password':
        return const ValidationFailure(
          'Password must be at least 8 characters.',
        );
      case 'invalid-email':
        return const ValidationFailure('Enter a valid email address.');
      case 'user-disabled':
        return const AuthFailure(
          'Your account has been suspended or banned.',
          true,
        );
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthFailure('Invalid email or password.');
      case 'email-already-in-use':
        return const AuthFailure(
          'An account with this email already exists.',
          false,
          true,
        );
      default:
        return AuthFailure(e.message ?? 'Authentication failed.');
    }
  }
}
