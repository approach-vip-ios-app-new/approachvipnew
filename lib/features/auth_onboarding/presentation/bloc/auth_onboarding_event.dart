import 'package:equatable/equatable.dart';

sealed class AuthOnboardingEvent extends Equatable {
  const AuthOnboardingEvent();

  @override
  List<Object?> get props => [];
}

final class AuthOnboardingErrorCleared extends AuthOnboardingEvent {
  const AuthOnboardingErrorCleared();
}

final class SignInSubmitted extends AuthOnboardingEvent {
  const SignInSubmitted({required this.email, required this.password});

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

final class GoogleSignInSubmitted extends AuthOnboardingEvent {
  const GoogleSignInSubmitted({this.inviteCode});

  final String? inviteCode;

  @override
  List<Object?> get props => [inviteCode];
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

final class EmailLinkVerified extends AuthOnboardingEvent {
  const EmailLinkVerified(this.token);

  final String token;

  @override
  List<Object?> get props => [token];
}

final class SessionRestoreRequested extends AuthOnboardingEvent {
  const SessionRestoreRequested();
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

final class ProfilePhotoUploadRequested extends AuthOnboardingEvent {
  const ProfilePhotoUploadRequested({
    required this.filePath,
    this.fileName,
  });

  final String filePath;
  final String? fileName;

  @override
  List<Object?> get props => [filePath, fileName];
}

final class ProfileSetupSaved extends AuthOnboardingEvent {
  const ProfileSetupSaved({
    required this.name,
    required this.age,
    this.dateOfBirth,
    required this.vibes,
    required this.hereFor,
    required this.bio,
    this.acceptedTermsAt,
  });

  final String name;
  final int age;
  final String? dateOfBirth;
  final List<String> vibes;
  final List<String> hereFor;
  final String bio;
  final String? acceptedTermsAt;

  @override
  List<Object?> get props => [
        name,
        age,
        dateOfBirth,
        vibes,
        hereFor,
        bio,
        acceptedTermsAt,
      ];
}

final class LocationPermissionRequested extends AuthOnboardingEvent {
  const LocationPermissionRequested();
}
