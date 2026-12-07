import 'package:equatable/equatable.dart';

sealed class AuthOnboardingEvent extends Equatable {
  const AuthOnboardingEvent();

  @override
  List<Object?> get props => [];
}

final class SignInSubmitted extends AuthOnboardingEvent {
  const SignInSubmitted({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

final class EmailCodeRequested extends AuthOnboardingEvent {
  const EmailCodeRequested({
    required this.email,
    this.name,
    this.inviteCode,
  });

  final String email;
  final String? name;
  final String? inviteCode;

  @override
  List<Object?> get props => [email, name, inviteCode];
}

final class EmailCodeVerified extends AuthOnboardingEvent {
  const EmailCodeVerified({required this.email, required this.code});

  final String email;
  final String code;

  @override
  List<Object?> get props => [email, code];
}

final class SignUpSubmitted extends AuthOnboardingEvent {
  const SignUpSubmitted({
    required this.name,
    required this.email,
    required this.password,
    this.inviteCode,
  });

  final String name;
  final String email;
  final String password;
  final String? inviteCode;

  @override
  List<Object?> get props => [name, email, password, inviteCode];
}

final class InviteCodeRedeemed extends AuthOnboardingEvent {
  const InviteCodeRedeemed(this.code);

  final String code;

  @override
  List<Object?> get props => [code];
}

final class ProfileSetupSaved extends AuthOnboardingEvent {
  const ProfileSetupSaved({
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

final class LocationPermissionRequested extends AuthOnboardingEvent {
  const LocationPermissionRequested();
}
