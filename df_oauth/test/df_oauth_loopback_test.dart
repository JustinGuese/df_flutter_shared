import 'dart:io';

import 'package:df_oauth/df_oauth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DfOAuthLoopbackFlow', () {
    late DfOAuthProviderConfig config;

    setUp(() {
      config = DfOAuthProviderConfig(
        authorizationEndpoint: 'https://auth.example.com/authorize',
        tokenEndpoint: 'https://auth.example.com/token',
        scopes: const ['openid', 'email'],
        clientId: 'desktop-client-id',
        redirectUri: 'http://127.0.0.1:{port}/',
      );
    });

    test('binds strictly to 127.0.0.1 (IPv4 loopback)', () async {
      InternetAddress? boundAddress;

      // Mock token exchange client
      final clientMock = _MockOAuthClient(
        tokens: DfOAuthTokens(
          accessToken: 'test-token',
          expiresAt: DateTime.now().add(const Duration(hours: 1)),
        ),
      );

      final loopback = DfOAuthLoopbackFlow(
        client: clientMock,
        serverBinder: (address, port) async {
          boundAddress = address as InternetAddress;
          return HttpServer.bind(address, port);
        },
        launchUrlFn: (uri) async {
          final state = uri.queryParameters['state']!;
          final port = Uri.parse(uri.queryParameters['redirect_uri']!).port;
          final httpClient = HttpClient();
          final req = await httpClient.getUrl(
            Uri.parse('http://127.0.0.1:$port/?state=$state&code=test-code'),
          );
          final res = await req.close();
          expect(res.statusCode, equals(HttpStatus.ok));
          httpClient.close();
          return true;
        },
      );

      await loopback.authorize(config);

      expect(boundAddress, isNotNull);
      expect(boundAddress!.address, equals('127.0.0.1'));
      expect(boundAddress!.isLoopback, isTrue);
    });

    test('rejects callback with mismatched state and closes server', () async {
      final loopback = DfOAuthLoopbackFlow(
        launchUrlFn: (uri) async {
          final port = Uri.parse(uri.queryParameters['redirect_uri']!).port;

          // Send callback with TAMPERED / WRONG state
          final httpClient = HttpClient();
          final req = await httpClient.getUrl(
            Uri.parse('http://127.0.0.1:$port/?state=wrong-state-value&code=code123'),
          );
          final res = await req.close();
          expect(res.statusCode, equals(HttpStatus.badRequest));
          httpClient.close();
          return true;
        },
      );

      await expectLater(
        () => loopback.authorize(config),
        throwsA(isA<DfOAuthStateException>()),
      );
    });

    test('rejects callback with missing state and closes server', () async {
      final loopback = DfOAuthLoopbackFlow(
        launchUrlFn: (uri) async {
          final port = Uri.parse(uri.queryParameters['redirect_uri']!).port;

          // Send callback with NO state parameter
          final httpClient = HttpClient();
          final req = await httpClient.getUrl(
            Uri.parse('http://127.0.0.1:$port/?code=code123'),
          );
          final res = await req.close();
          expect(res.statusCode, equals(HttpStatus.badRequest));
          httpClient.close();
          return true;
        },
      );

      await expectLater(
        () => loopback.authorize(config),
        throwsA(isA<DfOAuthStateException>()),
      );
    });

    test('closes server after one callback', () async {
      int? boundPort;

      final loopback = DfOAuthLoopbackFlow(
        client: _MockOAuthClient(
          tokens: DfOAuthTokens(
            accessToken: 'ok-token',
            expiresAt: DateTime.now().add(const Duration(hours: 1)),
          ),
        ),
        launchUrlFn: (uri) async {
          final state = uri.queryParameters['state']!;
          boundPort = Uri.parse(uri.queryParameters['redirect_uri']!).port;

          final httpClient = HttpClient();
          // First callback: valid
          final req1 = await httpClient.getUrl(
            Uri.parse('http://127.0.0.1:$boundPort/?state=$state&code=valid-code'),
          );
          final res1 = await req1.close();
          expect(res1.statusCode, equals(HttpStatus.ok));
          httpClient.close();
          return true;
        },
      );

      final tokens = await loopback.authorize(config);
      expect(tokens.accessToken, equals('ok-token'));

      // Attempting a second request must fail because server is closed
      final httpClient = HttpClient();
      expect(
        () => httpClient.getUrl(Uri.parse('http://127.0.0.1:$boundPort/')),
        throwsA(isA<SocketException>()),
      );
      httpClient.close();
    });

    test('handles access_denied as DfOAuthCancelledException', () async {
      final loopback = DfOAuthLoopbackFlow(
        launchUrlFn: (uri) async {
          final state = uri.queryParameters['state']!;
          final port = Uri.parse(uri.queryParameters['redirect_uri']!).port;

          final httpClient = HttpClient();
          final req = await httpClient.getUrl(
            Uri.parse(
              'http://127.0.0.1:$port/?state=$state&error=access_denied&error_description=User+declined+authorization',
            ),
          );
          await req.close();
          httpClient.close();
          return true;
        },
      );

      await expectLater(
        () => loopback.authorize(config),
        throwsA(
          isA<DfOAuthCancelledException>().having(
            (e) => e.message,
            'message',
            contains('User declined'),
          ),
        ),
      );
    });

    test('times out if no callback is received', () async {
      final loopback = DfOAuthLoopbackFlow(
        timeout: const Duration(milliseconds: 50),
        launchUrlFn: (uri) async {
          // Do not send callback; let it time out
          return true;
        },
      );

      await expectLater(
        () => loopback.authorize(config),
        throwsA(isA<DfOAuthTimeoutException>()),
      );
    });
  });
}

class _MockOAuthClient extends DfOAuthClient {
  final DfOAuthTokens tokens;

  _MockOAuthClient({required this.tokens});

  @override
  Future<DfOAuthTokens> exchangeCode({
    required DfOAuthProviderConfig config,
    required String code,
    required String codeVerifier,
    String? redirectUri,
  }) async {
    return tokens;
  }
}
