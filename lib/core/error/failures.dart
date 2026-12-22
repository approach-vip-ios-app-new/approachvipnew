import 'package:equatable/equatable.dart';

/// Base failure type returned across domain/data boundaries.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'An unexpected server error occurred.',
    this.retryAfterSeconds,
  ]);

  final int? retryAfterSeconds;

  @override
  List<Object?> get props => [message, retryAfterSeconds];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Please check your internet connection and try again.',
  ]);
}

final class AuthFailure extends Failure {
  const AuthFailure([
    super.message = 'Authentication failed.',
    this.isBlocked = false,
    this.isAccountConflict = false,
  ]);

  final bool isBlocked;
  final bool isAccountConflict;

  @override
  List<Object?> get props => [message, isBlocked, isAccountConflict];
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.reason});

  final String? reason;

  @override
  List<Object?> get props => [message, reason];
}

final class PermissionFailure extends Failure {
  const PermissionFailure([
    super.message = 'Required permission was not granted.',
  ]);
}

final class InviteFailure extends Failure {
  const InviteFailure([
    super.message = 'Invalid or already redeemed invite code.',
  ]);
}
