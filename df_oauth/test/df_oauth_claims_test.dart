import 'dart:convert';

import 'package:df_oauth/df_oauth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DfOAuthClaims', () {
    String buildJwt(Map<String, dynamic> payload) {
      final header = base64Url.encode(utf8.encode('{"alg":"none","typ":"JWT"}')).replaceAll('=', '');
      final body = base64Url.encode(utf8.encode(json.encode(payload))).replaceAll('=', '');
      return '$header.$body.';
    }

    test('extracts email, name, sub, and expiration from valid ID token', () {
      final jwt = buildJwt({
        'sub': 'user-12345',
        'email': 'user@example.com',
        'name': 'Ada Lovelace',
        'exp': 1893456000, // 2030-01-01
      });

      final claims = DfOAuthClaims.fromIdToken(jwt);

      expect(claims.sub, equals('user-12345'));
      expect(claims.email, equals('user@example.com'));
      expect(claims.name, equals('Ada Lovelace'));
      expect(claims.expiresAt, equals(DateTime.fromMillisecondsSinceEpoch(1893456000 * 1000, isUtc: true)));
      expect(claims.rawClaims['sub'], equals('user-12345'));
    });

    test('falls back to upn or preferred_username if email is absent', () {
      final jwtMs = buildJwt({
        'sub': 'ms-user-99',
        'upn': 'corp-user@company.onmicrosoft.com',
        'given_name': 'Grace',
        'family_name': 'Hopper',
      });

      final claims = DfOAuthClaims.fromIdToken(jwtMs);
      expect(claims.email, equals('corp-user@company.onmicrosoft.com'));
      expect(claims.name, equals('Grace Hopper'));
    });

    test('convenience methods extractEmail and extractName handle errors gracefully', () {
      final jwt = buildJwt({'email': 'test@test.com', 'name': 'Tester'});

      expect(DfOAuthClaims.extractEmail(jwt), equals('test@test.com'));
      expect(DfOAuthClaims.extractName(jwt), equals('Tester'));
      expect(DfOAuthClaims.extractEmail(null), isNull);
      expect(DfOAuthClaims.extractEmail('invalid-token'), isNull);
      expect(DfOAuthClaims.extractName('invalid-token'), isNull);
    });

    test('throws FormatException on malformed token structure', () {
      expect(() => DfOAuthClaims.fromIdToken('not.a.valid.jwt.token'), throwsFormatException);
      expect(() => DfOAuthClaims.fromIdToken('only-one-part'), throwsFormatException);
    });
  });
}
