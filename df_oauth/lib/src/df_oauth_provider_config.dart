/// Configuration for an OAuth2 provider.
///
/// Contains endpoints, scopes, credentials, and redirect URI for authorization
/// code flow with PKCE.
class DfOAuthProviderConfig {
  /// The authorization URL where the user grants permission.
  final String authorizationEndpoint;

  /// The token URL where authorization codes are exchanged and refreshed.
  final String tokenEndpoint;

  /// The OAuth scopes requested from the provider.
  final List<String> scopes;

  /// The client ID registered with the OAuth provider.
  final String clientId;

  /// Optional client secret (e.g. for Google Desktop OAuth client).
  final String? clientSecret;

  /// The redirect URI registered for the application.
  final String redirectUri;

  /// Optional additional parameters passed in the authorization request
  /// (e.g., prompt, access_type).
  final Map<String, String>? additionalParameters;

  const DfOAuthProviderConfig({
    required this.authorizationEndpoint,
    required this.tokenEndpoint,
    required this.scopes,
    required this.clientId,
    this.clientSecret,
    required this.redirectUri,
    this.additionalParameters,
  });

  /// Preset for Google OAuth 2.0 endpoints.
  ///
  /// NOTE: This configuration is domain-agnostic and deliberately includes
  /// NO mail-specific scopes. Consuming applications should append any
  /// domain-specific scopes (e.g. `mail.google.com`) needed for their feature.
  factory DfOAuthProviderConfig.google({
    required String clientId,
    required String redirectUri,
    String? clientSecret,
    List<String> scopes = const ['openid', 'email', 'profile'],
    Map<String, String>? additionalParameters,
  }) {
    final mergedParams = <String, String>{
      'access_type': 'offline',
      'prompt': 'consent',
      ...?additionalParameters,
    };
    return DfOAuthProviderConfig(
      authorizationEndpoint: 'https://accounts.google.com/o/oauth2/v2/auth',
      tokenEndpoint: 'https://oauth2.googleapis.com/token',
      scopes: scopes,
      clientId: clientId,
      clientSecret: clientSecret,
      redirectUri: redirectUri,
      additionalParameters: mergedParams,
    );
  }

  /// Preset for Microsoft Entra ID (v2.0) OAuth endpoints.
  ///
  /// NOTE: This configuration is domain-agnostic and deliberately includes
  /// NO mail-specific scopes. Consuming applications should append any
  /// domain-specific scopes (e.g. IMAP / SMTP) needed for their feature.
  factory DfOAuthProviderConfig.microsoft({
    required String clientId,
    required String redirectUri,
    String? clientSecret,
    String tenant = 'common',
    List<String> scopes = const ['openid', 'email', 'profile', 'offline_access'],
    Map<String, String>? additionalParameters,
  }) {
    final mergedParams = <String, String>{
      'prompt': 'select_account',
      ...?additionalParameters,
    };
    return DfOAuthProviderConfig(
      authorizationEndpoint:
          'https://login.microsoftonline.com/$tenant/oauth2/v2.0/authorize',
      tokenEndpoint:
          'https://login.microsoftonline.com/$tenant/oauth2/v2.0/token',
      scopes: scopes,
      clientId: clientId,
      clientSecret: clientSecret,
      redirectUri: redirectUri,
      additionalParameters: mergedParams,
    );
  }

  DfOAuthProviderConfig copyWith({
    String? authorizationEndpoint,
    String? tokenEndpoint,
    List<String>? scopes,
    String? clientId,
    String? clientSecret,
    String? redirectUri,
    Map<String, String>? additionalParameters,
  }) {
    return DfOAuthProviderConfig(
      authorizationEndpoint:
          authorizationEndpoint ?? this.authorizationEndpoint,
      tokenEndpoint: tokenEndpoint ?? this.tokenEndpoint,
      scopes: scopes ?? this.scopes,
      clientId: clientId ?? this.clientId,
      clientSecret: clientSecret ?? this.clientSecret,
      redirectUri: redirectUri ?? this.redirectUri,
      additionalParameters:
          additionalParameters ?? this.additionalParameters,
    );
  }
}
