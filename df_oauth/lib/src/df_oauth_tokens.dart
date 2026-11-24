/// Represents OAuth2 tokens returned by an authorization code exchange or refresh.
class DfOAuthTokens {
  /// The OAuth2 access token used to authenticate API requests.
  final String accessToken;

  /// The OAuth2 refresh token used to obtain new access tokens, if issued.
  final String? refreshToken;

  /// The exact expiration date and time of the access token in UTC.
  final DateTime expiresAt;

  /// The OpenID Connect ID token JWT, if returned by the token endpoint.
  final String? idToken;

  /// The token type, typically 'Bearer'.
  final String? tokenType;

  /// The granted scopes as a space-delimited string or raw value.
  final String? scope;

  const DfOAuthTokens({
    required this.accessToken,
    this.refreshToken,
    required this.expiresAt,
    this.idToken,
    this.tokenType,
    this.scope,
  });

  /// Whether the access token is already expired.
  bool get isExpired => DateTime.now().toUtc().isAfter(expiresAt);

  /// Whether the access token will expire within [threshold] (default 2 minutes).
  bool isExpiringSoon([Duration threshold = const Duration(minutes: 2)]) =>
      DateTime.now().toUtc().add(threshold).isAfter(expiresAt);

  DfOAuthTokens copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
    String? idToken,
    String? tokenType,
    String? scope,
  }) {
    return DfOAuthTokens(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
      idToken: idToken ?? this.idToken,
      tokenType: tokenType ?? this.tokenType,
      scope: scope ?? this.scope,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'access_token': accessToken,
      if (refreshToken != null) 'refresh_token': refreshToken,
      'expires_at': expiresAt.toUtc().toIso8601String(),
      if (idToken != null) 'id_token': idToken,
      if (tokenType != null) 'token_type': tokenType,
      if (scope != null) 'scope': scope,
    };
  }

  factory DfOAuthTokens.fromMap(Map<String, dynamic> map) {
    DateTime parseExpiry(dynamic val) {
      if (val is String) {
        return DateTime.parse(val).toUtc();
      } else if (val is int) {
        return DateTime.fromMillisecondsSinceEpoch(val, isUtc: true);
      }
      return DateTime.now().toUtc();
    }

    return DfOAuthTokens(
      accessToken: map['access_token'] as String? ?? '',
      refreshToken: map['refresh_token'] as String?,
      expiresAt: parseExpiry(map['expires_at']),
      idToken: map['id_token'] as String?,
      tokenType: map['token_type'] as String?,
      scope: map['scope'] as String?,
    );
  }

  /// Safe representation that never logs raw access, refresh, or ID tokens.
  @override
  String toString() {
    return 'DfOAuthTokens(expiresAt: $expiresAt, hasRefreshToken: ${refreshToken != null}, hasIdToken: ${idToken != null}, tokenType: $tokenType)';
  }
}
