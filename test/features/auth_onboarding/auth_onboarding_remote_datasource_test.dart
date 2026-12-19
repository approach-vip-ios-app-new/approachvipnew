import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:approachable/core/error/failures.dart';
import 'package:approachable/core/network/api_client.dart';
import 'package:approachable/features/auth_onboarding/data/datasources/auth_onboarding_remote_datasource.dart';
import 'package:approachable/features/auth_onboarding/data/datasources/firebase_auth_gateway.dart';

class _MockApiClient extends Mock implements ApiClient {}

class _MockFirebaseAuthGateway extends Mock implements FirebaseAuthGateway {}

void main() {
  late _MockApiClient apiClient;
  late _MockFirebaseAuthGateway authGateway;
  late AuthOnboardingRemoteDataSource dataSource;

  setUp(() {
    apiClient = _MockApiClient();
    authGateway = _MockFirebaseAuthGateway();
    dataSource = AuthOnboardingRemoteDataSource(
      apiClient: apiClient,
      authGateway: authGateway,
    );
  });

  test('sendEmailCode returns cooldownSeconds without requiring auth header',
      () async {
    when(
      () => apiClient.post(
        'auth/email/send-code/',
        data: {'email': 'user@example.com'},
        requiresAuth: false,
      ),
    ).thenAnswer(
      (_) async => const Right({'sent': true, 'cooldownSeconds': 60}),
    );

    final result = await dataSource.sendEmailCode(email: ' user@example.com ');
    expect(result.isRight(), isTrue);
    result.fold(
      (_) => fail('Expected Right'),
      (dto) => expect(dto.cooldownSeconds, 60),
    );
  });

  test('verifyEmailCode signs in with customToken and completes auth/session/',
      () async {
    when(
      () => apiClient.post(
        'auth/email/verify-code/',
        data: {'email': 'user@example.com', 'code': '12345678'},
        requiresAuth: false,
      ),
    ).thenAnswer(
      (_) async => const Right({
        'customToken': 'ct-abc',
        'isNewUser': false,
        'onboarded': false,
        'inviteRedeemed': true,
      }),
    );
    when(() => authGateway.signInWithCustomToken('ct-abc'))
        .thenAnswer((_) async {});
    when(() => authGateway.currentUserEmail).thenReturn('user@example.com');
    when(
      () => apiClient.post(
        'auth/session/',
        data: null,
        requiresAuth: true,
      ),
    ).thenAnswer(
      (_) async => const Right({
        'uid': 'uid-1',
        'isNewUser': false,
        'onboarded': false,
        'status': 'active',
        'inviteRedeemed': true,
      }),
    );

    final result = await dataSource.verifyEmailCode(
      email: 'user@example.com',
      code: '12345678',
    );
    expect(result.isRight(), isTrue);
    result.fold(
      (_) => fail('Expected Right'),
      (user) {
        expect(user.id, 'uid-1');
        expect(user.inviteRedeemed, isTrue);
        expect(user.onboarded, isFalse);
      },
    );
    verify(() => authGateway.signInWithCustomToken('ct-abc')).called(1);
  });

  test('createSession returns blocked AuthFailure when status is suspended',
      () async {
    when(
      () => apiClient.post(
        'auth/session/',
        data: null,
        requiresAuth: true,
      ),
    ).thenAnswer(
      (_) async => const Right({
        'uid': 'uid-2',
        'isNewUser': false,
        'onboarded': true,
        'status': 'suspended',
        'inviteRedeemed': true,
      }),
    );

    final result = await dataSource.createSession();
    result.fold(
      (f) => expect((f as AuthFailure).isBlocked, isTrue),
      (_) => fail('Expected Left'),
    );
  });

  test('updatePrivateSettings validates FCM token limits and blank tokens',
      () async {
    final blankResult =
        await dataSource.updatePrivateSettings(fcmTokens: ['   ']);
    expect(blankResult.isLeft(), isTrue);

    final tooManyResult = await dataSource.updatePrivateSettings(
      fcmTokens: List.generate(11, (i) => 'token-$i'),
    );
    expect(tooManyResult.isLeft(), isTrue);
  });

  test('M2 redeemInviteCode returns 3 invite codes and referralCode', () async {
    when(
      () => apiClient.post(
        'invites/redeem/',
        data: {'code': 'APPR-7K2Q-M4XT'},
        requiresAuth: true,
        isInviteCall: true,
      ),
    ).thenAnswer(
      (_) async => const Right({
        'redeemed': true,
        'inviteCodes': [
          'APPR-1111-2222',
          'APPR-3333-4444',
          'APPR-5555-6666',
        ],
        'referralCode': 'REF-ABCDEFGH',
      }),
    );

    final result = await dataSource.redeemInviteCode(' appr-7k2q-m4xt ');
    result.fold(
      (_) => fail('Expected Right'),
      (dto) {
        expect(dto.redeemed, isTrue);
        expect(dto.inviteCodes.length, 3);
        expect(dto.referralCode, 'REF-ABCDEFGH');
      },
    );
  });

  test('M2 getInvites fetches user invites and referralCode', () async {
    when(() => apiClient.get('invites/', requiresAuth: true)).thenAnswer(
      (_) async => const Right({
        'invites': [
          {'code': 'APPR-1111-2222', 'redeemed': false, 'redeemedAt': null},
        ],
        'referralCode': 'REF-ABCDEFGH',
      }),
    );

    final result = await dataSource.getInvites();
    result.fold(
      (_) => fail('Expected Right'),
      (dto) {
        expect(dto.invites.length, 1);
        expect(dto.invites.first.redeemed, isFalse);
        expect(dto.referralCode, 'REF-ABCDEFGH');
      },
    );
  });

  test('M4 uploadProfilePhoto sends multipart photo field and returns pending',
      () async {
    when(
      () => apiClient.postMultipart(
        'me/photo/',
        fieldName: 'photo',
        filePath: '/tmp/avatar.jpg',
        fileName: 'avatar.jpg',
        requiresAuth: true,
      ),
    ).thenAnswer((_) async => const Right({'photoStatus': 'pending'}));

    final result = await dataSource.uploadProfilePhoto(
      filePath: '/tmp/avatar.jpg',
      fileName: 'avatar.jpg',
    );
    result.fold(
      (_) => fail('Expected Right'),
      (dto) => expect(dto.photoStatus, 'pending'),
    );
  });

  test('M3 completeProfileSetup posts profile and returns onboarded user',
      () async {
    when(
      () => apiClient.post(
        'profile/complete/',
        data: {
          'name': 'Alex',
          'dateOfBirth': '2000-05-14',
          'age': 26,
          'vibes': ['Founder'],
          'hereFor': ['Coffee'],
          'bio': 'Hello',
          'acceptedTermsAt': '2026-12-08T10:00:00Z',
        },
        requiresAuth: true,
      ),
    ).thenAnswer(
      (_) async => const Right({
        'onboarded': true,
        'profile': {
          'uid': 'u1',
          'name': 'Alex',
          'age': 26,
          'onboarded': true,
          'inviteRedeemed': true,
          'photoStatus': 'pending',
          'photoUrl': null,
          'photoId': null,
        },
      }),
    );

    final result = await dataSource.completeProfileSetup(
      name: 'Alex',
      dateOfBirth: '2000-05-14',
      age: 26,
      vibes: const ['Founder'],
      hereFor: const ['Coffee'],
      bio: 'Hello',
      acceptedTermsAt: '2026-12-08T10:00:00Z',
    );
    result.fold(
      (_) => fail('Expected Right'),
      (user) {
        expect(user.onboarded, isTrue);
        expect(user.photoStatus, 'pending');
      },
    );
  });

  test('M4 updateLocation validates coordinates and posts me/location/',
      () async {
    final invalidRes = await dataSource.updateLocation(lat: 95, lng: 0);
    expect(invalidRes.isLeft(), isTrue);

    when(
      () => apiClient.post(
        'me/location/',
        data: {'lat': 51.507351, 'lng': -0.127758},
        requiresAuth: true,
      ),
    ).thenAnswer(
      (_) async =>
          const Right({'updated': true, 'updatedAt': '2026-12-12T10:00:00Z'}),
    );

    final validRes = await dataSource.updateLocation(
      lat: 51.507351,
      lng: -0.127758,
    );
    validRes.fold(
      (_) => fail('Expected Right'),
      (dto) => expect(dto.updated, isTrue),
    );
  });
}
