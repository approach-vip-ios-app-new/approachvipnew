import 'package:equatable/equatable.dart';

import '../../domain/entities/member_profile.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.profile);

  final MemberProfile profile;

  @override
  List<Object?> get props => [profile];
}

final class ProfileSignedOut extends ProfileState {
  const ProfileSignedOut();
}

final class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
