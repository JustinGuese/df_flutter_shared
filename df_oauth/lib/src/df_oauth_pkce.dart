import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// PKCE (Proof Key for Code Exchange by OAuth Public Clients, RFC 7636) helper.
class DfOAuthPkce {
  static const String _unreserved =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';

  /// Generates a cryptographically random code_verifier between 43 and 128 characters.
  static String generateCodeVerifier([int length = 64]) {
    if (length < 43 || length > 128) {
      throw ArgumentError.value(
        length,
        'length',
        'code_verifier length must be between 43 and 128 characters (RFC 7636 Section 4.1).',
      );
    }
    final random = Random.secure();
    return List.generate(
      length,
      (_) => _unreserved[random.nextInt(_unreserved.length)],
    ).join();
  }

  /// Calculates RFC 7636 S256 code_challenge:
  /// `BASE64URL-ENCODE(SHA256(ASCII(code_verifier)))` with all trailing padding `=` removed.
  static String generateCodeChallenge(String verifier) {
    final bytes = ascii.encode(verifier);
    final digest = sha256.convert(bytes);
    return base64Url.encode(digest.bytes).replaceAll('=', '');
  }
}
