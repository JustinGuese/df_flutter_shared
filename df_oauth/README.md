# df_oauth

Domain-agnostic OAuth2 authorization-code + PKCE client for DataFortress Flutter applications.

Supports Google, Microsoft Entra ID, and custom OAuth 2.0 / OpenID Connect providers across mobile and desktop.

## Features

- **Domain-agnostic**: Contains NO mail or application-specific scopes. Consuming apps configure their own required scopes on top of provider presets.
- **PKCE S256**: RFC 7636 compliant code verifier and code challenge generation.
- **Cross-platform flows**:
  - **iOS / Android / macOS**: `DfOAuthAppAuthFlow` using `flutter_appauth` and system authentication sheets.
  - **Windows / Linux**: `DfOAuthLoopbackFlow` binding strictly to `127.0.0.1` ephemeral ports with cryptographic state verification, single-callback shutdown, and configurable timeout.
- **Single-flight token refresh**: Concurrent refresh requests for the same token key share a single in-flight network call.
- **Resilient refresh token handling**: Preserves the existing refresh token when the provider's token response omits a replacement.
- **Typed errors**: Distinguishes `invalid_grant` (`DfOAuthInvalidGrantException`), cancellation (`DfOAuthCancelledException`), state tampering (`DfOAuthStateException`), and timeouts (`DfOAuthTimeoutException`).
- **ID token claims parser**: Extracts user identity (email, name, sub, expiration) directly from JWT payloads without pulling in heavy JWT dependencies.
- **Token security**: Never logs raw access or refresh tokens.

## Architecture & Layering

Layer 2 capability package under `tool/check_layers.sh`.

## Usage

### 1. Provider configuration

```dart
// Google preset
final googleConfig = DfOAuthProviderConfig.google(
  clientId: 'YOUR_CLIENT_ID',
  redirectUri: 'YOUR_REDIRECT_URI',
  scopes: const ['openid', 'email', 'profile'],
);

// Microsoft preset
final msConfig = DfOAuthProviderConfig.microsoft(
  clientId: 'YOUR_CLIENT_ID',
  redirectUri: 'YOUR_REDIRECT_URI',
  scopes: const ['openid', 'email', 'profile', 'offline_access'],
);
```

### 2. Interactive Authorization

```dart
final flow = DfOAuthFlow.forPlatform();
final tokens = await flow.authorize(googleConfig);

final claims = DfOAuthClaims.fromIdToken(tokens.idToken!);
print('Signed in as: ${claims.email}');
```

### 3. Refreshing Tokens

```dart
final client = DfOAuthClient();
final freshTokens = await client.refresh(
  config: googleConfig,
  refreshToken: tokens.refreshToken!,
);
```
