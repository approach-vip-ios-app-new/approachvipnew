import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:approachable/features/auth_onboarding/data/datasources/auth_onboarding_mock_datasource.dart';
import 'package:approachable/features/auth_onboarding/data/repositories/auth_onboarding_repository_impl.dart';
import 'package:approachable/features/auth_onboarding/domain/usecases/redeem_invite_usecase.dart';
import 'package:approachable/features/auth_onboarding/domain/usecases/request_location_usecase.dart';
import 'package:approachable/features/auth_onboarding/domain/usecases/save_profile_setup_usecase.dart';
import 'package:approachable/features/auth_onboarding/domain/usecases/send_email_code_usecase.dart';
import 'package:approachable/features/auth_onboarding/domain/usecases/sign_in_usecase.dart';
import 'package:approachable/features/auth_onboarding/domain/usecases/sign_up_usecase.dart';
import 'package:approachable/features/auth_onboarding/domain/usecases/verify_email_code_usecase.dart';
import 'package:approachable/features/auth_onboarding/presentation/bloc/auth_onboarding_bloc.dart';
import 'package:approachable/features/auth_onboarding/presentation/bloc/auth_onboarding_event.dart';
import 'package:approachable/features/auth_onboarding/presentation/bloc/auth_onboarding_state.dart';

void main() {
  late AuthOnboardingBloc bloc;

  setUp(() {
    final repo = AuthOnboardingRepositoryImpl(AuthOnboardingMockDataSource());
    bloc = AuthOnboardingBloc(
      signInUseCase: SignInUseCase(repo),
      sendEmailCodeUseCase: SendEmailCodeUseCase(repo),
      verifyEmailCodeUseCase: VerifyEmailCodeUseCase(repo),
      signUpUseCase: SignUpUseCase(repo),
      redeemInviteUseCase: RedeemInviteUseCase(repo),
      saveProfileSetupUseCase: SaveProfileSetupUseCase(repo),
      requestLocationUseCase: RequestLocationUseCase(repo),
    );
  });

  tearDown(() => bloc.close());

  blocTest<AuthOnboardingBloc, AuthOnboardingState>(
    'emits [Loading, InviteRedeemedState] when valid invite code is redeemed',
    build: () => bloc,
    act: (b) => b.add(const InviteCodeRedeemed('APPR-7K2Q')),
    wait: const Duration(milliseconds: 450),
    expect: () => [
      const AuthOnboardingLoading(),
      isA<InviteRedeemedState>().having(
        (s) => s.user.inviteRedeemed,
        'inviteRedeemed',
        isTrue,
      ),
    ],
  );

  blocTest<AuthOnboardingBloc, AuthOnboardingState>(
    'emits [Loading, AuthOnboardingError] when age is under 18',
    build: () => bloc,
    act: (b) => b.add(
      const ProfileSetupSaved(
        name: 'Alex',
        age: 17,
        vibes: ['Founder'],
        hereFor: ['Coffee'],
        bio: 'Hello',
      ),
    ),
    expect: () => [
      const AuthOnboardingLoading(),
      const AuthOnboardingError('You must be 18 or older to join Approachable.'),
    ],
  );

  blocTest<AuthOnboardingBloc, AuthOnboardingState>(
    'emits [Loading, ProfileSetupCompletedState] when profile is valid',
    build: () => bloc,
    act: (b) => b.add(
      const ProfileSetupSaved(
        name: 'Alex',
        age: 26,
        vibes: ['Founder', 'Creative'],
        hereFor: ['Coffee'],
        bio: 'Building things',
      ),
    ),
    wait: const Duration(milliseconds: 450),
    expect: () => [
      const AuthOnboardingLoading(),
      isA<ProfileSetupCompletedState>().having(
        (s) => s.user.onboarded,
        'onboarded',
        isTrue,
      ),
    ],
  );
}
