import 'package:df_oauth/df_oauth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DfOAuthProviderConfig', () {
    test('Google preset has correct endpoints and NO mail scopes', () {
      final config = DfOAuthProviderConfig.google(
        clientId: 'google-client-id',
        redirectUri: 'com.example.app:/oauth2redirect',
      );

      expect(
        config.authorizationEndpoint,
        equals('https://accounts.google.com/o/oauth2/v2/auth'),
      );
      expect(
        config.tokenEndpoint,
        equals('https://oauth2.googleapis.com/token'),
      );
      expect(config.clientId, equals('google-client-id'));
      expect(config.redirectUri, equals('com.example.app:/oauth2redirect'));
      expect(config.scopes, equals(['openid', 'email', 'profile']));

      // MUST NOT contain mail scopes (like mail.google.com) in the shared package
      for (final scope in config.scopes) {
        expect(scope, isNot(contains('mail.google.com')));
        expect(scope, isNot(contains('https://')));
      }

      // Google requires offline access type for refresh tokens
      expect(config.additionalParameters?['access_type'], equals('offline'));
    });

    test('Microsoft preset has correct endpoints and NO mail scopes', () {
      final config = DfOAuthProviderConfig.microsoft(
        clientId: 'ms-client-id',
        redirectUri: 'msauth://com.example.app/callback',
        tenant: 'common',
      );

      expect(
        config.authorizationEndpoint,
        equals('https://login.microsoftonline.com/common/oauth2/v2.0/authorize'),
      );
      expect(
        config.tokenEndpoint,
        equals('https://login.microsoftonline.com/common/oauth2/v2.0/token'),
      );
      expect(config.clientId, equals('ms-client-id'));
      expect(config.scopes, equals(['openid', 'email', 'profile', 'offline_access']));

      // MUST NOT contain mail / IMAP / SMTP scopes in the shared package
      for (final scope in config.scopes) {
        expect(scope, isNot(contains('outlook.office.com')));
        expect(scope, isNot(contains('IMAP')));
        expect(scope, isNot(contains('SMTP')));
      }
    });

    test('copyWith allows adding domain scopes in consuming applications', () {
      final baseConfig = DfOAuthProviderConfig.google(
        clientId: 'google-client-id',
        redirectUri: 'http://127.0.0.1:8080',
      );

      final mailConfig = baseConfig.copyWith(
        scopes: [...baseConfig.scopes, 'https://mail.google.com/'],
      );

      expect(mailConfig.scopes, contains('https://mail.google.com/'));
      expect(mailConfig.scopes, contains('openid'));
    });
  });

  group('DfOAuthTokens', () {
    test('isExpired and isExpiringSoon calculations', () {
      final past = DateTime.now().toUtc().subtract(const Duration(minutes: 5));
      final future1Min = DateTime.now().toUtc().add(const Duration(minutes: 1));
      final future10Min = DateTime.now().toUtc().add(const Duration(minutes: 10));

      final expiredTokens = DfOAuthTokens(
        accessToken: 'expired',
        expiresAt: past,
      );
      expect(expiredTokens.isExpired, isTrue);
      expect(expiredTokens.isExpiringSoon(), isTrue);

      final expiringSoonTokens = DfOAuthTokens(
        accessToken: 'soon',
        expiresAt: future1Min,
      );
      expect(expiringSoonTokens.isExpired, isFalse);
      expect(expiringSoonTokens.isExpiringSoon(const Duration(minutes: 2)), isTrue);

      final validTokens = DfOAuthTokens(
        accessToken: 'valid',
        expiresAt: future10Min,
      );
      expect(validTokens.isExpired, isFalse);
      expect(validTokens.isExpiringSoon(const Duration(minutes: 2)), isFalse);
    });

    test('toString never reveals raw tokens', () {
      final tokens = DfOAuthTokens(
        accessToken: 'secret-access-token-12345',
        refreshToken: 'super-secret-refresh-token-67890',
        idToken: 'secret-id-token-abcde',
        expiresAt: DateTime.now().toUtc(),
      );

      final str = tokens.toString();
      expect(str, isNot(contains('secret-access-token-12345')));
      expect(str, isNot(contains('super-secret-refresh-token-67890')));
      expect(str, isNot(contains('secret-id-token-abcde')));
      expect(str, contains('hasRefreshToken: true'));
      expect(str, contains('hasIdToken: true'));
    });

    test('toMap and fromMap roundtrip', () {
      final now = DateTime.utc(2026, 11, 24, 12, 0, 0);
      final original = DfOAuthTokens(
        accessToken: 'access-123',
        refreshToken: 'refresh-456',
        expiresAt: now,
        idToken: 'id-789',
        tokenType: 'Bearer',
        scope: 'openid email',
      );

      final map = original.toMap();
      final restored = DfOAuthTokens.fromMap(map);

      expect(restored.accessToken, equals(original.accessToken));
      expect(restored.refreshToken, equals(original.refreshToken));
      expect(restored.expiresAt, equals(original.expiresAt));
      expect(restored.idToken, equals(original.idToken));
      expect(restored.tokenType, equals(original.tokenType));
      expect(restored.scope, equals(original.scope));
    });
  });
}
