import 'package:equatable/equatable.dart';

/// Base failure type returned across domain/data boundaries.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'An unexpected server error occurred.']);
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Please check your internet connection and try again.',
  ]);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication failed.']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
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
