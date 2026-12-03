/// Low-level exceptions thrown by data sources before mapping to [Failure].
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class ServerException extends AppException {
  const ServerException([super.message = 'Server exception']);
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'Network exception']);
}

final class AuthException extends AppException {
  const AuthException([super.message = 'Auth exception']);
}

final class PermissionException extends AppException {
  const PermissionException([super.message = 'Permission exception']);
}
