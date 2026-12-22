import 'package:dio/dio.dart';

import '../error/failures.dart';

/// Maps backend `{ "error": { "code", "message", "details" } }` responses to [Failure].
abstract final class ApiErrorMapper {
  static Failure fromDioException(
    DioException error, {
    bool isInviteCall = false,
  }) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const NetworkFailure();
    }

    final response = error.response;
    if (response == null) {
      return const ServerFailure();
    }

    final status = response.statusCode ?? 500;
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final errObj = data['error'];
      if (errObj is Map<String, dynamic>) {
        final code = errObj['code'] as String? ?? '';
        final message =
            errObj['message'] as String? ?? 'An unexpected error occurred.';
        final details = errObj['details'] as Map<String, dynamic>?;
        return fromCode(
          code: code,
          statusCode: status,
          message: message,
          details: details,
          isInviteCall: isInviteCall,
        );
      }
    }

    if (status == 401) return const AuthFailure();
    if (status == 403) return const AuthFailure('Access denied.', true);
    if (status == 404 && isInviteCall) return const InviteFailure();
    return const ServerFailure();
  }

  static Failure fromCode({
    required String code,
    required int statusCode,
    required String message,
    Map<String, dynamic>? details,
    bool isInviteCall = false,
  }) {
    switch (code) {
      case 'invalid-argument':
        return ValidationFailure(message);
      case 'failed-precondition':
        return isInviteCall
            ? InviteFailure(message)
            : ValidationFailure(
                message,
                reason: details?['reason']?.toString(),
              );
      case 'not-found':
        return InviteFailure(message);
      case 'unauthenticated':
        return AuthFailure(message);
      case 'permission-denied':
        return AuthFailure(message, true);
      case 'already-exists':
        return AuthFailure(message, false, true);
      case 'resource-exhausted':
        final retry = (details?['retryAfterSeconds'] as num?)?.toInt();
        return ServerFailure(message, retry);
      case 'internal':
      default:
        if (statusCode == 401) return AuthFailure(message);
        if (statusCode == 403) return AuthFailure(message, true);
        return ServerFailure(message);
    }
  }
}
