import 'dart:convert';

/// Helper for parsing OpenID Connect ID token claims without cryptographic verification.
///
/// Since the ID token was obtained directly from the provider's token endpoint
/// over TLS, full cryptographic signature verification is optional on the client
/// side for extracting user identity (email, display name).
class DfOAuthClaims {
  /// The user's primary email address if present in claims (`email`, `upn`, or `preferred_username`).
  final String? email;

  /// The user's display name, either directly from `name` or combined from `given_name` and `family_name`.
  final String? name;

  /// The subject identifier (unique ID for the user at the issuer).
  final String? sub;

  /// The preferred username claim.
  final String? preferredUsername;

  /// Token expiration time in UTC if present in `exp`.
  final DateTime? expiresAt;

  /// All parsed claims from the JWT payload.
  final Map<String, dynamic> rawClaims;

  const DfOAuthClaims({
    this.email,
    this.name,
    this.sub,
    this.preferredUsername,
    this.expiresAt,
    required this.rawClaims,
  });

  /// Parses claims from an OpenID Connect JWT ID token.
  factory DfOAuthClaims.fromIdToken(String idToken) {
    final parts = idToken.split('.');
    if (parts.length != 3) {
      throw const FormatException(
        'Invalid JWT format: expected 3 dot-separated segments.',
      );
    }

    var payload = parts[1];
    // Normalize unpadded base64url string
    final remainder = payload.length % 4;
    if (remainder == 2) {
      payload += '==';
    } else if (remainder == 3) {
      payload += '=';
    } else if (remainder == 1) {
      throw const FormatException('Invalid base64url string length in JWT payload.');
    }

    final decodedBytes = base64Url.decode(payload);
    final decodedString = utf8.decode(decodedBytes);
    final rawClaims = json.decode(decodedString) as Map<String, dynamic>;

    final email = rawClaims['email'] as String? ??
        rawClaims['upn'] as String? ??
        rawClaims['preferred_username'] as String?;

    String? name = rawClaims['name'] as String?;
    if (name == null || name.trim().isEmpty) {
      final given = rawClaims['given_name'] as String?;
      final family = rawClaims['family_name'] as String?;
      if (given != null || family != null) {
        final combined = [given, family]
            .where((s) => s != null && s.trim().isNotEmpty)
            .join(' ');
        if (combined.isNotEmpty) {
          name = combined;
        }
      }
    }

    DateTime? exp;
    if (rawClaims['exp'] != null) {
      final expVal = rawClaims['exp'];
      if (expVal is int) {
        exp = DateTime.fromMillisecondsSinceEpoch(expVal * 1000, isUtc: true);
      } else if (expVal is num) {
        exp = DateTime.fromMillisecondsSinceEpoch(expVal.toInt() * 1000, isUtc: true);
      }
    }

    return DfOAuthClaims(
      email: email,
      name: name,
      sub: rawClaims['sub'] as String?,
      preferredUsername: rawClaims['preferred_username'] as String?,
      expiresAt: exp,
      rawClaims: rawClaims,
    );
  }

  /// Convenience helper to extract email from an ID token, returning null on any error.
  static String? extractEmail(String? idToken) {
    if (idToken == null || idToken.isEmpty) return null;
    try {
      return DfOAuthClaims.fromIdToken(idToken).email;
    } catch (_) {
      return null;
    }
  }

  /// Convenience helper to extract display name from an ID token, returning null on any error.
  static String? extractName(String? idToken) {
    if (idToken == null || idToken.isEmpty) return null;
    try {
      return DfOAuthClaims.fromIdToken(idToken).name;
    } catch (_) {
      return null;
    }
  }
}
