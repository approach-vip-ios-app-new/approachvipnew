import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/repositories/auth_onboarding_repository.dart';
import '../../domain/usecases/redeem_invite_usecase.dart';
import '../../domain/usecases/request_location_usecase.dart';
import '../../domain/usecases/restore_session_usecase.dart';
import '../../domain/usecases/save_profile_setup_usecase.dart';
import '../../domain/usecases/send_email_code_usecase.dart';
import '../../domain/usecases/sign_in_usecase.dart';
import '../../domain/usecases/sign_up_usecase.dart';
import '../../domain/usecases/upload_profile_photo_usecase.dart';
import '../../domain/usecases/verify_email_code_usecase.dart';
import '../../domain/usecases/verify_email_link_usecase.dart';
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
    this._verifyEmailLinkUseCase,
    this._restoreSessionUseCase,
    this._uploadProfilePhotoUseCase,
    this._repository,
  }) : super(const AuthOnboardingInitial()) {
    on<SignInSubmitted>(_onSignInSubmitted);
    on<AuthOnboardingErrorCleared>((_, emit) => emit(const AuthOnboardingInitial()));
    on<GoogleSignInSubmitted>(_onGoogleSignInSubmitted);
    on<EmailCodeRequested>(_onEmailCodeRequested);
    on<EmailCodeVerified>(_onEmailCodeVerified);
    on<EmailLinkVerified>(_onEmailLinkVerified);
    on<SessionRestoreRequested>(_onSessionRestoreRequested);
    on<SignUpSubmitted>(_onSignUpSubmitted);
    on<InviteCodeRedeemed>(_onInviteCodeRedeemed);
    on<ProfilePhotoUploadRequested>(_onProfilePhotoUploadRequested);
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
  final VerifyEmailLinkUseCase? _verifyEmailLinkUseCase;
  final RestoreSessionUseCase? _restoreSessionUseCase;
  final UploadProfilePhotoUseCase? _uploadProfilePhotoUseCase;
  final AuthOnboardingRepository? _repository;

  void _emitFailure(Emitter<AuthOnboardingState> emit, Failure failure) {
    if (failure is AuthFailure && failure.isBlocked) {
      emit(AuthAccountBlockedState(failure.message));
      return;
    }
    final retryAfter =
        failure is ServerFailure ? failure.retryAfterSeconds : null;
    emit(AuthOnboardingError(failure.message, retryAfterSeconds: retryAfter));
  }

  Future<void> _onSignInSubmitted(
    SignInSubmitted event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    emit(const AuthOnboardingLoading());
    final result = await _signInUseCase(
      SignInParams(email: event.email, password: event.password),
    );
    result.fold(
      (failure) {
        if (failure.message == 'Google sign-in was cancelled.') {
          emit(const AuthOnboardingInitial());
          return;
        }
        _emitFailure(emit, failure);
      },
      (user) => emit(AuthAuthenticatedState(user)),
    );
  }

  Future<void> _onGoogleSignInSubmitted(
    GoogleSignInSubmitted event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    final repo = _repository;
    if (repo == null) return;
    emit(const AuthOnboardingLoading());
    final result = await repo.signInWithGoogle(inviteCode: event.inviteCode);
    result.fold(
      (failure) {
        if (failure.message == 'Google sign-in was cancelled.') {
          emit(const AuthOnboardingInitial());
          return;
        }
        _emitFailure(emit, failure);
      },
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
      (failure) => _emitFailure(emit, failure),
      (cooldownSeconds) => emit(
        EmailCodeSentState(
          email: event.email,
          cooldownSeconds: cooldownSeconds,
        ),
      ),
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
      (failure) {
        if (failure.message == 'Google sign-in was cancelled.') {
          emit(const AuthOnboardingInitial());
          return;
        }
        _emitFailure(emit, failure);
      },
      (user) => emit(AuthAuthenticatedState(user)),
    );
  }

  Future<void> _onEmailLinkVerified(
    EmailLinkVerified event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    final useCase = _verifyEmailLinkUseCase;
    if (useCase == null) return;
    emit(const AuthOnboardingLoading());
    final result = await useCase(event.token);
    result.fold(
      (failure) {
        if (failure.message == 'Google sign-in was cancelled.') {
          emit(const AuthOnboardingInitial());
          return;
        }
        _emitFailure(emit, failure);
      },
      (user) => emit(AuthAuthenticatedState(user)),
    );
  }

  Future<void> _onSessionRestoreRequested(
    SessionRestoreRequested event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    final useCase = _restoreSessionUseCase;
    if (useCase == null) return;
    emit(const AuthOnboardingLoading());
    final result = await useCase(const NoParams());
    result.fold(
      (failure) => _emitFailure(emit, failure),
      (user) {
        if (user != null) {
          emit(AuthAuthenticatedState(user));
        } else {
          emit(const AuthOnboardingInitial());
        }
      },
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
      (failure) {
        if (failure.message == 'Google sign-in was cancelled.') {
          emit(const AuthOnboardingInitial());
          return;
        }
        _emitFailure(emit, failure);
      },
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

  Future<void> _onProfilePhotoUploadRequested(
    ProfilePhotoUploadRequested event,
    Emitter<AuthOnboardingState> emit,
  ) async {
    final useCase = _uploadProfilePhotoUseCase;
    if (useCase == null) return;
    emit(const AuthOnboardingLoading());
    final result = await useCase(
      UploadProfilePhotoParams(
        filePath: event.filePath,
        fileName: event.fileName,
      ),
    );
    result.fold(
      (failure) => _emitFailure(emit, failure),
      (status) => emit(ProfilePhotoUploadedState(status)),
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
        dateOfBirth: event.dateOfBirth,
        vibes: event.vibes,
        hereFor: event.hereFor,
        bio: event.bio,
        acceptedTermsAt: event.acceptedTermsAt,
      ),
    );
    result.fold(
      (failure) => _emitFailure(emit, failure),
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
