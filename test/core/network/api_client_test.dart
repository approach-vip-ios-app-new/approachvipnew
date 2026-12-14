import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:approachable/core/error/failures.dart';
import 'package:approachable/core/network/api_client.dart';
import 'package:approachable/core/network/token_provider.dart';

class _MockTokenProvider extends Mock implements TokenProvider {}

class _StubHttpAdapter implements HttpClientAdapter {
  _StubHttpAdapter(this.handler);

  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late _MockTokenProvider tokenProvider;
  late ApiClient client;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://dev-api.approachable.app/api/v1/'));
    tokenProvider = _MockTokenProvider();
    when(() => tokenProvider.getAppCheckToken())
        .thenAnswer((_) async => 'app-check-123');
    when(() => tokenProvider.getIdToken(forceRefresh: any(named: 'forceRefresh')))
        .thenAnswer((_) async => 'id-token-1');
    when(() => tokenProvider.signOut()).thenAnswer((_) async {});
    client = ApiClient(dio: dio, tokenProvider: tokenProvider);
  });

  test('attaches AppCheck only when requiresAuth is false', () async {
    RequestOptions? captured;
    dio.httpClientAdapter = _StubHttpAdapter((options) async {
      captured = options;
      return ResponseBody.fromString(
        '{"sent": true, "cooldownSeconds": 60}',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });

    final res = await client.post(
      'auth/email/send-code/',
      data: {'email': 'a@b.com'},
      requiresAuth: false,
    );

    expect(res.isRight(), isTrue);
    expect(captured?.headers['X-Firebase-AppCheck'], 'app-check-123');
    expect(captured?.headers.containsKey('Authorization'), isFalse);
  });

  test('refreshes Firebase ID token once on 401 and succeeds on retry', () async {
    var attempts = 0;
    when(() => tokenProvider.getIdToken(forceRefresh: true))
        .thenAnswer((_) async => 'id-token-refreshed');

    dio.httpClientAdapter = _StubHttpAdapter((options) async {
      attempts++;
      if (attempts == 1) {
        return ResponseBody.fromString(
          '{"error": {"code": "unauthenticated", "message": "Expired"}}',
          401,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        '{"uid": "u1", "status": "active", "onboarded": true, "inviteRedeemed": true, "isNewUser": false}',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });

    final res = await client.post('auth/session/');
    expect(attempts, 2);
    expect(res.isRight(), isTrue);
    verify(() => tokenProvider.getIdToken(forceRefresh: true)).called(1);
    verifyNever(() => tokenProvider.signOut());
  });

  test('signs out user when retry after 401 still returns 401', () async {
    dio.httpClientAdapter = _StubHttpAdapter((options) async {
      return ResponseBody.fromString(
        '{"error": {"code": "unauthenticated", "message": "Invalid token"}}',
        401,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });

    final res = await client.post('auth/session/');
    expect(res.isLeft(), isTrue);
    res.fold(
      (failure) => expect(failure, isA<AuthFailure>()),
      (_) => fail('Expected Left'),
    );
    verify(() => tokenProvider.signOut()).called(1);
  });

  test('maps 403 permission-denied and 429 resource-exhausted accurately', () async {
    dio.httpClientAdapter = _StubHttpAdapter((options) async {
      if (options.path == 'auth/session/') {
        return ResponseBody.fromString(
          '{"error": {"code": "permission-denied", "message": "Suspended"}}',
          403,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        '{"error": {"code": "resource-exhausted", "message": "Too many requests", "details": {"retryAfterSeconds": 45}}}',
        429,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });

    final blockedRes = await client.post('auth/session/');
    blockedRes.fold(
      (f) => expect((f as AuthFailure).isBlocked, isTrue),
      (_) => fail('Expected Left'),
    );

    final rateLimitRes = await client.post(
      'auth/email/send-code/',
      requiresAuth: false,
    );
    rateLimitRes.fold(
      (f) => expect((f as ServerFailure).retryAfterSeconds, 45),
      (_) => fail('Expected Left'),
    );
  });
}
