import 'dart:async';

import 'package:df_oauth/df_oauth.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DfOAuthClient', () {
    late DfOAuthProviderConfig config;

    setUp(() {
      config = DfOAuthProviderConfig(
        authorizationEndpoint: 'https://auth.example.com/oauth/authorize',
        tokenEndpoint: 'https://auth.example.com/oauth/token',
        scopes: const ['openid', 'email'],
        clientId: 'test-client-id',
        redirectUri: 'http://127.0.0.1:8080/callback',
      );
    });

    test('refresh keeps old refresh token when omitted in response', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, equals(config.tokenEndpoint));
            final data = options.data as Map;
            expect(data['grant_type'], equals('refresh_token'));
            expect(data['refresh_token'], equals('original-refresh-token'));
            expect(data['client_id'], equals('test-client-id'));

            // Server responds with access token but NO new refresh_token
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'access_token': 'new-access-token-123',
                  'token_type': 'Bearer',
                  'expires_in': 3600,
                  'scope': 'openid email',
                },
              ),
            );
          },
        ),
      );

      final client = DfOAuthClient(dio: dio);
      final tokens = await client.refresh(
        config: config,
        refreshToken: 'original-refresh-token',
      );

      expect(tokens.accessToken, equals('new-access-token-123'));
      // Kept old refresh token:
      expect(tokens.refreshToken, equals('original-refresh-token'));
      expect(tokens.isExpired, isFalse);
    });

    test('refresh uses new refresh token when provided in response', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'access_token': 'fresh-access-token',
                  'refresh_token': 'brand-new-refresh-token',
                  'expires_in': 1800,
                },
              ),
            );
          },
        ),
      );

      final client = DfOAuthClient(dio: dio);
      final tokens = await client.refresh(
        config: config,
        refreshToken: 'old-refresh-token',
      );

      expect(tokens.accessToken, equals('fresh-access-token'));
      expect(tokens.refreshToken, equals('brand-new-refresh-token'));
    });

    test('throws DfOAuthInvalidGrantException on invalid_grant error', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            return handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: 400,
                  data: {
                    'error': 'invalid_grant',
                    'error_description': 'The provided refresh token is expired or revoked.',
                  },
                ),
                type: DioExceptionType.badResponse,
              ),
            );
          },
        ),
      );

      final client = DfOAuthClient(dio: dio);

      expect(
        () => client.refresh(
          config: config,
          refreshToken: 'revoked-token',
        ),
        throwsA(
          isA<DfOAuthInvalidGrantException>()
              .having((e) => e.error, 'error', equals('invalid_grant'))
              .having(
                (e) => e.errorDescription,
                'errorDescription',
                contains('expired or revoked'),
              )
              .having((e) => e.statusCode, 'statusCode', equals(400)),
        ),
      );
    });

    test('single-flight per key deduplicates concurrent refresh calls', () async {
      var requestCount = 0;
      final completer = Completer<Response>();

      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            requestCount++;
            final resp = await completer.future;
            return handler.resolve(resp);
          },
        ),
      );

      final client = DfOAuthClient(dio: dio);

      // Launch two concurrent refresh calls for the same token
      final future1 = client.refresh(
        config: config,
        refreshToken: 'shared-refresh-token',
      );
      final future2 = client.refresh(
        config: config,
        refreshToken: 'shared-refresh-token',
      );

      // Complete the single pending network request
      completer.complete(
        Response(
          requestOptions: RequestOptions(path: config.tokenEndpoint),
          statusCode: 200,
          data: {
            'access_token': 'shared-access-token',
            'expires_in': 3600,
          },
        ),
      );

      final results = await Future.wait([future1, future2]);

      expect(requestCount, equals(1));
      expect(results[0].accessToken, equals('shared-access-token'));
      expect(results[1].accessToken, equals('shared-access-token'));
    });

    test('exchangeCode sends code_verifier and parses tokens correctly', () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final data = options.data as Map;
            expect(data['grant_type'], equals('authorization_code'));
            expect(data['code'], equals('auth-code-xyz'));
            expect(data['code_verifier'], equals('verifier-abc'));
            expect(data['redirect_uri'], equals(config.redirectUri));

            return handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'access_token': 'exchange-access-token',
                  'refresh_token': 'exchange-refresh-token',
                  'expires_in': 3600,
                  'id_token': 'mock.id.token',
                  'token_type': 'Bearer',
                },
              ),
            );
          },
        ),
      );

      final client = DfOAuthClient(dio: dio);
      final tokens = await client.exchangeCode(
        config: config,
        code: 'auth-code-xyz',
        codeVerifier: 'verifier-abc',
      );

      expect(tokens.accessToken, equals('exchange-access-token'));
      expect(tokens.refreshToken, equals('exchange-refresh-token'));
      expect(tokens.idToken, equals('mock.id.token'));
      expect(tokens.tokenType, equals('Bearer'));
    });
  });
}
