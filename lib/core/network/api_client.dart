import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../error/failures.dart';
import 'api_error_mapper.dart';
import 'token_provider.dart';

/// REST client for `https://<api-host>/api/v1/` with Firebase Auth & App Check headers
/// and automatic 401 token-refresh retry.
class ApiClient {
  ApiClient({
    required this._dio,
    required this._tokenProvider,
  });

  final Dio _dio;
  final TokenProvider _tokenProvider;

  Future<Either<Failure, Map<String, dynamic>>> get(
    String path, {
    bool requiresAuth = true,
    bool isInviteCall = false,
  }) {
    return _request(
      'GET',
      path,
      requiresAuth: requiresAuth,
      isInviteCall: isInviteCall,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> post(
    String path, {
    Map<String, dynamic>? data,
    bool requiresAuth = true,
    bool isInviteCall = false,
  }) {
    return _request(
      'POST',
      path,
      data: data,
      requiresAuth: requiresAuth,
      isInviteCall: isInviteCall,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> patch(
    String path, {
    Map<String, dynamic>? data,
    bool requiresAuth = true,
    bool isInviteCall = false,
  }) {
    return _request(
      'PATCH',
      path,
      data: data,
      requiresAuth: requiresAuth,
      isInviteCall: isInviteCall,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> put(
    String path, {
    Map<String, dynamic>? data,
    bool requiresAuth = true,
    bool isInviteCall = false,
  }) {
    return _request(
      'PUT',
      path,
      data: data,
      requiresAuth: requiresAuth,
      isInviteCall: isInviteCall,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> delete(
    String path, {
    Map<String, dynamic>? data,
    bool requiresAuth = true,
    bool isInviteCall = false,
  }) {
    return _request(
      'DELETE',
      path,
      data: data,
      requiresAuth: requiresAuth,
      isInviteCall: isInviteCall,
    );
  }

  Future<Either<Failure, Map<String, dynamic>>> postMultipart(
    String path, {
    required String fieldName,
    required String filePath,
    String? fileName,
    Map<String, dynamic>? fields,
    bool requiresAuth = true,
  }) async {
    Future<Response<dynamic>> send(bool forceRefresh) async {
      final formData = FormData.fromMap({
        ...?fields,
        fieldName: await MultipartFile.fromFile(filePath, filename: fileName),
      });
      final headers = <String, dynamic>{};
      final appCheckToken = await _tokenProvider.getAppCheckToken();
      if (appCheckToken != null && appCheckToken.isNotEmpty) {
        headers['X-Firebase-AppCheck'] = appCheckToken;
      }
      if (requiresAuth) {
        final idToken =
            await _tokenProvider.getIdToken(forceRefresh: forceRefresh);
        if (idToken != null && idToken.isNotEmpty) {
          headers['Authorization'] = 'Bearer $idToken';
        }
      }
      return _dio.post<dynamic>(
        path,
        data: formData,
        options: Options(headers: headers),
      );
    }

    try {
      final response = await send(false);
      return Right(_normalizeBody(response.data));
    } on DioException catch (e) {
      if (requiresAuth && e.response?.statusCode == 401) {
        try {
          final retryResponse = await send(true);
          return Right(_normalizeBody(retryResponse.data));
        } on DioException catch (retryError) {
          if (retryError.response?.statusCode == 401) {
            await _tokenProvider.signOut();
          }
          return Left(ApiErrorMapper.fromDioException(retryError));
        }
      }
      return Left(ApiErrorMapper.fromDioException(e));
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> _request(
    String method,
    String path, {
    Map<String, dynamic>? data,
    required bool requiresAuth,
    required bool isInviteCall,
  }) async {
    try {
      final response = await _execute(
        method,
        path,
        data: data,
        requiresAuth: requiresAuth,
        forceRefreshToken: false,
      );
      return Right(_normalizeBody(response.data));
    } on DioException catch (e) {
      if (requiresAuth && e.response?.statusCode == 401) {
        try {
          final retryResponse = await _execute(
            method,
            path,
            data: data,
            requiresAuth: requiresAuth,
            forceRefreshToken: true,
          );
          return Right(_normalizeBody(retryResponse.data));
        } on DioException catch (retryError) {
          if (retryError.response?.statusCode == 401) {
            await _tokenProvider.signOut();
          }
          return Left(
            ApiErrorMapper.fromDioException(
              retryError,
              isInviteCall: isInviteCall,
            ),
          );
        }
      }
      return Left(
        ApiErrorMapper.fromDioException(e, isInviteCall: isInviteCall),
      );
    }
  }

  Future<Response<dynamic>> _execute(
    String method,
    String path, {
    Map<String, dynamic>? data,
    required bool requiresAuth,
    required bool forceRefreshToken,
  }) async {
    final headers = <String, dynamic>{
      'Content-Type': 'application/json',
    };

    final appCheckToken = await _tokenProvider.getAppCheckToken();
    if (appCheckToken != null && appCheckToken.isNotEmpty) {
      headers['X-Firebase-AppCheck'] = appCheckToken;
    }

    if (requiresAuth) {
      final idToken =
          await _tokenProvider.getIdToken(forceRefresh: forceRefreshToken);
      if (idToken != null && idToken.isNotEmpty) {
        headers['Authorization'] = 'Bearer $idToken';
      }
    }

    return _dio.request<dynamic>(
      path,
      data: data,
      options: Options(method: method, headers: headers),
    );
  }

  Map<String, dynamic> _normalizeBody(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is List) return {'results': data};
    return const {};
  }
}
