import 'package:equatable/equatable.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

final class ProfileLoadedRequested extends ProfileEvent {
  const ProfileLoadedRequested();
}

final class OnlineAllDayToggled extends ProfileEvent {
  const OnlineAllDayToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class GhostModeToggled extends ProfileEvent {
  const GhostModeToggled(this.enabled);

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class ApproachFiltersUpdated extends ProfileEvent {
  const ApproachFiltersUpdated({
    this.minAge,
    this.maxAge,
    this.clearMaxAge = false,
    this.sharedVibesOnly,
  });

  final int? minAge;
  final int? maxAge;
  final bool clearMaxAge;
  final bool? sharedVibesOnly;

  @override
  List<Object?> get props => [minAge, maxAge, clearMaxAge, sharedVibesOnly];
}

final class MemberUnblocked extends ProfileEvent {
  const MemberUnblocked(this.userId);

  final String userId;

  @override
  List<Object?> get props => [userId];
}

final class SignOutRequested extends ProfileEvent {
  const SignOutRequested();
}

final class DeleteAccountConfirmed extends ProfileEvent {
  const DeleteAccountConfirmed(this.confirmation);

  final String confirmation;

  @override
  List<Object?> get props => [confirmation];
}
