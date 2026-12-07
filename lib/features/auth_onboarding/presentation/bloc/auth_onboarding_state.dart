import 'package:equatable/equatable.dart';

import '../../domain/entities/onboarding_user.dart';

sealed class AuthOnboardingState extends Equatable {
  const AuthOnboardingState();

  @override
  List<Object?> get props => [];
}

final class AuthOnboardingInitial extends AuthOnboardingState {
  const AuthOnboardingInitial();
}

final class AuthOnboardingLoading extends AuthOnboardingState {
  const AuthOnboardingLoading();
}

final class EmailCodeSentState extends AuthOnboardingState {
  const EmailCodeSentState({required this.email});

  final String email;

  @override
  List<Object?> get props => [email];
}

final class InviteRedeemedState extends AuthOnboardingState {
  const InviteRedeemedState(this.user);

  final OnboardingUser user;

  @override
  List<Object?> get props => [user];
}

final class AuthAuthenticatedState extends AuthOnboardingState {
  const AuthAuthenticatedState(this.user);

  final OnboardingUser user;

  @override
  List<Object?> get props => [user];
}

final class ProfileSetupCompletedState extends AuthOnboardingState {
  const ProfileSetupCompletedState(this.user);

  final OnboardingUser user;

  @override
  List<Object?> get props => [user];
}

final class LocationPermissionGrantedState extends AuthOnboardingState {
  const LocationPermissionGrantedState(this.user);

  final OnboardingUser user;

  @override
  List<Object?> get props => [user];
}

final class AuthOnboardingError extends AuthOnboardingState {
  const AuthOnboardingError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
