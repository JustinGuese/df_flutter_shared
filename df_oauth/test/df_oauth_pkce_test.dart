import 'package:df_oauth/df_oauth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DfOAuthPkce', () {
    test('matches RFC 7636 Appendix B test vector', () {
      // RFC 7636 Appendix B test vector:
      // code_verifier: dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk
      // code_challenge: E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM
      const verifier = 'dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';
      const expectedChallenge = 'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM';

      final challenge = DfOAuthPkce.generateCodeChallenge(verifier);
      expect(challenge, equals(expectedChallenge));
    });

    test('generates valid code_verifier within RFC 7636 length bounds', () {
      final verifier64 = DfOAuthPkce.generateCodeVerifier(64);
      expect(verifier64.length, equals(64));

      final verifier43 = DfOAuthPkce.generateCodeVerifier(43);
      expect(verifier43.length, equals(43));

      final verifier128 = DfOAuthPkce.generateCodeVerifier(128);
      expect(verifier128.length, equals(128));

      // RFC 7636 Section 4.1 unreserved characters
      final rfcRegex = RegExp(r'^[A-Za-z0-9\-._~]+$');
      expect(rfcRegex.hasMatch(verifier64), isTrue);
      expect(rfcRegex.hasMatch(verifier43), isTrue);
      expect(rfcRegex.hasMatch(verifier128), isTrue);
    });

    test('throws ArgumentError if verifier length is outside 43-128 range', () {
      expect(() => DfOAuthPkce.generateCodeVerifier(42), throwsArgumentError);
      expect(() => DfOAuthPkce.generateCodeVerifier(129), throwsArgumentError);
    });
  });
}
