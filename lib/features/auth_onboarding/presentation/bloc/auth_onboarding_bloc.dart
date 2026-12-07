import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/redeem_invite_usecase.dart';
import '../../domain/usecases/request_location_usecase.dart';
import '../../domain/usecases/save_profile_setup_usecase.dart';
import '../../domain/usecases/send_email_code_usecase.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/verify_email_code_usecase.dart';
import 'auth_onboarding_event.dart';
import 'auth_onboarding_state.dart';

class AuthOnboardingBloc
    extends Bloc<AuthOnboardingEvent, AuthOnboardingState> {
  AuthOnboardingBloc({
    required this._signInUseCase,
    required this._sendEmailCodeUseCase,
    required this._verifyEmailCodeUseCase,
    required this._signUpUseCase,
    required this._redeemInviteUseCase,
    required this._saveProfileSetupUseCase,
    required this._requestLocationUseCase,
  }) : super(const AuthOnboardingInitial()) {
    on<SignInSubmitted>(_onSignInSubmitted);
    on<EmailCodeRequested>(_onEmailCodeRequested);
    on<EmailCodeVerified>(_onEmailCodeVerified);
    on<SignUpSubmitted>(_onSignUpSubmitted);
    on<InviteCodeRedeemed>(_onInviteCodeRedeemed);
    on<ProfileSetupSaved>(_onProfileSetupSaved);
    on<LocationPermissionRequested>(_onLocationPermissionRequested);
  }

  final SignInUseCase _signInUseCase;
  final SendEmailCodeUseCase _sendEmailCodeUseCase;
  final VerifyEmailCodeUseCase _verifyEmailCodeUseCase;
  final SignUpUseCase _signUpUseCase;
  final RedeemInviteUseCase _redeemInviteUseCase;
  final SaveProfileSetupUseCase _saveProfileSetupUseCase;
  final RequestLocationUseCase _requestLocationUseCase;

  Future<void> _onSignInSubmitted(
    SignInSubmitted event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    emit(const AuthOnboardingLoading());
    final result = await _signInUseCase(
      SignInParams(email: event.email, password: event.password),
    );
    result.fold(
      (failure) => emit(AuthOnboardingError(failure.message)),
      (user) => emit(AuthAuthenticatedState(user)),
    );
  }

  Future<void> _onEmailCodeRequested(
    EmailCodeRequested event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    emit(const AuthOnboardingLoading());
    final result = await _sendEmailCodeUseCase(
      SendEmailCodeParams(
        email: event.email,
        name: event.name,
        inviteCode: event.inviteCode,
      ),
    );
    result.fold(
      (failure) => emit(AuthOnboardingError(failure.message)),
      (_) => emit(EmailCodeSentState(email: event.email)),
    );
  }

  Future<void> _onEmailCodeVerified(
    EmailCodeVerified event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    emit(const AuthOnboardingLoading());
    final result = await _verifyEmailCodeUseCase(
      VerifyEmailCodeParams(email: event.email, code: event.code),
    );
    result.fold(
      (failure) => emit(AuthOnboardingError(failure.message)),
      (user) => emit(AuthAuthenticatedState(user)),
    );
  }

  Future<void> _onSignUpSubmitted(
    SignUpSubmitted event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    emit(const AuthOnboardingLoading());
    final result = await _signUpUseCase(
      SignUpParams(
        name: event.name,
        email: event.email,
        password: event.password,
        inviteCode: event.inviteCode,
      ),
    );
    result.fold(
      (failure) => emit(AuthOnboardingError(failure.message)),
      (user) => emit(AuthAuthenticatedState(user)),
    );
  }

  Future<void> _onInviteCodeRedeemed(
    InviteCodeRedeemed event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    emit(const AuthOnboardingLoading());
    final result = await _redeemInviteUseCase(event.code);
    result.fold(
      (failure) => emit(AuthOnboardingError(failure.message)),
      (user) => emit(InviteRedeemedState(user)),
    );
  }

  Future<void> _onProfileSetupSaved(
    ProfileSetupSaved event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    emit(const AuthOnboardingLoading());
    final result = await _saveProfileSetupUseCase(
      SaveProfileSetupParams(
        name: event.name,
        age: event.age,
        vibes: event.vibes,
        hereFor: event.hereFor,
        bio: event.bio,
      ),
    );
    result.fold(
      (failure) => emit(AuthOnboardingError(failure.message)),
      (user) => emit(ProfileSetupCompletedState(user)),
    );
  }

  Future<void> _onLocationPermissionRequested(
    LocationPermissionRequested event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    emit(const AuthOnboardingLoading());
    final result = await _requestLocationUseCase(const NoParams());
    result.fold(
      (failure) => emit(AuthOnboardingError(failure.message)),
      (user) => emit(LocationPermissionGrantedState(user)),
    );
  }
}
